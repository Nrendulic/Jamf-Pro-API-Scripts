#!/bin/bash

#Prompt user for Jamf instance URL
read -p "Enter the URL for the Jamf instance: " jamfUrl

#Prompt user for login information for instance
read -p "Enter your username: " apiUser
read -p "Enter your password: " apiPassword

#Ask user what they want to look up in the instance
read -p "What would you like to get? " objectToGet

#Creating Bearer Token
tokenResponse=$(curl -su "$apiUser":"$apiPassword" "$jamfUrl"/api/v1/auth/token -X POST)
bearerToken=$(/usr/bin/plutil -extract token raw - <<< "$tokenResponse")

#Copy Bearer Token to clipboard
echo $bearerToken | pbcopy 

#Look up and format object user chose to look up
curl -ks "$jamfUrl/JSSResource/$objectToGet" -H "Authorization: Bearer $bearerToken" | xmllint --format -
