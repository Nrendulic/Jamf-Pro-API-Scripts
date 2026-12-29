#!/bin/bash

#Values to update
apiUser="yourApiUser"
apiPassword="yourApiPassword"
jamfUrl="https://yourInstance.jamfcloud.com"
appid="21"
version="11.32"

#mac or iOS - Set these to configure for mac apps or iOS apps
#Options to enter: mac_application or mobile_device_application
endpoint="mac_application"
#Options to enter: mac or mobiledevice
api="mac"


# created base64-encoded credentials
encodedCredentials=$( printf "$apiUser:$apiPassword" | /usr/bin/iconv -t ISO-8859-1 | /usr/bin/base64 -i - )

# generate an auth token
tokenResponse=$( /usr/bin/curl -k "$jamfUrl/api/v1/auth/token" \
--silent \
--request POST \
--header "Authorization: Basic $encodedCredentials" )

# parse tokenResponse for token, omit expiration
bearerToken=$( /usr/bin/awk -F \" '/token/{ print $4 }' <<< "$tokenResponse" | /usr/bin/xargs )

#response=$(curl -s -u "$apiUser":"$apiPassword" "$jamfUrl"/api/v1/auth/token -X POST)
#bearerToken=$(echo "$response" | plutil -extract token raw -)
echo $bearerToken
curl  -H "content-type: text/xml"  -H "Authorization: Bearer $bearerToken" "$jamfUrl"/JSSResource/"$api"applications/id/"$appid" -X PUT -d "<"$endpoint"><general><version>"$version"</version></general></"$endpoint">"