#!/bin/bash
#########################################################################################################
# Script Objective:
# Renew Management Framework for Computer Group
#
#########################################################################################################

# server connection information
#Enter URL and port if required
jamfUrl="https://yourInstance.jamfcloud.com"

#Enter a local Jamf Pro user here
apiUser="yourApiUser"
apiPassword="yourApiPassword"

# Replace with Static or Smart Group Number
computerGroupIDNumber="28" 

########################################
######  DO NOT MODIFY BELOW THIS #######
########################################

# created base64-encoded credentials
encodedCredentials=$( printf "$apiUser:$apiPassword" | /usr/bin/iconv -t ISO-8859-1 | /usr/bin/base64 -i - )

#echo encodedCredentials: "$encodedCredentials"

# generate an auth token
tokenResponse=$( /usr/bin/curl "$jamfUrl/api/v1/auth/token" \
--silent \
--request POST \
--header "Authorization: Basic $encodedCredentials" )

bearerToken=$( /usr/bin/awk -F \" '/token/{ print $4 }' <<< "$tokenResponse" | /usr/bin/xargs )

computerGroupCheck=$(curl -X 'GET' \
"$jamfUrl/JSSResource/computergroups/id/$computerGroupIDNumber" 2>/dev/null \
-H 'accept: application/xml' \
-H "Authorization: Bearer $bearerToken")

computerIDsInGroup=$(echo "$computerGroupCheck" | xmllint --xpath '/computer_group/computers/computer/id/text()' -)

echo "Computer IDs found in Smart Group ID: $computerGroupIDNumber are: $computerIDsInGroup"

for searchID in $computerIDsInGroup; do

	curl --request POST \
	--url "$jamfUrl/api/v1/jamf-management-framework/redeploy/$searchID" \
	--header 'Accept: application/json' \
	--header "Authorization: Bearer $bearerToken"

done

# expire the auth token
/usr/bin/curl "$jamfUrl/uapi/auth/invalidateToken" \
--silent \
--request POST \
--header "Authorization: Bearer $bearerToken"

exit 0