#!/bin/bash

# Credentials and Jamf URL
apiUser="yourApiUser"
apiPassword="yourApiPassword"
jamfUrl="https://yourInstance.jamfcloud.com"

# Encode credentials to Base64
basicAuth=$(echo -n "$apiUser:$apiPassword" | base64)

# Get bearer token and full JSON response
tokenResponse=$(curl -sk -X POST "$jamfUrl/api/v1/auth/token" \
  -H "accept: application/json" \
  -H "Authorization: Basic $basicAuth")

# Extract token and expiration using jq
bearerToken=$(echo "$tokenResponse" | jq -r '.token')
expires=$(echo "$tokenResponse" | jq -r '.expires')

# Check if token was retrieved successfully
if [[ "$bearerToken" == "null" || -z "$bearerToken" ]]; then
  echo "Failed to retrieve token. Full response:"
  echo "$tokenResponse"
  exit 1
else
  echo "Bearer Token:"
  echo "$bearerToken"
  echo
  echo "Expires At (UTC):"
  echo "$expires"
fi
