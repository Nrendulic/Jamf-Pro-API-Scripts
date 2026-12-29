#!/usr/bin/env bash
# delete_jamf_mobile_device.sh
# Delete a Jamf Pro mobile device inventory record by ID.
# Requires: curl, jq

set -Eeuo pipefail

usage() {
  cat <<EOF
Usage:
  $0 -b <jamfUrl> -i <deviceId> [-y] [ -u <apiUser> [-p <apiPassword>] | -c <clientId> -s <clientSecret> ]

Examples:
  # Username/password token:
  $0 -b https://yourInstance.jamfcloud.com -i 1234 -u yourApiUser -p 'yourApiPassword' -y

  # Username, prompt for password:
  $0 -b https://yourInstance.jamfcloud.com -i 1234 -u yourApiUser -y

  # OAuth client credentials:
  $0 -b https://yourInstance.jamfcloud.com -i 1234 -c yourClientId -s 'yourClientSecret' -y
EOF
  exit 2
}

requireBin() { command -v "$1" >/dev/null 2>&1 || { echo "Missing dependency: $1" >&2; exit 1; }; }

jamfUrl=""
deviceId=""
apiUser=""
apiPassword=""
clientId=""
clientSecret=""
assumeYes=0

while getopts ":b:i:u:p:c:s:y" opt; do
  case $opt in
    b) jamfUrl="${OPTARG%/}" ;;
    i) deviceId="$OPTARG" ;;
    u) apiUser="$OPTARG" ;;
    p) apiPassword="$OPTARG" ;;
    c) clientId="$OPTARG" ;;
    s) clientSecret="$OPTARG" ;;
    y) assumeYes=1 ;;
    *) usage ;;
  esac
done

[[ -z "$jamfUrl" || -z "$deviceId" ]] && usage

if [[ -n "$apiUser" && -z "$clientId" ]]; then
  [[ -z "$apiPassword" ]] && { read -r -s -p "Jamf password for ${apiUser}: " apiPassword; echo; }
elif [[ -n "$clientId" && -n "$clientSecret" ]]; then
  : # ok
else
  echo "Provide either -u (and optionally -p) OR -c and -s." >&2
  usage
fi

requireBin curl
requireBin jq
requireBin base64

bearerToken=""
tokenKind=""  # v1 | oauth

getTokenUserPass() {
  local resp
  resp=$(curl -sS -X POST \
    -H "Accept: application/json" \
    -u "${apiUser}:${apiPassword}" \
    "${jamfUrl}/api/v1/auth/token") || { echo "Auth request failed"; exit 1; }

  bearerToken=$(printf "%s" "$resp" | jq -r '.token // empty')
  [[ -z "$bearerToken" ]] && { echo "Failed to obtain token from /api/v1/auth/token" >&2; echo "$resp" >&2; exit 1; }
  tokenKind="v1"
}

getTokenOauth() {
  local resp

  # Preferred: form-body with URL-encoding (avoids -u splitting on ':' and special chars)
  resp=$(curl -sS -X POST "${jamfUrl}/api/oauth/token" \
    -H "Accept: application/json" \
    -H "Content-Type: application/x-www-form-urlencoded" \
    --data "grant_type=client_credentials" \
    --data-urlencode "client_id=${clientId}" \
    --data-urlencode "client_secret=${clientSecret}") || { echo "OAuth request failed"; exit 1; }

  bearerToken=$(printf "%s" "$resp" | jq -r '.access_token // empty')

  # Fallback: Basic auth header if proxies demand it
  if [[ -z "$bearerToken" ]]; then
    local basicAuth
    basicAuth=$(printf '%s:%s' "$clientId" "$clientSecret" | base64)
    resp=$(curl -sS -X POST "${jamfUrl}/api/oauth/token" \
      -H "Accept: application/json" \
      -H "Authorization: Basic ${basicAuth}" \
      -H "Content-Type: application/x-www-form-urlencoded" \
      --data "grant_type=client_credentials") || { echo "OAuth request failed"; exit 1; }
    bearerToken=$(printf "%s" "$resp" | jq -r '.access_token // empty')
  fi

  [[ -z "$bearerToken" ]] && { echo "Failed to obtain access_token from /api/oauth/token" >&2; echo "$resp" >&2; exit 1; }
  tokenKind="oauth"
}

invalidateTokenIfPossible() {
  # Only works for v1 user/pass tokens
  if [[ "$tokenKind" == "v1" && -n "$bearerToken" ]]; then
    curl -sS -X POST -H "Authorization: Bearer ${bearerToken}" "${jamfUrl}/api/v1/auth/invalidate-token" >/dev/null || true
  fi
}

cleanup() { invalidateTokenIfPossible; }
trap cleanup EXIT

# Acquire token
if [[ -n "$apiUser" ]]; then
  getTokenUserPass
else
  getTokenOauth
fi

# Confirm unless -y
if [[ $assumeYes -ne 1 ]]; then
  read -r -p "Delete mobile device ID ${deviceId} from ${jamfUrl}? Type the ID to confirm: " confirm
  [[ "$confirm" != "$deviceId" ]] && { echo "Aborted"; exit 1; }
fi

# Optional preflight (non-fatal). Helps distinguish 404 vs perms vs server error later.
curl -sS -H "Authorization: Bearer ${bearerToken}" \
  "${jamfUrl}/JSSResource/mobiledevices/id/${deviceId}" >/dev/null || true

# Delete
httpCode=$(curl -sS -o /dev/null -w "%{http_code}" -X DELETE \
  -H "Authorization: Bearer ${bearerToken}" \
  "${jamfUrl}/JSSResource/mobiledevices/id/${deviceId}")

case "$httpCode" in
  200|204)
    echo "Deleted mobile device ID ${deviceId}."
    ;;
  401|403)
    echo "Not authorized to delete ID ${deviceId}. Check API role rights and Site scoping." >&2
    exit 1
    ;;
  404)
    echo "ID ${deviceId} not found." >&2
    exit 1
    ;;
  409)
    echo "Conflict deleting ID ${deviceId}. The record may be orphaned or duplicated." >&2
    exit 1
    ;;
  500|502|503)
    echo "Server error (${httpCode}) deleting ID ${deviceId}. Check Jamf logs with request ID." >&2
    exit 1
    ;;
  *)
    echo "Unexpected HTTP ${httpCode} deleting ID ${deviceId}." >&2
    exit 1
    ;;
esac
