#!/bin/zsh --no-rcs

####################################################################################################
#
# Configure Rapid7 Agent
#
####################################################################################################
#
# Description
#
#   Finds the latest version folder in the Insight Agent components directory and runs
#   configure_agent.sh with the token from Jamf Parameter 4 and the attributes from Jamf
#   Parameter 5
#
####################################################################################################
#
# HISTORY
#
#   Version 1.0.0, 12.17.2026, Mike Fredette (@beatlemike)
#
####################################################################################################

####################################################################################################
#
# Global Variables
#
####################################################################################################

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Jamf Parameters
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

agent_token="$4"         # Rapid7 Agent Token
attribute_param="$5"     # Comma separated Rapid7 attributes (eg: Faculty, Labs)

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# User Info
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Get the logged in user
logged_in_user=$(/usr/bin/stat -f%Su /dev/console)
# Get the user home folder location
user_home=$(/usr/bin/dscl . -read "/Users/$logged_in_user" NFSHomeDirectory | /usr/bin/awk '{print $2}')

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Rapid7 Paths
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Rapid7 component directory
component_dir="/opt/rapid7/ir_agent/components/insight_agent"

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Logging
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

log_dir="$user_home/Library/Logs/ORG"
log_name="Configure Rapid7 Agent $(/bin/date "+%Y-%m-%d %H.%M.%S").log"
logfile="$log_dir/$log_name"

####################################################################################################
#
# Functions
#
####################################################################################################

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Logging & Exit
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Logs a timestamped message to terminal
logMe() {
	local msg="$1"
	local notimestamp="$2"

	if [[ -z "$msg" || -n "$notimestamp" ]]; then
		echo "$msg"
		[[ -n "$logfile" ]] && echo "$msg" >> "$logfile"
		return
	fi

	local ts
	ts=$(date "+%b %e %T")

	echo "$ts $msg"
	[[ -n "$logfile" ]] && echo "$ts $msg" >> "$logfile"
}

# Logs the closing banner and exits with the given code
exitScript() {
	local version_text=""
	[[ -n "$latest_dir" ]] && version_text=" ${latest_dir:t}"

	logMe ""
	logMe "================================================================" "banner"
	if [[ "$1" -eq 0 ]]; then
		logMe " ✅ Configure Rapid7 Agent${version_text} Complete" "banner"
	else
		logMe " ❌ Configure Rapid7 Agent${version_text} Failed ($1)" "banner"
	fi
	logMe "================================================================" "banner"

	exit "$1"
}

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Rapid7
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Returns the highest version-numbered folder inside the component directory
getLatestVersionDir() {
	local version_dirs=( $component_dir/[0-9]*(/NnOn) )
	echo "${version_dirs[1]}"
}

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Attributes
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Trims spaces, removes apostrophes and swaps any other character Rapid7 doesn't allow
cleanAttribute() {
	local value
	value=$(echo "$1" | /usr/bin/sed 's/^ *//; s/ *$//')
	value=${value//\'/}
	value=${value//[^A-Za-z0-9_-]/_}
	echo "$value"
}

####################################################################################################
#
# Do The Thing
#
####################################################################################################

/bin/mkdir -p "$log_dir"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Begin Log
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "================================================================" "banner"
logMe " Configure Rapid7 Agent" "banner"
logMe "================================================================" "banner"
logMe ""

# Preflight - Do we have a token and did Rapid7 install?
logMe "Token:"
if [[ -z "$agent_token" ]]; then
	logMe "  ❌ No token in Parameter 4, exiting"
	exitScript 1
fi
logMe "  ✅ $agent_token"

logMe "Agent Directory:"
logMe "$component_dir"
if [[ ! -d "$component_dir" ]]; then
	logMe "  ❌ Not found, exiting"
	exitScript 1
fi
logMe "  ✅ Found"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Find Latest Version
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Find Latest Version" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

# Get lastest version from the directory name
latest_dir=$(getLatestVersionDir)

if [[ -z "$latest_dir" ]]; then
	logMe "❌ No installed versions found, exiting"
	exitScript 1
fi
logMe "✅ Latest version found: ${latest_dir:t}"

# Get configuration script
configure_script="$latest_dir/configure_agent.sh"

if [[ ! -x "$configure_script" ]]; then
	logMe "❌ Configuration script not executable, exiting"
	exitScript 1
fi
logMe "✅ Found configuration script"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Get Attributes
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Get Attributes" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

# Clean up each attribute from Parameter 5, skipping any blanks
logMe "Attributes:"
if [[ -z "$attribute_param" ]]; then
	logMe "  ⚠️ No attributes in Parameter 5, configuring without them"
else
	attribute_list=()
	for attribute in ${(s:,:)attribute_param}; do
		attribute=$(cleanAttribute "$attribute")
		[[ -z "$attribute" ]] && continue
		attribute_list+=("$attribute")
		logMe "  ✅ $attribute"
	done

	# Join the list into one comma separated string
	attribute_string=${(j:, :)attribute_list}
fi
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Configure Agent
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Configure Agent" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

# Build the configuration script arguments, adding attributes if we have them
configure_args=(--token="$agent_token" -v --start)
[[ -n "$attribute_string" ]] && configure_args+=(--attributes="$attribute_string")

# Run the configuration script with arguments
configure_output=$("$configure_script" "${configure_args[@]}" 2>&1)
configure_result=$?

# Log only the Rapid7 status lines that start with [
while IFS= read -r line; do
	[[ "$line" == \[* ]] && logMe "  $line"
done <<< "$configure_output"
logMe ""

# Verify the configuration script ran successfully
if [[ $configure_result -ne 0 ]]; then
	logMe "❌ Agent not configured"
	exitScript $configure_result
fi
logMe "✅ Agent configured and started"

####################################################################################################
#
# Exit
#
####################################################################################################

exitScript 0