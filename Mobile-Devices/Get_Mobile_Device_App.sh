#!/bin/bash

# --- CONFIGURATION ---
jamfUrl="https://yourInstance.jamfcloud.com"
apiUser="yourApiUser"
apiPassword="yourApiPassword"
appID="123"  # Replace with the actual app ID

# --- GET BEARER TOKEN USING BASIC AUTH ---
basicAuth=$(echo -n "$apiUser:$apiPassword" | base64)

tokenResponse=$(curl -s -X POST "$jamfUrl/api/v1/auth/token" \
  -H "accept: application/json" \
  -H "Authorization: Basic $basicAuth")

bearerToken=$(echo "$tokenResponse" | awk -F'"' '/token/{print $4}')

# --- CALL CLASSIC API WITH BEARER TOKEN ---
appInfo=$(curl -s -H "Authorization: Bearer $bearerToken" \
  "$jamfUrl/JSSResource/mobiledeviceapplications/id/$appID")

# --- OUTPUT ---
echo "$appInfo"
