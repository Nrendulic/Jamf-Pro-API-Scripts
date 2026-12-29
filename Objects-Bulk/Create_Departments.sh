#!/bin/bash

# Set your Jamf Pro server URL, username, and password
jamfUrl="https://yourInstance.jamfcloud.com"
apiUser="yourApiUser"
apiPassword="yourApiPassword"

# Create an array with the department names
#departments=("Department 1" "Department 2" "Department 3")

# OR

# Generate an array with the department names (Department 1 - 100)
#departments=()
#for i in {7..25}; do
#    departments+=("Department $i")
#done

# Define the function to create a department via the Jamf Pro API
createDepartment() {
    local departmentName="$1"
    local xml="<department><name>${departmentName}</name></department>"

    curl -s -u "${apiUser}:${apiPassword}" \
         -X POST \
         -H "Content-Type: application/xml" \
         -d "${xml}" \
         "${jamfUrl}/JSSResource/departments/id/0"
}

# Iterate through the departments array and create each department
for department in "${departments[@]}"; do
    echo "Creating ${department}..."
    createDepartment "${department}"
done
