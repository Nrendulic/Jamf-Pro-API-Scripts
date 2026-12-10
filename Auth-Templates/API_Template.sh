#!/bin/bash

# Variables
JAMF_URL="https://your-jamf-pro-instance.jamfcloud.com" # Replace with your Jamf Pro URL
USERNAME="user9" # Replace with your API username
PASSWORD="REDACTED_PASSWORD_10" # Replace with your API password
ENDPOINT="/your/desired/endpoint" # Replace with the endpoint for the POST call
PAYLOAD='{
  "key": "value" 
}' # Replace with your JSON payload

# 1. Get Bearer Token
response=$(curl -su "$USERNAME:$PASSWORD" -X POST "$JAMF_URL/api/v1/auth/token" -H "Accept: application/json")
token=$(echo $response | jq -r '.token')

# Check if token was retrieved successfully
if [ -z "$token" ]; then
  echo "Failed to retrieve Bearer Token"
  exit 1
fi

echo "Bearer Token Retrieved: $token"

# 2. Make POST call
post_response=$(curl -X POST "$JAMF_URL$ENDPOINT" \
  -H "Authorization: Bearer $token" \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD")

# Output the response
echo "POST Response:"
echo "$post_response"

# 3. Expire the token (optional, for security)
curl -X POST "$JAMF_URL/api/v1/auth/invalidate-token" \
  -H "Authorization: Bearer $token"

echo "Bearer Token Invalidated"
