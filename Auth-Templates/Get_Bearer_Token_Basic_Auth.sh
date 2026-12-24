#!/bin/bash

#This script uses the production API to acquire the bearer token using basic auth. In this example it uses the classic API or the production API to get data.

apiUser="yourApiUser"
apiPassword="yourApiPassword"
basicAuth=$(echo -n $apiUser:$apiPassword | base64)
jamfUrl="https://yourInstance.jamfcloud.com"

#Get Bearer Token with Basic Auth
bearerToken=$(curl -sk -X POST "$jamfUrl/api/v1/auth/token" -H "accept: application/json" -H "Authorization: Basic $basicAuth" | awk '/token/{print $3}' | tr -d '"'',')

#Use bearer token to get buildings in classic API. 
curl -sk -H "Authorization: Bearer $bearerToken" -H "accept: application/xml" "$jamfUrl/JSSResource/buildings" -X GET | xmllint --format -

#Use bearer token to get buildings in Production API. 
curl -X GET "$jamfUrl/api/v1/buildings" -H "accept: application/json" -H "Authorization: Bearer $bearerToken"
