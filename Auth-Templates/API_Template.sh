#!/bin/bash

# Variables
jamfUrl="https://yourInstance.jamfcloud.com" # Replace with your Jamf Pro URL
apiUser="yourApiUser" # Replace with your API username
apiPassword="yourApiPassword" # Replace with your API password
endpoint="/api/v1/yourEndpoint" # Replace with the endpoint for the POST call
payload='{
  "key": "value" 
}' # Replace with your JSON payload

# 1. Get Bearer Token
tokenResponse=$(curl -su "$apiUser:$apiPassword" -X POST "$jamfUrl/api/v1/auth/token" -H "Accept: application/json")
bearerToken=$(echo $tokenResponse | jq -r '.token')

# Check if token was retrieved successfully
if [ -z "$bearerToken" ]; then
  echo "Failed to retrieve Bearer Token"
  exit 1
fi

echo "Bearer Token Retrieved: $bearerToken"

# 2. Make POST call
postResponse=$(curl -X POST "$jamfUrl$endpoint" \
  -H "Authorization: Bearer $bearerToken" \
  -H "Content-Type: application/json" \
  -d "$payload")

# Output the response
echo "POST Response:"
echo "$postResponse"

# 3. Expire the token (optional, for security)
curl -X POST "$jamfUrl/api/v1/auth/invalidate-token" \
  -H "Authorization: Bearer $bearerToken"

echo "Bearer Token Invalidated"
