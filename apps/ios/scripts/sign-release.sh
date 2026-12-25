#!/usr/bin/env bash
# Signs the archive of a version, exports its .ipa file and checks that it has the expected certificate.
# It only uses the tools of Apple and does not build the app, so that the code of the build never sees the
# certificate. See docs/releases.md.
#
# Usage: sign-release.sh <archive> <output folder>
set -euo pipefail

archive=$1
out=$2

: "${IOS_CERTIFICATE_BASE64:?The secret with the certificate is missing}"
: "${IOS_CERTIFICATE_PASSWORD:?The secret with the password of the certificate is missing}"
: "${IOS_PROVISIONING_PROFILE_BASE64:?The secret with the provisioning profile is missing}"
: "${IOS_CERTIFICATE_SHA256:?The variable with the fingerprint is missing}"
: "${APPLE_TEAM_ID:?The variable with the team is missing}"

bundle_id=net.grupoefe.holamundo

fail() {
    echo "error: $*" >&2
    exit 1
}

lower() {
    tr '[:upper:]' '[:lower:]'
}

expected=$(printf '%s' "$IOS_CERTIFICATE_SHA256" | tr -d ': \n' | lower)
[[ $expected =~ ^[0-9a-f]{64}$ ]] || fail "the fingerprint is not a SHA-256"
[[ $APPLE_TEAM_ID =~ ^[0-9A-Z]{10}$ ]] || fail "the team is not a team identifier of Apple"

[[ -d $archive/Products/Applications ]] || fail "$archive is not an archive of an app"
app=$(find "$archive/Products/Applications" -mindepth 1 -maxdepth 1 -name '*.app')
[[ -d $app ]] || fail "the archive does not have exactly one app"
info() {
    /usr/libexec/PlistBuddy -c "Print :$1" "$app/Info.plist"
}
[[ $(info CFBundleIdentifier) == "$bundle_id" ]] || fail "the app is not $bundle_id"
if compgen -G "$app/*.debug.dylib" >/dev/null; then fail "the archive is a debug build"; fi
version=$(info CFBundleShortVersionString)
build=$(info CFBundleVersion)
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "$version is not a version that the App Store accepts"
[[ $build =~ ^[0-9]+$ ]] || fail "$build is not a build number"

private=$(mktemp -d)
keychain=$private/signing.keychain-db
keychain_password=$(openssl rand -hex 24)
profile_copies=()
original_keychains=()
while IFS= read -r line; do
    original_keychains+=("$line")
done < <(security list-keychains -d user | sed -E 's/^[[:space:]]*"(.*)"$/\1/')

# The keychains and the profiles go back to what they were, also on the computer of a maintainer.
cleanup() {
    security list-keychains -d user -s ${original_keychains[@]+"${original_keychains[@]}"} || true
    security delete-keychain "$keychain" 2>/dev/null || true
    rm -f ${profile_copies[@]+"${profile_copies[@]}"}
    rm -rf "$private"
}
trap cleanup EXIT

printf '%s' "$IOS_CERTIFICATE_BASE64" | base64 --decode >"$private/certificate.p12"
printf '%s' "$IOS_PROVISIONING_PROFILE_BASE64" | base64 --decode >"$private/profile.mobileprovision"

# The certificate is in a keychain that only exists while this runs.
# https://docs.github.com/en/actions/how-tos/deploy/deploy-to-third-party-platforms/sign-xcode-applications
security create-keychain -p "$keychain_password" "$keychain"
security set-keychain-settings -lut 21600 "$keychain"
security unlock-keychain -p "$keychain_password" "$keychain"
security import "$private/certificate.p12" -P "$IOS_CERTIFICATE_PASSWORD" -A -t cert -f pkcs12 -k "$keychain" >/dev/null ||
    fail "the certificate or its password is not valid"
security set-key-partition-list -S apple-tool:,apple: -k "$keychain_password" "$keychain" >/dev/null

