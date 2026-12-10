#!/bin/bash


url="https://server.jamfcloud.com"
client_secret="REDACTED_SECRET_2"
client_id="REDACTED_CLIENT_ID_2"

getAccessToken() {
	response=$(curl --silent --location --request POST "${url}/api/oauth/token" \
		--header "Content-Type: application/x-www-form-urlencoded" \
		--data-urlencode "client_id=${client_id}" \
		--data-urlencode "grant_type=client_credentials" \
		--data-urlencode "client_secret=${client_secret}")
	access_token=$(echo "$response" | plutil -extract access_token raw -)
}

getAccessToken 

/usr/bin/curl --silent --header "authorization: Bearer ${access_token}" -H "Content-Type: application/xml" "$url"/JSSResource/computers