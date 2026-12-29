#!/bin/bash

read -p "Jamf URL (e.g. https://yourInstance.jamfcloud.com): " jamfUrl
read -p "API Username: " apiUser
read -s -p "API Password: " apiPassword
echo
read -p "Static Group Name: " staticGroup

read -p "Enter computer names separated by space: " -a computers

for computer in "${computers[@]}"; do
  computerID=$(curl -sku "${apiUser}:${apiPassword}" -H "Accept: application/xml" \
    "${jamfUrl}/JSSResource/computers/name/$(echo ${computer} | sed 's/ /%20/g')" | \
    xmllint --xpath "//computer/general/id/text()" - 2>/dev/null)

  if [[ -z "${computerID}" ]]; then
    echo "ERROR: Computer '${computer}' not found."
    continue
  fi

  groupData="<computer_group><computer_additions><computer><id>${computerID}</id></computer></computer_additions></computer_group>"

  response=$(curl -sku "${apiUser}:${apiPassword}" \
      -H "Content-Type: text/xml" \
      -d "${groupData}" \
      -X PUT \
      "${jamfUrl}/JSSResource/computergroups/name/$(echo ${staticGroup} | sed 's/ /%20/g')")

  echo "Added ${computer} (ID: ${computerID}) to group ${staticGroup}"
done