# security writes each certificate as a line with its SHA-256 and the next one with its SHA-1.
certificates=$(security find-certificate -a -Z "$keychain")
sha1=$(awk -v want="$(printf '%s' "$expected" | tr '[:lower:]' '[:upper:]')" '
    $1 == "SHA-256" && $3 == want { found = 1; next }
    found && $1 == "SHA-1" { print $3; exit }' <<<"$certificates")
if [[ ! $sha1 =~ ^[0-9A-F]{40}$ ]]; then
    actual=$(sed -nE 's/^SHA-256 hash: ([0-9A-F]{64})$/\1/p' <<<"$certificates" | lower | tr '\n' ' ')
    fail "this is not the certificate of the project: expected $expected, but the .p12 file has $actual"
fi

# security keeps the certificates of the profile in the keychain that it receives, and not in the one of the user.
security cms -D -k "$keychain" -i "$private/profile.mobileprovision" >"$private/profile.plist" 2>/dev/null ||
    fail "the provisioning profile is not valid"
profile() {
    /usr/libexec/PlistBuddy -c "Print :$1" "$private/profile.plist" 2>/dev/null
}
profile_uuid=$(profile UUID) || fail "the provisioning profile has no identifier"
[[ $profile_uuid =~ ^[0-9A-Fa-f-]{36}$ ]] || fail "the provisioning profile has no identifier"
[[ $(profile TeamIdentifier:0) == "$APPLE_TEAM_ID" ]] || fail "the provisioning profile is of another team"
[[ $(profile Entitlements:application-identifier) == "$APPLE_TEAM_ID.$bundle_id" ]] ||
    fail "the provisioning profile is not for $bundle_id"
if profile ProvisionedDevices >/dev/null || profile ProvisionsAllDevices >/dev/null ||
    [[ $(profile Entitlements:get-task-allow) == true ]]; then
    fail "the provisioning profile is not of the type App Store Connect"
fi
expires=$(plutil -extract ExpirationDate raw -o - "$private/profile.plist")
[[ $expires > $(date -u +%Y-%m-%dT%H:%M:%SZ) ]] || fail "the provisioning profile expired on $expires"
in_profile=false
count=$(plutil -extract DeveloperCertificates raw -o - "$private/profile.plist")
for ((i = 0; i < count; i++)); do
    digest=$(plutil -extract "DeveloperCertificates.$i" raw -o - "$private/profile.plist" |
        base64 --decode | shasum -a 256 | cut -c1-64)
    if [[ $digest == "$expected" ]]; then in_profile=true; fi
done
[[ $in_profile == true ]] || fail "the provisioning profile does not include the certificate of the project"

# Xcode 16 and later look for the profiles in the first folder, and the earlier ones in the second.
for folder in "$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles" \
    "$HOME/Library/MobileDevice/Provisioning Profiles"; do
    if [[ ! -e $folder/$profile_uuid.mobileprovision ]]; then
        mkdir -p "$folder"
        cp "$private/profile.mobileprovision" "$folder/$profile_uuid.mobileprovision"
        profile_copies+=("$folder/$profile_uuid.mobileprovision")
    fi
done
security list-keychains -d user -s "$keychain" ${original_keychains[@]+"${original_keychains[@]}"}

cat >"$private/ExportOptions.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>app-store-connect</string>
    <key>destination</key>
    <string>export</string>
    <key>signingStyle</key>
    <string>manual</string>
    <key>teamID</key>
    <string>$APPLE_TEAM_ID</string>
    <key>signingCertificate</key>
    <string>$sha1</string>
    <key>provisioningProfiles</key>
    <dict>
        <key>$bundle_id</key>
        <string>$profile_uuid</string>
    </dict>
    <key>manageAppVersionAndBuildNumber</key>
    <false/>
</dict>
</plist>
EOF

# xcodebuild signs the app of the archive again. It does not run the build.
if ! xcodebuild -exportArchive -archivePath "$archive" -exportOptionsPlist "$private/ExportOptions.plist" \
    -exportPath "$private/export" >"$private/export.log" 2>&1; then
    tail -n 60 "$private/export.log" >&2
    fail "xcodebuild could not export the archive"
fi
ipa=$(find "$private/export" -mindepth 1 -maxdepth 1 -name '*.ipa')
[[ -f $ipa ]] || fail "xcodebuild did not create exactly one .ipa file"

unzip -q "$ipa" -d "$private/ipa"
signed_app=$(find "$private/ipa/Payload" -mindepth 1 -maxdepth 1 -name '*.app')
[[ -d $signed_app ]] || fail "the .ipa file does not have exactly one app"
codesign --verify --strict "$signed_app" || fail "the signature of the app is not valid"
codesign --display --extract-certificates="$private/signer" "$signed_app" 2>/dev/null ||
    fail "the certificate of the signature cannot be read"
ipa_key=$(shasum -a 256 "$private/signer0" | cut -c1-64)
[[ $ipa_key == "$expected" ]] ||
    fail "this is not the certificate of the project: expected $expected, but the app has $ipa_key"
details=$(codesign --display --verbose=2 "$signed_app" 2>&1)
grep -q "^Identifier=$bundle_id$" <<<"$details" || fail "the signed app is not $bundle_id"
grep -q "^TeamIdentifier=$APPLE_TEAM_ID$" <<<"$details" || fail "the signed app is of another team"
[[ -f $signed_app/embedded.mobileprovision ]] || fail "the signed app has no provisioning profile"

mkdir -p "$out"
cp "$ipa" "$out/holamundo-$version.ipa"
(cd "$out" && shasum -a 256 "holamundo-$version.ipa" >SHA256SUMS)
echo "Hola Mundo $version ($build) for iOS, signed with $expected"
cat "$out/SHA256SUMS"
