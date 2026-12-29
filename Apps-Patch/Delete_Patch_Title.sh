#!/bin/bash

# Variables
jamfUrl="https://yourInstance.jamfcloud.com"
apiUser="yourApiUser"
apiPassword="yourApiPassword"
patchId="123"  # Replace with the patch software title ID you want to delete

# Encode credentials
encodedCreds=$(printf "%s:%s" "$apiUser" "$apiPassword" | base64)

# Delete the patch
curl -X DELETE "$jamfUrl/JSSResource/patchsoftwaretitles/id/$patchId" \
  -H "Authorization: Basic $encodedCreds" \
  -H "Accept: application/xml"

echo "Attempted to delete patch software title with ID $patchId"
