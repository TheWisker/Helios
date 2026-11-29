#!/bin/bash
# <==========================================>

#   ██╗███╗   ██╗ ██████╗ ██╗   ██╗████████╗
#   ██║████╗  ██║██╔═══██╗██║   ██║╚══██╔══╝
#   ██║██╔██╗ ██║██║   ██║██║   ██║   ██║
#   ██║██║╚██╗██║██║   ██║██║   ██║   ██║
#   ██║██║ ╚████║╚██████╔╝╚██████╔╝   ██║
#   ╚═╝╚═╝  ╚═══╝ ╚═════╝  ╚═════╝    ╚═╝

# <==========================================>
#              @Author: TheWisker
# <==========================================>
#            Input/Output Utilities
# <==========================================>
#  [Variables] Separator & Colors
# <==========================================>
SEPBAR="<================================================>"
# <==========================================>
declare -A COLORS
# <==========================================>
COLORS[OFF]='\033[0m'
COLORS[BLACK]='\033[1;30m'
COLORS[RED]='\033[1;31m'
COLORS[GREEN]='\033[1;32m'
COLORS[YELLOW]='\033[1;33m'
COLORS[BLUE]='\033[1;34m'
COLORS[PURPLE]='\033[1;35m'
COLORS[CYAN]='\033[1;36m'
COLORS[WHITE]='\033[1;37m'
# <==========================================>
#  [Functional] Inout:
# <==========================================>
#  Enable log
# <==========================================>
log () {
	# Redirect /dev/fd/3 to the console and stdout and stderr in append mode to the log file
	exec 3>&1 1>>"$1" 2>&1
}
# <==========================================>
#  Disable log
# <==========================================>
unlog () {
	# Redirect stdout and stderr to the console and /dev/fd/3 in append mode the log file
	exec 4>&1 1>&3 3>&4 4>&- 2>&1
}
# <==========================================>
#  Gets some input in a formatted way
# <==========================================>
input () {
	local var="$1" prompt="$2" color="$3" sep="$4"
	echo -ne "${COLORS[$color]}${prompt}${COLORS[OFF]}" | tee /dev/fd/3
	read -r "$var"
	[[ "$sep" != "!" ]] && output "$SEPBAR" CYAN !
	return 0
}
# <==========================================>
#  Displays some formatted output
# <==========================================>
output () {
    local prompt="$1" color="$2" sep="$3" clean="$4"
	if [[ "$clean" != "!" ]]; then
		echo -e "${COLORS[$color]}${prompt}${COLORS[OFF]}" | tee /dev/fd/3
	else
		echo -ne "${COLORS[$color]}${prompt}${COLORS[OFF]}" | tee /dev/fd/3
	fi
	[[ "$sep" != "!" ]] && output "$SEPBAR" CYAN !
	return 0
}
# <==========================================>
#  Start the animated spinner
# <==========================================>
start_spinner() {
    local op="$1"
    # Stop it if already running
    stop_spinner || return 1
    # Start spinner
    (
        while true; do
            for sp in / - \\ \|; do
                output "\r${op}... ${sp} " BLUE ! !
                sleep 0.1
            done
        done
    ) &
    # Store its PID
    SPINNER_PID=$!
    # Mark it as active
    SPINNER_RUNNING=1
    # Setup cleanup trap
    trap 'stop_spinner' EXIT INT TERM
    # On success
    return 0
}
# <==========================================>
#  Stop the animated spinner
# <==========================================>
stop_spinner() {
    # Check if running
    [[ $SPINNER_RUNNING -eq 1 ]] || return 0
    # Stop spinner
    kill "$SPINNER_PID" &>/dev/null || return 1
    # Wait for it to finish
    wait "$SPINNER_PID" &>/dev/null
    # Clean spinner line
    output "\r                                                \r" OFF ! !
    # Remove cleanup trap
    trap - EXIT INT TERM
    # Mark it as inactive
    SPINNER_RUNNING=0
    # On success
    return 0
}
# <==========================================>