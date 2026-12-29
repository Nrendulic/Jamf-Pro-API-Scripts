#!/bin/zsh

# API login details
jamfUrl="https://yourInstance.jamfcloud.com"
clientId="yourClientId"
clientSecret="yourClientSecret"

# Device names (space separated list)
deviceNames=("MacBook-Pro-001" "MacBook-Air-002" "MacBook-iMac-003")

# Get Bearer Token
tokenResponse=$(curl --silent --location --request POST "$jamfUrl/api/oauth/token" \
    --header "Content-Type: application/x-www-form-urlencoded" \
    --data-urlencode "client_id=$clientId" \
    --data-urlencode "grant_type=client_credentials" \
    --data-urlencode "client_secret=$clientSecret")

# Extract Bearer Token
bearerToken=$(echo "$tokenResponse" | plutil -extract access_token raw -)

# Loop through device names
for deviceName in "${deviceNames[@]}"; do
    echo "Processing device: $deviceName"

    # Get Computer ID by Name
    computerID=$(curl --silent -H "Authorization: Bearer ${bearerToken}" \
        "$jamfUrl/JSSResource/computers/name/$(echo ${deviceName} | sed 's/ /%20/g')" \
        | xmllint --xpath "//computer/general/id/text()" - 2>/dev/null)

    if [[ -z "$computerID" ]]; then
        echo "ERROR: Could not find computer ID for device name: $deviceName"
        continue
    fi

    echo "Found ID: $computerID"

    # Send Device Lock Command
    curl -s -H "Authorization: Bearer ${bearerToken}" \
        "$jamfUrl/JSSResource/computercommands/command/DeviceLock/passcode/615243/id/${computerID}" \
        -H "Content-Type: application/xml" -X POST

    echo "Device Lock command sent to $deviceName (ID $computerID)"
done

# OPTIONAL: Invalidate token at the end (good practice)
curl -s -X POST "$jamfUrl/api/v1/auth/invalidate-token" \
    -H "Authorization: Bearer ${bearerToken}" >/dev/null
