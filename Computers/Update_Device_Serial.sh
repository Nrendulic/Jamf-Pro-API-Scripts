#!/bin/bash

# Variables
apiUser="yourApiUser"
apiPassword="yourApiPassword"
basicAuth=$(echo -n $apiUser:$apiPassword | base64)
jamfUrl="https://yourInstance.jamfcloud.com"
deviceID=1234  # Replace with the actual device ID
newSerialNumber="newSerialNumber"  # Replace with the new serial number

# Get Bearer Token with Basic Auth
bearerToken=$(curl -sk -X POST "$jamfUrl/api/v1/auth/token" \
    -H "accept: application/json" \
    -H "Authorization: Basic $basicAuth" | jq -r .token)

# Check if the token was successfully obtained
if [ -z "$bearerToken" ]; then
    echo "Failed to get Bearer Token."
    exit 1
fi

# Update the device record with the new serial number
httpResponse=$(curl -sk -o /dev/null -w "%{http_code}" -X PUT "$jamfUrl/JSSResource/mobiledevices/id/$deviceID" \
    -H "Authorization: Bearer $bearerToken" \
    -H "content-type: application/xml" \
    -d "<mobile_device><general><serial_number>$newSerialNumber</serial_number></general></mobile_device>")

# Check if the update was successful based on HTTP status code
if [ "$httpResponse" -eq 201 ] || [ "$httpResponse" -eq 200 ]; then
    echo "Serial number updated successfully."
else
    echo "Failed to update the serial number. HTTP status code: $httpResponse"
fi
