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
export SEPBAR="<================================================>"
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
#  Resolve ANSI color code (works across chroot/subshells where assoc arrays don't export)
# <==========================================>
_color () {
	case "$1" in
		OFF)    printf '\033[0m';;
		BLACK)  printf '\033[1;30m';;
		RED)    printf '\033[1;31m';;
		GREEN)  printf '\033[1;32m';;
		YELLOW) printf '\033[1;33m';;
		BLUE)   printf '\033[1;34m';;
		PURPLE) printf '\033[1;35m';;
		CYAN)   printf '\033[1;36m';;
		WHITE)  printf '\033[1;37m';;
	esac
}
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
	echo -ne "$(_color "$color")${prompt}$(_color OFF)" | tee -a /dev/fd/3
	[[ "${INPUT_BEEP:-0}" -eq 1 ]] && start_beep
	read -r "$var"
	[[ "${INPUT_BEEP:-0}" -eq 1 ]] && stop_beep
	[[ "$sep" != "!" ]] && output "$SEPBAR" CYAN !
	return 0
}
# <==========================================>
#  Displays some formatted output
# <==========================================>
output () {
    local prompt="$1" color="$2" sep="$3" clean="$4"
	if [[ "$clean" != "!" ]]; then
		echo -e "$(_color "$color")${prompt}$(_color OFF)" | tee -a /dev/fd/3
	else
		echo -ne "$(_color "$color")${prompt}$(_color OFF)" | tee -a /dev/fd/3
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
    # Save caller traps so spinner cleanup restores instead of wiping them
    _SPINNER_PREV_TRAPS="$(trap -p EXIT INT TERM)"
    # Start spinner directly to /dev/tty so animation frames don't pollute log files
    (
        while true; do
            for sp in / - \\ \|; do
                if [[ -w /dev/tty ]]; then
                    printf '%b\r%s... %s %b' "$(_color BLUE)" "$op" "$sp" "$(_color OFF)" > /dev/tty 2>/dev/null || true
                fi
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
    # Stop spinner (ignore already-exited PID so state always resets)
    kill "$SPINNER_PID" &>/dev/null || true
    wait "$SPINNER_PID" &>/dev/null || true
    # Clean spinner line on console
    if [[ -w /dev/tty ]]; then
        printf '\r                                                \r' > /dev/tty 2>/dev/null || true
    fi
    # Mark it as inactive before restoring traps
    SPINNER_RUNNING=0
    # Restore previous traps
    trap - EXIT INT TERM
    [[ -n "$_SPINNER_PREV_TRAPS" ]] && eval "$_SPINNER_PREV_TRAPS"
    _SPINNER_PREV_TRAPS=""
    # On success
    return 0
}
# <==========================================>
#  Start periodic motherboard speaker beep
# <==========================================>
start_beep() {
    local interval="${1:-2.5}" target="/dev/tty0"
    stop_beep || return 1
    if [[ "${_PCSPKR_PROBED:-0}" -eq 0 ]]; then
        modprobe pcspkr 2>/dev/null || true
        _PCSPKR_PROBED=1
    fi
    [[ -w "$target" ]] || target="/dev/tty"
    _BEEP_PREV_TRAPS="$(trap -p EXIT INT TERM)"
    (
        while true; do
            [[ -w "$target" ]] && printf '\a' > "$target" 2>/dev/null || true
            sleep "$interval"
        done
    ) &
    BEEP_PID=$!
    BEEP_RUNNING=1
    trap 'stop_beep' EXIT INT TERM
    return 0
}
# <==========================================>
#  Stop periodic motherboard speaker beep
# <==========================================>
stop_beep() {
    [[ ${BEEP_RUNNING:-0} -eq 1 ]] || return 0
    kill "$BEEP_PID" &>/dev/null || true
    wait "$BEEP_PID" &>/dev/null || true
    BEEP_RUNNING=0
    trap - EXIT INT TERM
    [[ -n "$_BEEP_PREV_TRAPS" ]] && eval "$_BEEP_PREV_TRAPS"
    _BEEP_PREV_TRAPS=""
    return 0
}
# <==========================================>
#  Play a finite motherboard speaker beep pattern
# <==========================================>
beep_pattern() {
    local count="$1" gap="$2" target="/dev/tty0" i
    if [[ "${_PCSPKR_PROBED:-0}" -eq 0 ]]; then
        modprobe pcspkr 2>/dev/null || true
        _PCSPKR_PROBED=1
    fi
    [[ -w "$target" ]] || target="/dev/tty"
    [[ -w "$target" ]] || return 0
    for (( i = 0; i < count; i++ )); do
        printf '\a' > "$target" 2>/dev/null || true
        (( i + 1 < count )) && sleep "$gap"
    done
    return 0
}
# <==========================================>
#  Distinct beep patterns for install status
# <==========================================>
beep_success() { beep_pattern 2 0.2; }
beep_fail()    { beep_pattern 4 0.4; }
# <==========================================>