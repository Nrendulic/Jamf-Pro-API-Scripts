#!/bin/bash

# Credentials and Jamf URL
jUNPW="username:user12"
jURL="https://yourjamfpro.jamfcloud.com"

# Encode credentials to Base64
basicAuth=$(echo -n "$jUNPW" | base64)

# Get bearer token and full JSON response
response=$(curl -sk -X POST "$jURL/api/v1/auth/token" \
  -H "accept: application/json" \
  -H "Authorization: Basic $basicAuth")

# Extract token and expiration using jq
bToken=$(echo "$response" | jq -r '.token')
expires=$(echo "$response" | jq -r '.expires')

# Check if token was retrieved successfully
if [[ "$bToken" == "null" || -z "$bToken" ]]; then
  echo "Failed to retrieve token. Full response:"
  echo "$response"
  exit 1
else
  echo "Bearer Token:"
  echo "$bToken"
  echo
  echo "Expires At (UTC):"
  echo "$expires"
fi
