#!/bin/bash

jamfUrl="https://yourInstance.jamfcloud.com"
apiUser="yourApiUser"
apiPassword="yourApiPassword"
staticGroup="staticGroupName"

# List of computers to add (use Jamf Pro computer IDs)
computers=("123" "456" "789")

for computerID in "${computers[@]}"; do
  groupData="<computer_group><computer_additions><computer><id>${computerID}</id></computer></computer_additions></computer_group>"

  response=$(curl -sku "${apiUser}:${apiPassword}" \
      -H "Content-Type: text/xml" \
      -d "${groupData}" \
      -X PUT \
      "${jamfUrl}/JSSResource/computergroups/name/$(echo ${staticGroup} | sed 's/ /%20/g')")

  echo "Response for computer ID ${computerID}:"
  echo "${response}"
done
