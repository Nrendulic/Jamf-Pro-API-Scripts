#!/bin/zsh

#authentication - you can fill in these lines and add your information if you don't want to be prompted interactively when the script runs
#the jamfUrl should be exactly what you type into the address bar to access Jamf (no slash at the end)
jamfUrl=
apiUser=
apiPassword=

if [ -z $jamfUrl ]; then
	echo "Please enter the Jamf Pro URL (with no slash at the end):"
	read -r jamfUrl
fi 

if [ -z $apiUser ]; then
	echo "Please enter your Jamf Pro username:"
	read -r apiUser
fi 

if [ -z $apiPassword ]; then 
	echo "Please enter the Jamf Pro password for account: $apiUser:"
	read -r -s apiPassword
fi

#encoding credentials so they aren't sent in plaintext
encodedCreds=$(printf "$apiUser:$apiPassword" | iconv -t ISO-8859-1 | base64 -i -)

#using encoded credentials to get bearer token
bearerToken=$(curl -s "${jamfUrl}/api/v1/auth/token" -H "Authorization: Basic $encodedCreds" -X POST | jq -r '.token')

#setting field separator to newline
IFS=$'\n'

#search number - you can fill in the search number here if you don't want to be prompted
#this search should have less than 2000 computers in it
searchNumber=
if [ -z $searchNumber ]; then
	echo "Please enter the number of the advanced computer search you want to send the command to:"
	read -r searchNumber
fi 

#recovery password - you can fill in the recovery password here if you don't want to be prompted
recoveryPassword=
if [ -z $recoveryPassword ]; then
	echo "Please enter the recovery password you would like to set on these computers:"
	read -r recoveryPassword
	echo "Password will be set to $recoveryPassword"
fi

#looping through computers in advanced search
computers=($(curl -s "${jamfUrl}/JSSResource/advancedcomputersearches/id/$searchNumber" -H "Accept: application/json" -H "Authorization: Bearer ${bearerToken}" -X GET | jq ".advanced_computer_search.computers[].id" ))
	for computerID in "${computers[@]}"; do
		#get the Management ID for computers in the search
		echo "Processing computer number $computerID"
		managementID=$(curl -s "${jamfUrl}/api/preview/computers?page-size=2000" -H "Accept: application/json" -H "Authorization: Bearer ${bearerToken}" | jq -r '.results[] | select (.id=='\"$computerID\"') | .managementId' )
		#send the recovery lock command
		curl -s "${jamfUrl}/api/preview/mdm/commands" -H "Content-Type: application/json" -H "Authorization: Bearer ${bearerToken}" -X POST -d "{\"clientData\":[{\"managementId\":\""$managementID"\",\"clientType\":\"COMPUTER\"}],\"commandData\":{\"commandType\": \"SET_RECOVERY_LOCK\",\"newPassword\":\""$recoveryPassword"\"}}"	1 > /dev/null
		echo "Recovery Lock command sent to computer number $computerID."
	done

#cleaning up
curl -s -k "${jamfUrl}/api/v1/auth/invalidate-token" -H "Authorization: Bearer ${bearerToken}" -X POST
unset IFS

echo "Complete. All computers in the advanced search have been sent the Recovery Lock command."