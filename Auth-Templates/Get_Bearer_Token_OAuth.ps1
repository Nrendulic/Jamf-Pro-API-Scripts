# Set Jamf Pro URL and OAuth Client Credentials
$JamfUrl = "https://yourdomain.jamfcloud.com"
$ClientId = "<your_client_id>"
$ClientSecret = "<your_client_secret>"

# Create authentication header
$Headers = @{
    "Content-Type" = "application/x-www-form-urlencoded"
}

# Prepare body for token request
$Body = @{
    "grant_type"    = "client_credentials"
    "client_id"     = $ClientId
    "client_secret" = $ClientSecret
}

# Request bearer token
$Response = Invoke-RestMethod -Method Post -Uri "$JamfUrl/api/oauth/token" -Headers $Headers -Body $Body

# Display the access token
$AccessToken = $Response.access_token
Write-Output "Access Token: $AccessToken"

# Optional: Add the token to Authorization header for future use
$AuthHeader = @{
    "Authorization" = "Bearer $AccessToken"
    "Accept"        = "application/json"
}

# Example API request (e.g., get Jamf Pro version)
$VersionResponse = Invoke-RestMethod -Uri "$JamfUrl/api/v1/jamf-pro-version" -Headers $AuthHeader -Method Get
Write-Output "Jamf Pro Version: $($VersionResponse.version)"
