#!/usr/bin/env bash
# Sends a signed .ipa file to App Store Connect, which offers it to the testers of TestFlight.
# It only uses altool, which is part of Xcode. See docs/releases.md.
#
# Usage: upload-testflight.sh <signed .ipa file>
set -euo pipefail

ipa=$1

: "${APP_STORE_CONNECT_API_KEY_BASE64:?The secret with the API key is missing}"
: "${APP_STORE_CONNECT_KEY_ID:?The secret with the identifier of the API key is missing}"
: "${APP_STORE_CONNECT_ISSUER_ID:?The secret with the issuer of the API key is missing}"

fail() {
    echo "error: $*" >&2
    exit 1
}

[[ -f $ipa ]] || fail "$ipa does not exist"
[[ $APP_STORE_CONNECT_KEY_ID =~ ^[0-9A-Za-z]+$ ]] || fail "the identifier of the API key is not valid"

private=$(mktemp -d)
trap 'rm -rf "$private"' EXIT

# altool looks in this folder for a file with this name.
key=$private/AuthKey_$APP_STORE_CONNECT_KEY_ID.p8
printf '%s' "$APP_STORE_CONNECT_API_KEY_BASE64" | base64 --decode >"$key"
grep -q 'BEGIN PRIVATE KEY' "$key" || fail "the secret is not an App Store Connect API key"
export API_PRIVATE_KEYS_DIR=$private

# altool ends without an error code when App Store Connect rejects the file, so its messages decide.
status=0
xcrun altool --upload-app -f "$ipa" -t ios \
    --api-key "$APP_STORE_CONNECT_KEY_ID" --api-issuer "$APP_STORE_CONNECT_ISSUER_ID" >"$private/upload.log" 2>&1 || status=$?
cat "$private/upload.log"
if [[ $status != 0 ]] || grep -q 'ERROR' "$private/upload.log"; then
    fail "App Store Connect did not accept the .ipa file"
fi
grep -qE 'UPLOAD SUCCEEDED|No errors uploading' "$private/upload.log" ||
    fail "altool did not confirm the upload. Check its messages above, and the builds of the app in TestFlight"

echo "App Store Connect has the file. TestFlight shows the build when Apple finishes processing it."
