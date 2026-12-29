#!/bin/bash

# Jamf Pro API credentials
jamfUrl="https://yourInstance.jamfcloud.com"
apiUser="yourApiUser"
apiPassword="yourApiPassword"
computerIds="101,102,103,104"  # Comma-separated list of computer IDs

# Fetch Bearer Token
echo "Fetching Bearer Token..."
tokenResponse=$(curl -s -X POST "$jamfUrl/api/v1/auth/token" \
  -u "$apiUser:$apiPassword" \
  -H "Accept: application/json")

# Extract token
bearerToken=$(echo "$tokenResponse" | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')

if [[ -z "$bearerToken" ]]; then
  echo "Failed to retrieve Bearer Token"
  exit 1
fi

echo "Bearer Token obtained successfully."

# Convert comma-separated IDs to an array
IFS=',' read -r -a idArray <<< "$computerIds"

# Iterate over each computer ID
for computerId in "${idArray[@]}"; do
  echo "Running Jamf Management Framework for Computer ID: $computerId"

  response=$(curl -s -X POST "$jamfUrl/api/v1/jamf-management-framework/redeploy/$computerId" \
    -H "Authorization: Bearer $bearerToken" \
    -H "Accept: application/json")

  echo "Response for Computer ID $computerId: $response"
done

# Invalidate the Bearer Token
echo "Invalidating Bearer Token..."
curl -s -X POST "$jamfUrl/api/v1/auth/invalidate-token" \
  -H "Authorization: Bearer $bearerToken"

echo "Script execution completed."
