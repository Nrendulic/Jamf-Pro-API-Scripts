#!/bin/sh

jamfUrl="https://yourInstance.jamfcloud.com"
apiUser="yourApiUser"
apiPassword="yourApiPassword"
staticGroup="staticGroupName"

# List of users to add
users=("username1" "username2" "username3")

for user in "${users[@]}"; do
  groupData="<user_group><user_additions><user><username>${user}</username></user></user_additions></user_group>"
  response=$(curl -sku "${apiUser}:${apiPassword}" \
      -H "Content-Type: text/xml" \
      -d "${groupData}" \
      -X PUT \
      "${jamfUrl}/JSSResource/usergroups/name/$(echo ${staticGroup} | sed 's/ /%20/g')")

  echo "Response for user ${user}:"
  echo "${response}"
done
