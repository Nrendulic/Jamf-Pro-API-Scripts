#!/bin/zsh

jamfUrl="https://yourInstance.jamfcloud.com"

apiUser="yourApiUser"
apiPassword="yourApiPassword"


encodedCreds=$(printf "$apiUser:$apiPassword" | iconv -t ISO-8859-1 | base64 -i -)
bearerToken=$(curl -s "${jamfUrl}/api/v1/auth/token" -H "Authorization: Basic $encodedCreds" -X POST | jq -r '.token')


recoveryPassword="yourRecoveryPassword"

computerId="yourComputerId"

managementID=$(curl -s "${jamfUrl}/api/preview/computers?page-size=2000" -H "Accept: application/json" -H "Authorization: Bearer ${bearerToken}" | jq -r '.results[] | select (.id=='\"$computerId\"') | .managementId' )

curl -s "${jamfUrl}/api/preview/mdm/commands" -H "Content-Type: application/json" -H "Authorization: Bearer ${bearerToken}" -X POST -d "{\"clientData\":[{\"managementId\":\""$managementID"\",\"clientType\":\"COMPUTER\"}],\"commandData\":{\"commandType\": \"SET_RECOVERY_LOCK\",\"newPassword\":\""$recoveryPassword"\"}}" 1 > /dev/null

echo "Recovery Lock command sent to computer number $computerId."

