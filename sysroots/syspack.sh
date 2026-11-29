#!/bin/bash
# <===========================================================>

#   ███████╗██╗   ██╗███████╗██████╗  █████╗  ██████╗██╗  ██╗
#   ██╔════╝╚██╗ ██╔╝██╔════╝██╔══██╗██╔══██╗██╔════╝██║ ██╔╝
#   ███████╗ ╚████╔╝ ███████╗██████╔╝███████║██║     █████╔╝
#   ╚════██║  ╚██╔╝  ╚════██║██╔═══╝ ██╔══██║██║     ██╔═██╗
#   ███████║   ██║   ███████║██║     ██║  ██║╚██████╗██║  ██╗
#   ╚══════╝   ╚═╝   ╚══════╝╚═╝     ╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝

# <===========================================================>
#                      @Author: TheWisker
# <===========================================================>
#      Manages the packaging and unpackaging of sysroots
# <===========================================================>
#  [Shellopts] Syspack:
# <===========================================================>
set -o pipefail
# <===========================================================>
#  [Variables] Syspack:
# <===========================================================>
#  Working directory
# <===========================================================>
WKDIR="$(dirname "${BASH_SOURCE[0]}")"
# <===========================================================>
#  [Functional] Syspack:
# <===========================================================>
#  Packs a unpacked sysroot
# <===========================================================>
pack() {
    local sysroot="$1"
    # Get sysroot name
    [[ -n "$sysroot" ]] || ([[ -f "${WKDIR}/.sysroot" ]] && sysroot=$(cat "${WKDIR}/.sysroot")) || return 1
    # Check destination archive doesnt exist
    [[ -f "${WKDIR}/${sysroot}.tar.xz" ]] && return 1
    # Pack sysroot to archive
    tar -C "${WKDIR}/sysroot" -cf - . | xz -9e -T0 > "${WKDIR}/${sysroot}.tar.xz" || return 1
    # Show a message to notify user
    echo "Packed '${sysroot}' to ./sysroots/${sysroot}.tar.xz"
    # Add git commit with change
    git add "${WKDIR}/${sysroot}.tar.xz" && git commit -m "[Syspack] Packed '${sysroot}'"
    # Delete remnants
    rm -fr "${WKDIR}/sysroot" "${WKDIR}/.sysroot"
}
# <===========================================================>
#  Unpacks a packed sysroot
# <===========================================================>
unpack() {
    local sysroot="$1"
    # Check destination sysroot doesnt exist
    [[ -d "${WKDIR}/sysroot" ]] && return 1
    # Create related folder and file
    mkdir "${WKDIR}/sysroot"
    echo "$sysroot" > "${WKDIR}/.sysroot"
    # Unpack archive to sysroot
    tar -xJf "${WKDIR}/${sysroot}.tar.xz" -C "${WKDIR}/sysroot/"
    # Show a message to notify user
    echo "Unpacked '${sysroot}' to ./sysroots/sysroot"
}
# <===========================================================>
#  [Sequential] Syspack:
# <===========================================================>
#  Main switch
# <===========================================================>
case "$1" in
    pack) pack "$2";;
    unpack) unpack "$2";;
esac
# <===========================================================>