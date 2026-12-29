#!/bin/bash
####################################################################################################
#                     
# THIS SCRIPT IS NOT AN OFFICIAL PRODUCT OF JAMF
# AS SUCH IT IS PROVIDED WITHOUT WARRANTY OR SUPPORT
#
# BY USING THIS SCRIPT, YOU AGREE THAT JAMF
# IS UNDER NO OBLIGATION TO SUPPORT, DEBUG, OR OTHERWISE
# MAINTAIN THIS SCRIPT
#
####################################################################################################
#
# DESCRIPTION
# This script updates the Jamf Pro Binary on all computers within a SmartGroup.
# For additional error logging you may need to install jq, a lightweight and flexible command-line JSON processor.
#
####################################################################################################

# Variable declarations
bearerToken=""
tokenExpirationEpoch="0"

# Set the Jamf Pro URL here if you want it hardcoded.
jamfUrl=""

# Set the username here if you want it hardcoded.
apiUser=""

# Set the password here if you want it hardcoded.
apiPassword=""

#Set the Computer Group ID here if you want it hardcoded.
computerGroup=""


# Function to gather and format bearer token
getBearerToken() {
	response=$(/usr/bin/curl -s -u "$apiUser":"$apiPassword" "$jamfUrl"/api/v1/auth/token -X POST)
	bearerToken=$(echo "$response" | plutil -extract token raw -)
	tokenExpiration=$(echo "$response" | plutil -extract expires raw - | awk -F . '{print $1}')
	tokenExpirationEpoch=$(date -j -f "%Y-%m-%dT%T" "$tokenExpiration" +"%s")
	echo "New bearer token generated."
	echo "Token valid until the following date/time UTC: " "$tokenExpiration"
}

# Function to check token expiration
checkTokenExpiration() {
	nowEpochUTC=$(date -j -f "%Y-%m-%dT%T" "$(date -u +"%Y-%m-%dT%T")" +"%s")
	if [[ tokenExpirationEpoch -lt nowEpochUTC ]]
	then
		echo "No valid token available, getting new token"
		getBearerToken
	fi
}

# Funtion to invalidate token
invalidateToken() {
	responseCode=$(/usr/bin/curl -w "%{http_code}" -H "Authorization: Bearer ${bearerToken}" $jamfUrl/api/v1/auth/invalidate-token -X POST -s -o /dev/null)
	if [[ ${responseCode} == 204 ]]
	then
		echo "Bearer token successfully invalidated"
		bearerToken=""
		tokenExpirationEpoch="0"
	elif [[ ${responseCode} == 401 ]]
	then
		echo "Bearer token already invalid"
	else
		echo "An unknown error occurred invalidating the bearer token"
	fi
}


# If the Jamf Pro URL, the account username and/or the account password have not been provided,
# the below will prompt the user to enter the necessary information.


if [[ -z "$jamfUrl" ]]; then
     read -p "Please enter your Jamf Pro server URL : " jamfUrl
fi

if [[ -z "$apiUser" ]]; then
     read -p "Please enter your Jamf Pro user account : " apiUser
fi

if [[ -z "$apiPassword" ]]; then
     read -p "Please enter the password for the $apiUser account: " -s apiPassword
     echo   # Force a new line
fi

if [[ -z "$computerGroup" ]]; then
     read -p "Please enter the Computer Group: " computerGroup
fi

# Remove the trailing slash from the Jamf Pro URL if needed.
jamfUrl=${jamfUrl%%/}

echo
echo "Credentials received"
echo

# Genrating bearer token
echo "Generating bearer token for server authentication..."
getBearerToken



# Get computer IDs from Smart Group and store them in an array
computerID=$(curl --silent --header "Authorization: Bearer ${bearerToken}" --header "Content-type: text/xml" --URL $jamfUrl/JSSResource/computergroups/id/$computerGroup | xmllint --format - | xmllint --xpath "//computer/id/text()" - | awk NF)



# starting loop to Issue Binary Self Heal
for computerID in $computerID;do

echo "Issuing Binary Self Heal to Computer ID:" $computerID

   # Make the API call and store the response in a variable
    response=$(curl -s -X POST --URL "${jamfUrl}/api/v1/jamf-management-framework/redeploy/${computerID}" -H "accept: application/json" -H "Authorization: Bearer ${bearerToken}")
    
    # Parse the JSON response and extract the httpStatus field
    httpStatus=$(echo "$response" | jq -r '.httpStatus')
    
    # Check the value of httpStatus and echo different messages accordingly
    if [ "$httpStatus" == "500" ]; then
        echo "Error: HTTP status 500 encountered for computer $computerID"
    elif [ "$httpStatus" == "200" ]; then
        echo "Binary Self Heal issued successfully for computer $computerID"
    elif [[ "$response" =~ "deviceId" && "$response" =~ "commandUuid" ]]; then
        echo "Binary Self Heal issued successfully for computer $computerID"
    else
        echo "Unexpected HTTP status $httpStatus encountered for computer $computerID"
    fi
    
    echo
done





# Invalidate bearer token (keep this at the end of the script)
echo "Invalidating bearer token..."
invalidateToken

exit