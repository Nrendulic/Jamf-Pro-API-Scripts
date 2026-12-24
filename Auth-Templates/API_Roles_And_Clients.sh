#!/bin/bash


jamfUrl="https://yourInstance.jamfcloud.com"
clientSecret="yourClientSecret"
clientId="yourClientId"

getAccessToken() {
	tokenResponse=$(curl --silent --location --request POST "${jamfUrl}/api/oauth/token" \
		--header "Content-Type: application/x-www-form-urlencoded" \
		--data-urlencode "client_id=${clientId}" \
		--data-urlencode "grant_type=client_credentials" \
		--data-urlencode "client_secret=${clientSecret}")
	bearerToken=$(echo "$tokenResponse" | plutil -extract access_token raw -)
}

getAccessToken 

/usr/bin/curl --silent --header "authorization: Bearer ${bearerToken}" -H "Content-Type: application/xml" "$jamfUrl"/JSSResource/computers