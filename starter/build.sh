#!/bin/bash
# <======================================>

#   ██████╗ ██╗   ██╗██╗██╗     ██████╗
#   ██╔══██╗██║   ██║██║██║     ██╔══██╗
#   ██████╔╝██║   ██║██║██║     ██║  ██║
#   ██╔══██╗██║   ██║██║██║     ██║  ██║
#   ██████╔╝╚██████╔╝██║███████╗██████╔╝
#   ╚═════╝  ╚═════╝ ╚═╝╚══════╝╚═════╝

# <======================================>
#            @Author: TheWisker
# <======================================>
#  [Variables] Config:
# <======================================>
HERE="$(realpath "$(dirname "${BASH_SOURCE[0]}")")"
# <======================================>
#  List of AUR packages to build
# <======================================>
AUR_PKGS=("paru")
# <======================================>
#  Path to folder with local packages to build
# <======================================>
LOCAL_PKGS="${HERE}/local"
# <======================================>
#  Directory for buildt packages
# <======================================>
PKGS_DIR="${HERE}"
# <======================================>
#  Directory for building packages
# <======================================>
BUILD_DIR="${HERE}/.out"
# <======================================>
#  Status counters
# <======================================>
TOTAL=0 BUILT=0
# <======================================>
#  [Functional] Build:
# <======================================>
#  Function to build a package
# <======================================>
build_pkg() {
    local path="$1"
    # Increase total counter
    ((++TOTAL))
    echo "--> Building: '$(basename "$path")' <--"
    # Enter the build directory
    pushd "$path" || return
    # Build the package
    makepkg -sfrC --noconfirm --config "${HERE}/makepkg.conf" || { popd; return 1; }
    # Move the resulting binaries (*.pkg.tar.*) to the destination
    find . -name "*.pkg.tar.*" -type f -exec mv {} "${PKGS_DIR}/" \; || { popd; return 1; }
    # Increase built counter
    ((++BUILT))
    # Return to the script root
    popd || exit
}
# <======================================>
#  [Sequential] Build:
# <======================================>
#  Remove previously built packages
# <======================================>
rm -f "${PKGS_DIR}/"*.pkg.tar.* &>/dev/null
# <======================================>
#  Create needed directories if they don't exist
# <======================================>
mkdir -p "$PKGS_DIR" "$BUILD_DIR"
# <======================================>
#  Process AUR packages
# <======================================>
for pkg in "${AUR_PKGS[@]}"; do
    echo "Cloning AUR package: ${pkg}"
    if [ -d "${BUILD_DIR}/${pkg}/.git" ]; then
        pushd "${BUILD_DIR}/${pkg}" && { git pull; popd; }
    else
        rm -fr "${BUILD_DIR}/${pkg}" &>/dev/null
        git clone "https://aur.archlinux.org/${pkg}.git" "${BUILD_DIR}/${pkg}"
    fi
    build_pkg "${BUILD_DIR}/${pkg}"
done
# <======================================>
#  Process local packages
# <======================================>
if [ -d "$LOCAL_PKGS" ]; then
    for dir in "$LOCAL_PKGS"/*/; do
        pkg="$(basename "$dir")"
        echo "Copying local package: ${pkg}"
        cp -r "$dir" "${BUILD_DIR}/${pkg}"
        build_pkg "${BUILD_DIR}/${pkg}"
    done
else
    echo "Local directory '${LOCAL_PKGS}' not found. Skipping..."
fi
# <======================================>
#  Print ending message
# <======================================>
echo "--> Managed to build ${BUILT}/${TOTAL} packages. Binaries are in '${PKGS_DIR}' <--"
# <======================================>
