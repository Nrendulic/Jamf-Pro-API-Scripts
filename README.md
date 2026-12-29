# Jamf Pro API Scripts

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Bash and PowerShell scripts that call the Jamf Pro APIs (Classic API and Jamf Pro API) for everyday administration: getting tokens, managing static groups, sending MDM commands, repairing the management framework, checking managed software updates and making bulk changes.

## Before you run anything

- **Fill in the placeholders.** Values such as `https://yourInstance.jamfcloud.com`, `yourApiUser` or `yourApiPassword` stand in for your own server, accounts and credentials.
- **Keep credentials out of scripts.** Prefer Jamf Pro API Roles and Clients with only the privileges a script needs, and pass secrets as script parameters, environment variables or prompts rather than saving them in the file.
- **Test first.** Run against a test instance or a test Mac before production. Scripts marked *Destructive* delete data.

Run them from an admin Mac or Linux host with `curl` (some also use `jq`, `xmllint` or `plutil`). Most read the server URL and credentials from variables at the top of the script; a few prompt for them.

## Contents

<!-- CONTENTS:START -->
### [Apps-Patch](Apps-Patch)

Patch titles and app records.

| File | What it does |
|---|---|
| [`Delete_Patch_Title.sh`](Apps-Patch/Delete_Patch_Title.sh) | Delete a patch software title by ID |
| [`Update_App_Short_Version.sh`](Apps-Patch/Update_App_Short_Version.sh) | Change the short version on a mobile device app record |
| [`Update_App_Version.sh`](Apps-Patch/Update_App_Version.sh) | Update the version of a Mac or mobile app record (Classic API, bearer token) |

### [Auth-Templates](Auth-Templates)

Authentication starting points for API scripts.

| File | What it does |
|---|---|
| [`API_Roles_And_Clients.sh`](Auth-Templates/API_Roles_And_Clients.sh) | Get an access token with an API client ID and secret (API Roles and Clients) |
| [`API_Template.sh`](Auth-Templates/API_Template.sh) | Script template: get a token, call the API, invalidate the token |
| [`Get_Bearer_Token.sh`](Auth-Templates/Get_Bearer_Token.sh) | Get a bearer token with basic auth |
| [`Get_Bearer_Token_Basic_Auth.sh`](Auth-Templates/Get_Bearer_Token_Basic_Auth.sh) | Get a bearer token, then query buildings with the Classic and Jamf Pro APIs |
| [`Get_Bearer_Token_OAuth.ps1`](Auth-Templates/Get_Bearer_Token_OAuth.ps1) | PowerShell: get an OAuth access token from API client credentials |
| [`Prompt_For_API_Auth.sh`](Auth-Templates/Prompt_For_API_Auth.sh) | Prompt for the instance URL and credentials, then fetch any Classic API object |

### [Computers](Computers)

Computer records.

| File | What it does |
|---|---|
| [`Update_Device_Serial.sh`](Computers/Update_Device_Serial.sh) | Change the serial number on a computer record |

### [Framework-Self-Heal](Framework-Self-Heal)

Redeploy or renew the Jamf management framework.

| File | What it does |
|---|---|
| [`Binary_Self_Heal.sh`](Framework-Self-Heal/Binary_Self_Heal.sh) | Redeploy the Jamf binary to a list of computer IDs |
| [`Binary_Self_Heal_Smart_Group.sh`](Framework-Self-Heal/Binary_Self_Heal_Smart_Group.sh) | Redeploy the Jamf binary to every computer in a smart group |
| [`Renew_Framework_By_Device_ID.sh`](Framework-Self-Heal/Renew_Framework_By_Device_ID.sh) | Renew the MDM framework for a list of computer IDs |
| [`Renew_Framework_By_Group.sh`](Framework-Self-Heal/Renew_Framework_By_Group.sh) | Renew the MDM framework for every member of a group |

### [Groups](Groups)

Static group membership.

| File | What it does |
|---|---|
| [`Add_Computers_To_Static_Group_By_ID.sh`](Groups/Add_Computers_To_Static_Group_By_ID.sh) | Add computers to a static group by computer ID |
| [`Add_Computers_To_Static_Group_OAuth.sh`](Groups/Add_Computers_To_Static_Group_OAuth.sh) | Add computers to a static group by name, with API client credentials |
| [`Add_Computers_To_Static_Group_Prompt.sh`](Groups/Add_Computers_To_Static_Group_Prompt.sh) | Add computers to a static group by name, prompting for the details |
| [`Add_Users_To_Static_Group.sh`](Groups/Add_Users_To_Static_Group.sh) | Add users to a static user group |

### [MDM-Commands](MDM-Commands)

Send and audit MDM commands.

| File | What it does |
|---|---|
| [`Get_All_Computer_Wipe_Commands.sh`](MDM-Commands/Get_All_Computer_Wipe_Commands.sh) | List every Erase Device command sent to computers |
| [`Lock_Computers.sh`](MDM-Commands/Lock_Computers.sh) | Send Device Lock to a list of computer IDs |
| [`Lock_Computers_By_Name.sh`](MDM-Commands/Lock_Computers_By_Name.sh) | Send Device Lock to computers looked up by name |
| [`Reset_Recovery_Lock.sh`](MDM-Commands/Reset_Recovery_Lock.sh) | Clear the Recovery Lock password on a computer |
| [`Set_Recovery_Lock_Apple_Silicon.sh`](MDM-Commands/Set_Recovery_Lock_Apple_Silicon.sh) | Set a Recovery Lock password on Apple silicon Macs |

### [Mobile-Devices](Mobile-Devices)

Mobile device records.

| File | What it does |
|---|---|
| [`Delete_Mobile_Device.sh`](Mobile-Devices/Delete_Mobile_Device.sh) | Delete a mobile device record, with confirmation. Destructive |
| [`Get_Mobile_Device_App.sh`](Mobile-Devices/Get_Mobile_Device_App.sh) | Fetch a mobile device app record by ID |

### [Objects-Bulk](Objects-Bulk)

Create or delete objects in bulk.

| File | What it does |
|---|---|
| [`Create_Departments.sh`](Objects-Bulk/Create_Departments.sh) | Create departments from a list |
| [`Delete_All_Classes.sh`](Objects-Bulk/Delete_All_Classes.sh) | Delete every class (bearer token). Destructive |
| [`Delete_Classes_Basic_Auth.sh`](Objects-Bulk/Delete_Classes_Basic_Auth.sh) | Delete every class (basic auth). Destructive |

### [Software-Updates](Software-Updates)

Managed software updates.

| File | What it does |
|---|---|
| [`Cancel_DDM_Software_Update_Commands.sh`](Software-Updates/Cancel_DDM_Software_Update_Commands.sh) | Cancel pending DDM software update plans |
| [`View_All_OS_Update_Info.sh`](Software-Updates/View_All_OS_Update_Info.sh) | Show managed software update status for all computers |
| [`View_Specific_OS_Update_Info.sh`](Software-Updates/View_Specific_OS_Update_Info.sh) | Show managed software update status for one computer |
<!-- CONTENTS:END -->

## License

[MIT](LICENSE). Provided as-is, without warranty. These are personal scripts, not official Jamf products.
