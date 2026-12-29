#!/bin/bash

# Jamf Pro API Credentials (replace with your values)
jamfUrl="https://yourInstance.jamfcloud.com"
apiUser="yourApiUser"
apiPassword="yourApiPassword"

# Get an API Bearer Token (Jamf Pro 10.35+)
getBearerToken() {
    response=$(curl -s -X POST "$jamfUrl/api/v1/auth/token" \
        -H "Accept: application/json" \
        -u "$apiUser:$apiPassword")
    bearerToken=$(echo "$response" | awk -F'"token":"' '{print $2}' | awk -F'"' '{print $1}')
}

# Function to cancel a DDM Software Update command
cancelDdmCommand() {
    local commandId="$1"

    if [[ -z "$commandId" ]]; then
        echo "Error: No command ID provided."
        exit 1
    fi

    response=$(curl -s -X DELETE "$jamfUrl/api/v1/software-updates/commands/$commandId" \
        -H "Authorization: Bearer $bearerToken" \
        -H "Accept: application/json")

    if echo "$response" | grep -q "success"; then
        echo "Command $commandId successfully cancelled."
    else
        echo "Failed to cancel command $commandId. Response: $response"
    fi
}

# Get the token
getBearerToken

# Prompt user for the command ID
read -p "Enter the Command ID to cancel: " commandId

# Cancel the command
cancelDdmCommand "$commandId"

# Invalidate the token after use
curl -s -X POST "$jamfUrl/api/v1/auth/invalidate-token" \
    -H "Authorization: Bearer $bearerToken" > /dev/null

echo "Token invalidated."
