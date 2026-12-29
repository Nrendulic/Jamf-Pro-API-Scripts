#!/bin/zsh

read -p "Jamf Pro URL: " jamfUrl
read -p "Device record type (MOBILE_DEVICE or COMPUTER) " deviceType
read -p "Computer or Device ID (grabbed from the records URL) " deviceID
read -p "Jamf Pro Username: " apiUser
read -s -p "Jamf Pro Password: " apiPassword
echo ""

# server connection information
#jamfUrl="https://yourInstance.jamfcloud.com"
#apiUser="yourApiUser"
#apiPassword="yourApiPassword"

# use base64 to encode credentials
encodedCredentials=$( printf "$apiUser:$apiPassword" | iconv -t ISO-8859-1 | base64 -i - )

# generate an auth token
tokenResponse=$( /usr/bin/curl "$jamfUrl/api/v1/auth/token" \
--silent \
--request POST \
--header "Authorization: Basic $encodedCredentials" )

# parse tokenResponse for token, omit expiration
bearerToken=$( /usr/bin/awk -F \" '/token/{ print $4 }' <<< "$tokenResponse" | /usr/bin/xargs )

/usr/bin/curl --request GET --url $jamfUrl'/api/v1/managed-software-updates/plans?page=0&page-size=100000&sort=planUuid%3Aasc&filter=device.deviceId=='$deviceID';device.objectType=='$deviceType --header "Authorization: Bearer $bearerToken" --header "Accept: application/json" 

# expire the auth token
/usr/bin/curl "$jamfUrl/api/v1/auth/invalidate-token" \
--silent \
--request POST \
--header "Authorization: Bearer $bearerToken"

exit 0