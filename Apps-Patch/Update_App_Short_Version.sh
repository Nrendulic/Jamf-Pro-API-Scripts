#!/bin/bash

#App ID we are changing the version on
appId=""

#Jamf Pro URL. Add :8443 if needed to log into Jamf Pro. Do no include trailing / in URL ex..https://yourInstance.jamfcloud.com
jamfUrl="https://yourInstance.jamfcloud.com"

#API Username and password
apiUser="yourApiUser"
apiPassword="yourApiPassword"

#Short version we are setting to
version=""


curl $jamfUrl/JSSResource/mobiledeviceapplications/id/$appId \
-X PUT \
-H "Content-type: text/xml" \
-u $apiUser:$apiPassword \
-s \
-d "
<mobile_device_application>
		<general>
			<version>$version</version>
		</general>
	</mobile_device_application>"