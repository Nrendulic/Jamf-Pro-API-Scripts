#!/bin/bash

server="https://JSSURL.jamfcloud.com"
username="USERNAME"
password="REDACTED_PASSWORD_2"
staticGroup="STATIC_GROUP_NAME"

# List of computers to add (use Jamf Pro computer IDs)
computers=("123" "456" "789")

for computerID in "${computers[@]}"; do
  groupData="<computer_group><computer_additions><computer><id>${computerID}</id></computer></computer_additions></computer_group>"

  response=$(curl -sku "${username}:${password}" \
      -H "Content-Type: text/xml" \
      -d "${groupData}" \
      -X PUT \
      "${server}/JSSResource/computergroups/name/$(echo ${staticGroup} | sed 's/ /%20/g')")

  echo "Response for computer ID ${computerID}:"
  echo "${response}"
done
