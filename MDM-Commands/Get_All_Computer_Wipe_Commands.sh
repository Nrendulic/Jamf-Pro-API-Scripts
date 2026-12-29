#!/usr/bin/env bash
# Set these:
jamfUrl="https://yourInstance.jamfcloud.com"
apiUser="yourApiUser"
apiPassword="yourApiPassword"

# Requires: curl, xmllint (libxml2)

# Fetch all computer commands (XML)
xmlData="$(curl -sS -f -u "$apiUser:$apiPassword" -H "Accept: application/xml" \
  "${jamfUrl%/}/JSSResource/computercommands")" || {
  echo "API request failed." >&2
  exit 1
}

# Grab <id> for commands named EraseDevice / ERASE_DEVICE / "Erase Device"
matched="$(printf '%s' "$xmlData" \
  | xmllint --xpath '//computer_command[command="EraseDevice" or command="ERASE_DEVICE" or command="Erase Device"]/computers/computer/id' - 2>/dev/null || echo "")"

# If nothing matched, exit quietly
[ -z "$matched" ] && exit 0

# Print one Computer ID per line, de-duped
printf '%s\n' "$matched" \
  | sed -E 's#</id><id>#\n#g; s#</?id>##g' \
  | sed '/^$/d' \
  | sort -u
