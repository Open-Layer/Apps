#!/usr/bin/env bash
# Tests sign-release.sh with keys that only exist while it runs. It needs the release APK and bundle.
set -euo pipefail

cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

apk=app/build/outputs/apk/release/app-release-unsigned.apk
bundle=app/build/outputs/bundle/release/app-release.aab

fail() {
    echo "error: $*" >&2
    exit 1
}

create_key() {
    keytool -genkeypair -storetype PKCS12 -keystore "$work/$1.p12" -alias upload -keyalg RSA -keysize 4096 \
        -validity 1 -dname "CN=Test" -storepass:env ANDROID_KEYSTORE_PASSWORD 2>/dev/null
    keytool -exportcert -keystore "$work/$1.p12" -alias upload -file "$work/$1.crt" \
        -storepass:env ANDROID_KEYSTORE_PASSWORD 2>/dev/null
}

digest() {
    shasum -a 256 "$work/$1.crt" | cut -c1-64
}

export ANDROID_KEYSTORE_PASSWORD="only for this test"
create_key first
create_key second
ANDROID_KEYSTORE_BASE64=$(base64 <"$work/first.p12")
export ANDROID_KEYSTORE_BASE64

ANDROID_CERTIFICATE_SHA256=$(digest first) scripts/sign-release.sh "$apk" "$bundle" "$work/signed"
(cd "$work/signed" && shasum -a 256 -c SHA256SUMS)

if ANDROID_CERTIFICATE_SHA256=$(digest second) scripts/sign-release.sh "$apk" "$bundle" "$work/other" 2>"$work/error"; then
    fail "it accepted a different key"
fi
grep -q 'this is not the key of the project' "$work/error" || fail "it failed for another reason: $(cat "$work/error")"
[[ -z $(find "$work/other" -mindepth 1) ]] || fail "it left files signed with a different key"

echo "The signature works, and a different key is rejected."
