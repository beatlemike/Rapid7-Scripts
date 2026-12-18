#!/bin/zsh --no-rcs

####################################################################################################
#
# Uninstall Rapid7 Agent
#
####################################################################################################
#
# Description
#
#   Finds the latest version folder in the Insight Agent components directory and runs
#   uninstall.sh to remove the Rapid7 Insight Agent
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
# User Info
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Get the logged in user
logged_in_user=$(/usr/bin/stat -f%Su /dev/console)
# Get the user home folder location
user_home=$(/usr/bin/dscl . -read "/Users/$logged_in_user" NFSHomeDirectory | /usr/bin/awk '{print $2}')

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Rapid7 Paths
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Rapid7 install directory
rapid7_dir="/opt/rapid7"
# Rapid7 component directory
component_dir="/opt/rapid7/ir_agent/components/insight_agent"

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Logging
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

log_dir="$user_home/Library/Logs/ORG"
log_name="Uninstall Rapid7 Agent $(/bin/date "+%Y-%m-%d %H.%M.%S").log"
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
		logMe " ✅ Uninstall Rapid7 Agent${version_text} Complete" "banner"
	else
		logMe " ❌ Uninstall Rapid7 Agent${version_text} Failed ($1)" "banner"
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
logMe " Uninstall Rapid7 Agent" "banner"
logMe "================================================================" "banner"
logMe ""

# Preflight - Is Rapid7 installed?
logMe "Agent Directory:"
logMe "$component_dir"
if [[ ! -d "$component_dir" ]]; then
	logMe "  ✅ Not installed, nothing to do"
	exitScript 0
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

# Get latest version from the directory name
latest_dir=$(getLatestVersionDir)

if [[ -z "$latest_dir" ]]; then
	logMe "❌ No installed versions found, exiting"
	exitScript 1
fi
logMe "✅ Latest version found: ${latest_dir:t}"

# Get uninstall script
uninstall_script="$latest_dir/uninstall.sh"

if [[ ! -x "$uninstall_script" ]]; then
	logMe "❌ Uninstall script not executable, exiting"
	exitScript 1
fi
logMe "✅ Found uninstall script"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Uninstall Agent
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Uninstall Agent" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

# Run the uninstall script without prompting
uninstall_output=$("$uninstall_script" -f 2>&1)
uninstall_result=$?

# Log the uninstall output, skipping blank lines
while IFS= read -r line; do
	[[ -n "$line" ]] && logMe "  $line"
done <<< "$uninstall_output"
logMe ""

# Verify the uninstall script ran successfully
if [[ $uninstall_result -ne 0 ]]; then
	logMe "❌ Uninstall script exited with code $uninstall_result"
	exitScript $uninstall_result
fi

# Verify the agent files are gone
if [[ -d "$rapid7_dir" ]]; then
	logMe "❌ $rapid7_dir still exists"
	exitScript 1
fi
logMe "✅ Agent uninstalled"

####################################################################################################
#
# Exit
#
####################################################################################################

exitScript 0