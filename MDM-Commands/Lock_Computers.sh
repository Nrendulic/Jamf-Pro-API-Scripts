#!/bin/zsh

# API login
bearerToken=""
jamfUrl="https://yourInstance.jamfcloud.com"
clientId="yourClientId"
clientSecret="yourClientSecret"

# Create Token
tokenResponse=$(curl --location --request POST "$jamfUrl/api/oauth/token" \
     --header "Content-Type: application/x-www-form-urlencoded" \
     --data-urlencode "client_id=$clientId" \
    --data-urlencode "grant_type=client_credentials" \
     --data-urlencode "client_name=lock_Device" \
     --data-urlencode "client_secret=$clientSecret")

  

# Catch Token
bearerToken=$(echo "$tokenResponse" | plutil -extract access_token raw -)


# Jamf Pro Management ID
deviceID=46

# test for 1st command
echo "$deviceID"

# Execute Device Lock Command
curl -s -H "Authorization: Bearer ${bearerToken}" "$jamfUrl/JSSResource/computercommands/command/DeviceLock/passcode/615243/id/$deviceID" -H "Content-Type: application/xml" -X POST