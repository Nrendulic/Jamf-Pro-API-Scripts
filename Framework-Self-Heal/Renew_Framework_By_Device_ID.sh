#!/bin/bash
#########################################################################################################
# Script Objective:
# Renew Management Framework via device ID. Can target individual machines or by multiple ID's
#
# Authentication method is using Bearer Token
# Last Modified: 4/26/2022 by Steven Moore
#########################################################################################################
​
# server connection information
#Enter URL and port if required
jamfUrl="https://yourInstance.jamfcloud.com"
​
#Enter a local Jamf Pro user here
apiUser="yourApiUser"
apiPassword="yourApiPassword"
​
#Machines targeted. For indiviual machines just enter the ID. For multiple machines enter each ID in the following format {1,3,4,8}
computerIds="{2,3}"
​
​
########################################
######  DO NOT MODIFY BELOW THIS #######
########################################
​
#echo requestBody: "$requestBody"
​
# created base64-encoded credentials
encodedCredentials=$( printf "$apiUser:$apiPassword" | /usr/bin/iconv -t ISO-8859-1 | /usr/bin/base64 -i - )
​
#echo encodedCredentials: "$encodedCredentials"
​
# generate an auth token
tokenResponse=$( /usr/bin/curl "$jamfUrl/api/v1/auth/token" \
--silent \
--request POST \
--header "Authorization: Basic $encodedCredentials" )
​
#echo tokenResponse: "$tokenResponse"
​
# parse tokenResponse for token, omit expiration
bearerToken=$( /usr/bin/awk -F \" '/token/{ print $4 }' <<< "$tokenResponse" | /usr/bin/xargs )
​
#echo token: "$bearerToken"
​
#Run CURL command that reinstalls management framework 
curl --request POST \
--url $jamfUrl/api/v1/jamf-management-framework/redeploy/$computerIds \
--header 'Accept: application/json' \
--header "Authorization: Bearer $bearerToken"
​
# expire the auth token
/usr/bin/curl "$jamfUrl/uapi/auth/invalidateToken" \
--silent \
--request POST \
--header "Authorization: Bearer $bearerToken"
​
exit 0
