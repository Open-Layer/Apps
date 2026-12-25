#!/usr/bin/env bash
# Sends a signed bundle to a testing track of Google Play, with the Google Play Developer API.
# It only needs curl, jq and openssl, so that no other code is next to the key of the service account.
# See docs/releases.md.
#
# Usage: upload-google-play.sh <signed bundle>
#
# PLAY_TRACK is the track, "internal" by default. PLAY_RELEASE_STATUS is "completed" by default, and "draft"
# leaves the release for a maintainer to finish in Play Console.
set -euo pipefail

bundle=$1

: "${PLAY_SERVICE_ACCOUNT_JSON:?The secret with the key of the service account is missing}"
track=${PLAY_TRACK:-internal}
status=${PLAY_RELEASE_STATUS:-completed}

package_name=net.grupoefe.holamundo
api=https://androidpublisher.googleapis.com/androidpublisher/v3/applications/$package_name
upload_api=https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/$package_name

fail() {
    echo "error: $*" >&2
    exit 1
}

[[ -f $bundle ]] || fail "$bundle does not exist"
[[ $status == completed || $status == draft ]] || fail "PLAY_RELEASE_STATUS has to be completed or draft, and not $status"

private=$(mktemp -d)
trap 'rm -rf "$private"' EXIT

base64url() {
    openssl base64 -A | tr '+/' '-_' | tr -d '='
}

# The key signs a request that is valid for ten minutes, and Google answers with a token for one hour.
# https://developers.google.com/identity/protocols/oauth2/service-account#httprest
jq -er .private_key <<<"$PLAY_SERVICE_ACCOUNT_JSON" >"$private/key.pem" ||
    fail "the secret is not the JSON key of a service account"
account=$(jq -er .client_email <<<"$PLAY_SERVICE_ACCOUNT_JSON")
now=$(date +%s)
header=$(printf '{"alg":"RS256","typ":"JWT"}' | base64url)
claims=$(jq -cn --arg iss "$account" --argjson iat "$now" '{
    iss: $iss,
    scope: "https://www.googleapis.com/auth/androidpublisher",
    aud: "https://oauth2.googleapis.com/token",
    iat: $iat,
    exp: ($iat + 600)
}' | base64url)
signature=$(printf '%s.%s' "$header" "$claims" | openssl dgst -sha256 -sign "$private/key.pem" -binary | base64url)

answer=$(curl --silent --show-error --max-time 60 https://oauth2.googleapis.com/token \
    --data-urlencode grant_type=urn:ietf:params:oauth:grant-type:jwt-bearer \
    --data-urlencode "assertion=$header.$claims.$signature")
token=$(jq -er .access_token <<<"$answer" 2>/dev/null) ||
    fail "Google did not accept the key of the service account: $(jq -c 'del(.access_token)' <<<"$answer" 2>/dev/null || echo "$answer")"
if [[ -n ${GITHUB_ACTIONS:-} ]]; then echo "::add-mask::$token"; fi

# Calls the API, and stops with the answer of Google if it is an error.
call() {
    local answer code
    answer=$(curl --silent --show-error --max-time 300 --write-out '\n%{http_code}' \
        --header "Authorization: Bearer $token" "$@")
    code=${answer##*$'\n'}
    answer=${answer%$'\n'*}
    if [[ $code != 2* ]]; then
        echo "error: Google Play answered $code: $(jq -c '.error | {status, message}' <<<"$answer" 2>/dev/null || echo "$answer")" >&2
        if grep -q 'draft app' <<<"$answer"; then
            echo "Nobody has published the app yet. Set the variable PLAY_RELEASE_STATUS to draft, and finish the release in Play Console." >&2
        fi
        return 1
    fi
    printf '%s' "$answer"
}

# All the changes are in an edit, which Google Play applies as a whole when it is committed.
# https://developers.google.com/android-publisher/edits
edit=$(call --request POST "$api/edits" --header 'Content-Type: application/json' --data '{}' | jq -er .id)

echo "Tracks of $package_name:"
call "$api/edits/$edit/tracks" | jq -r '.tracks[]? | "  \(.track)"'

version_code=$(call --request POST "$upload_api/edits/$edit/bundles?uploadType=media" \
    --header 'Content-Type: application/octet-stream' --data-binary "@$bundle" | jq -er .versionCode)

release=$(jq -cn --arg track "$track" --arg code "$version_code" --arg status "$status" \
    '{track: $track, releases: [{versionCodes: [$code], status: $status}]}')
call --request PUT "$api/edits/$edit/tracks/$track" --header 'Content-Type: application/json' --data "$release" >/dev/null

call --request POST "$api/edits/$edit:commit" --header 'Content-Length: 0' >/dev/null

echo "Google Play has the version code $version_code in the track $track, with the status $status."
