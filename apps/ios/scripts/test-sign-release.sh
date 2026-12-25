#!/usr/bin/env bash
# Tests sign-release.sh with a certificate and provisioning profiles that only exist while it runs.
# Only Apple can create the ones that xcodebuild accepts, so the test cannot sign. It checks that the script
# accepts a certificate and a profile that agree until xcodebuild signs, that it rejects the ones that do not
# agree, and that it leaves the keychains and the profiles of the user as they were. It needs the archive.
#
# Usage: test-sign-release.sh <archive>
set -euo pipefail

archive=$1
script=$(dirname "$0")/sign-release.sh
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

team=A1B2C3D4E5
bundle_id=net.grupoefe.holamundo
password="only for this test"
tomorrow=$(date -u -v+1d +%Y-%m-%dT%H:%M:%SZ)
keychains=$(security list-keychains -d user)
# The openssl of macOS writes .p12 files that the keychain can read. Newer ones use another format.
openssl=/usr/bin/openssl

fail() {
    echo "error: $*" >&2
    exit 1
}

create_certificate() {
    "$openssl" req -x509 -newkey rsa:2048 -nodes -days 2 -subj "/CN=Apple Distribution: Test ($team)/O=Test" \
        -keyout "$work/$1.key" -out "$work/$1.pem" 2>/dev/null
    "$openssl" x509 -in "$work/$1.pem" -outform der -out "$work/$1.cer"
    PASSWORD=$password "$openssl" pkcs12 -export -inkey "$work/$1.key" -in "$work/$1.pem" -out "$work/$1.p12" \
        -passout env:PASSWORD
}

digest() {
    shasum -a 256 "$work/$1.cer" | cut -c1-64
}

# Writes a profile with what sign-release.sh reads of the ones of Apple.
# Usage: create_profile <name> <certificate> <team> <app> <expiration date> [<another key and its value>]
create_profile() {
    uuidgen >"$work/$1.uuid"
    cat >"$work/$1.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>DeveloperCertificates</key>
    <array>
        <data>$(base64 <"$work/$2.cer")</data>
    </array>
    <key>Entitlements</key>
    <dict>
        <key>application-identifier</key>
        <string>$3.$4</string>
        <key>get-task-allow</key>
        <false/>
    </dict>
    <key>ExpirationDate</key>
    <date>$5</date>
    <key>Name</key>
    <string>Test</string>
    <key>TeamIdentifier</key>
    <array>
        <string>$3</string>
    </array>
    <key>UUID</key>
    <string>$(cat "$work/$1.uuid")</string>
    ${6:-}
</dict>
</plist>
EOF
    "$openssl" smime -sign -binary -nodetach -outform der -signer "$work/first.pem" -inkey "$work/first.key" \
        -in "$work/$1.plist" -out "$work/$1.mobileprovision" 2>/dev/null
}

# Runs sign-release.sh, which has to fail with the message and leave nothing behind.
# Usage: expect_failure <message> <profile> [<certificate of the fingerprint> [<password>]]
expect_failure() {
    local folder
    if IOS_CERTIFICATE_BASE64=$(base64 <"$work/first.p12") IOS_CERTIFICATE_PASSWORD=${4:-$password} \
        IOS_PROVISIONING_PROFILE_BASE64=$(base64 <"$work/$2.mobileprovision") \
        IOS_CERTIFICATE_SHA256=$(digest "${3:-first}") APPLE_TEAM_ID=$team \
        "$script" "$archive" "$work/signed" >"$work/output" 2>&1; then
        fail "it signed with a certificate that is not of Apple"
    fi
    grep -qF "error: $1" "$work/output" || fail "it did not fail with \"$1\", but with: $(cat "$work/output")"
    [[ ! -e $work/signed ]] || fail "it left files after it failed with \"$1\""
    [[ $(security list-keychains -d user) == "$keychains" ]] || fail "it changed the keychains after \"$1\""
    for folder in "$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles" \
        "$HOME/Library/MobileDevice/Provisioning Profiles"; do
        [[ ! -e $folder/$(cat "$work/$2.uuid").mobileprovision ]] || fail "it left the profile after \"$1\""
    done
    echo "ok: $1"
}

create_certificate first
create_certificate second
create_profile good first "$team" "$bundle_id" "$tomorrow"
create_profile other-certificate second "$team" "$bundle_id" "$tomorrow"
create_profile other-team first Z9Y8X7W6V5 "$bundle_id" "$tomorrow"
create_profile other-app first "$team" net.grupoefe.other "$tomorrow"
create_profile expired first "$team" "$bundle_id" 2020-01-01T00:00:00Z
create_profile ad-hoc first "$team" "$bundle_id" "$tomorrow" \
    "<key>ProvisionedDevices</key><array><string>00008030-000000000000002E</string></array>"

expect_failure "the certificate or its password is not valid" good first "another password"
expect_failure "this is not the certificate of the project" good second
expect_failure "the provisioning profile is of another team" other-team
expect_failure "the provisioning profile is not for $bundle_id" other-app
expect_failure "the provisioning profile is not of the type App Store Connect" ad-hoc
expect_failure "the provisioning profile expired" expired
expect_failure "the provisioning profile does not include the certificate of the project" other-certificate
# Everything agrees here, so only xcodebuild can refuse the certificate, which is not of Apple.
expect_failure "xcodebuild could not export the archive" good
echo "xcodebuild said:"
grep -m 3 'error:' "$work/output" | grep -v 'error: xcodebuild could not' || true

echo "The script accepts what agrees until xcodebuild signs, and rejects the rest."
