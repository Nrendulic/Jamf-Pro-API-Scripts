#!/bin/bash

# Jamf Pro settings
jamfUrl="https://yourInstance.jamfcloud.com"
clientId="yourClientId"
clientSecret="yourClientSecret"
staticGroup="staticGroupName"

# List of computer names (more user-friendly than IDs)
computers=("computerName1" "computerName2" "computerName3")

# Function: Get Bearer Token
getBearerToken() {
  response=$(curl -s -X POST "${jamfUrl}/api/v1/auth/token" \
    -u "${clientId}:${clientSecret}")
  bearerToken=$(echo "${response}" | awk -F '"' '/token/{print $4}')
  echo "${bearerToken}"
}

# Function: Get Computer ID from Name
getComputerID() {
  local computerName="$1"
  id=$(curl -s -H "Authorization: Bearer ${bearer}" -H "Accept: application/json" \
    "${jamfUrl}/JSSResource/computers/name/$(echo ${computerName} | sed 's/ /%20/g')" | \
    awk -F '[:,}]' '/"id":/{print $2; exit}')
  echo "${id}"
}

# Get Bearer Token
bearer=$(getBearerToken)

# Add computers to static group
for computer in "${computers[@]}"; do
  computerID=$(getComputerID "${computer}")

  if [[ -z "${computerID}" ]]; then
    echo "ERROR: Could not find computer: ${computer}"
    continue
  fi

  groupData="<computer_group><computer_additions><computer><id>${computerID}</id></computer></computer_additions></computer_group>"

  response=$(curl -s -H "Authorization: Bearer ${bearer}" \
    -H "Content-Type: text/xml" \
    -X PUT \
    -d "${groupData}" \
    "${jamfUrl}/JSSResource/computergroups/name/$(echo ${staticGroup} | sed 's/ /%20/g')")

  echo "Added ${computer} (ID: ${computerID}) to group ${staticGroup}"
done

# Invalidate token after use (good practice)
curl -s -X POST "${jamfUrl}/api/v1/auth/invalidate-token" -H "Authorization: Bearer ${bearer}" >/dev/null
