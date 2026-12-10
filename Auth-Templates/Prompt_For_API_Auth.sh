#!/bin/bash

#Prompt user for Jamf instance URL
read -p "Enter the URL for the Jamf instance: " jamfInstance

#Prompt user for login information for instance
read -p "Enter your username: " username
read -p "Enter your password: " password

#Ask user what they want to look up in the instance
read -p "What would you like to get? " objectToGet

#Creating Bearer Token
authToken=$(curl -su "$username":"$password" "$jamfInstance"/api/v1/auth/token -X POST)
api_token=$(/usr/bin/plutil -extract token raw - <<< "$authToken")

#Copy Bearer Token to clipboard
echo $api_token | pbcopy 

#Look up and format object user chose to look up
curl -ks "$jamfInstance/JSSResource/$objectToGet" -H "Authorization: Bearer $api_token" | xmllint --format -
