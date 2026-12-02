#!/bin/bash
# <==========================================================>

#   ███████╗██████╗  █████╗ ██████╗ ██╗  ██╗███████╗██████╗
#   ██╔════╝██╔══██╗██╔══██╗██╔══██╗██║ ██╔╝██╔════╝██╔══██╗
#   ███████╗██████╔╝███████║██████╔╝█████╔╝ █████╗  ██████╔╝
#   ╚════██║██╔═══╝ ██╔══██║██╔══██╗██╔═██╗ ██╔══╝  ██╔══██╗
#   ███████║██║     ██║  ██║██║  ██║██║  ██╗███████╗██║  ██║
#   ╚══════╝╚═╝     ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝

# <==========================================================>
#                     @Author: TheWisker
# <==========================================================>
#                Helios Installation Procedure
# <==========================================================>
#  [Variables] Title, Caches & Constants
# <==========================================================>
TITLE="
   ███████╗██████╗  █████╗ ██████╗ ██╗  ██╗███████╗██████╗
   ██╔════╝██╔══██╗██╔══██╗██╔══██╗██║ ██╔╝██╔════╝██╔══██╗
   ███████╗██████╔╝███████║██████╔╝█████╔╝ █████╗  ██████╔╝
   ╚════██║██╔═══╝ ██╔══██║██╔══██╗██╔═██╗ ██╔══╝  ██╔══██╗
   ███████║██║     ██║  ██║██║  ██║██║  ██╗███████╗██║  ██║
   ╚══════╝╚═╝     ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝
"
# <==========================================================>
#  Currently selected flavor
# <==========================================================>
FLAVOR=""
# <==========================================================>
#  Specify name of the log files
# <==========================================================>
logfile_in="./helios.in.log"
logfile_out="./helios.out.log"
# <==========================================================>
#  [Functional] Sparker:
# <==========================================================>
#  Decorate a function to check for flavor hooks
# <==========================================================>
hooker() {
	local func="$1" body
    # Copy the original function body under _${func} to avoid recursive lookup
    body="$(declare -f "$func" | tail -n +2)"
    eval "_${func}() ${body}"
    # Wrap the original function with its same name
    eval "${func}() {
		local rc=0
		# Defer to flavor definition
		if has_entry \"\$FLAVOR\" \"PreHook ${func}\"; then
			output \"Executing ${func} PreHook...\" YELLOW
			eval \"\$(get_lines \"\$FLAVOR\" \"PreHook ${func}\")\"
			output \"${func} PreHook executed successfully...\" GREEN
		fi
		# Execute original function and abort before PostHook on failure
		_${func} \"\$@\"
		rc=\$?
		(( rc != 0 )) && return \$rc
		# Defer to flavor definition
		if has_entry \"\$FLAVOR\" \"PostHook ${func}\"; then
			output \"Executing ${func} PostHook...\" YELLOW
			eval \"\$(get_lines \"\$FLAVOR\" \"PostHook ${func}\")\"
			output \"${func} PostHook executed successfully...\" GREEN
		fi
		return \$rc
    }"
}
# <==========================================================>
#  Check EFI capabilities and current mode
# <==========================================================>
#  Uses flavor extracts:
# <==========================================================>
#  -> UEFI
# <==========================================================>
check_efi() {
	output "[Unified Extensible Firmware Interface]" PURPLE

	# <==========================================================>
	#  Skip if not required:
	# <==========================================================>
	if [[ "$(get_line "$FLAVOR" 'UEFI')" != 'True' ]]; then
		output "Skipping check as its not required by flavor!" GREEN
		return 0
	fi

	# <==========================================================>
	#  Check if we booted in UEFI mode:
	# <==========================================================>
	output "~ Checking if the host is booted in UEFI mode..." YELLOW
    if [ ! -e /sys/firmware/efi/fw_platform_size ]; then
		output "\n> Host has not booted in UEFI mode, thus, it is assumed to not be UEFI capable!" RED !
		return 1
	fi
	output "# Booted in UEFI x$(cat /sys/firmware/efi/fw_platform_size) mode!" GREEN

	return 0
}
# <==========================================================>
#  Check network capabilities and current time status
# <==========================================================>
check_net() {
	output "[Network & Time]" PURPLE

	# <==========================================================>
	#  Ping to check network and dns availability:
	# <==========================================================>
    output "~ Checking if host archlinux.org is reachable\n~ As to assert network connectivity..." YELLOW
	if ! ping archlinux.org -c 2 -q -W 4; then
		output "\n> Host archlinux.org is not reachable, thus, host may not have a proper network connection!" RED !
		return 2
	fi
	output "# Network is proper!" GREEN
	# <==========================================================>
	#  Check if time is synchronized with NTP server:
	# <==========================================================>
	output "~ Checking if host is synchronized with an NTP server\n~ As to assert time accuracy..." YELLOW
    if [[ "$(timedatectl show --property=NTPSynchronized | grep -c 'yes')" != "1" ]]; then
		output "\n> Host is not synchronized with an NTP server, thus, the system time ($(date)) may not be accurate!" RED !
		return 2
	fi
	output "# Time is proper!" GREEN

	return 0
}
# <==========================================================>
#  Sets devices, partitions, filesystems & else
# <==========================================================>
#  Uses flavor extracts:
# <==========================================================>
#  > Device Prompts
#  > Device Format
#  > Device Partition
#  > Partitions Filesystems
#  *> Filesystems Extras
#  > Mount Options
#  > Mount Partitions
#  *> Swapspace
#  > Generate Fstab
# <==========================================================>
device_fs() {
	output "[Partitions & Filesystems]" PURPLE

	# Print current devices table
	output "$(lsblk -o NAME,PARTLABEL,LABEL,FSTYPE,SIZE)" BLUE

    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Device Prompts')"
    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Device Format')"
    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Device Partition')"
    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Partitions Filesystems')"
    # Defer to flavor definition
    if has_entry "$FLAVOR" 'Filesystems Extras'; then
        eval "$(get_lines "$FLAVOR" 'Filesystems Extras')"
    fi

	# Print new devices table
	output "$(lsblk -o NAME,PARTLABEL,LABEL,FSTYPE,SIZE)" BLUE
	# Pause until key is pressed
	input pause ">> Press *Enter* to continue..." CYAN

    output "[Mounts & Swapfile]" PURPLE

    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Mount Options')"
    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Mount Partitions')"
    # Defer to flavor definition
	if has_entry "$FLAVOR" 'Swapspace'; then
    	eval "$(get_lines "$FLAVOR" 'Swapspace')"
	fi
    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Generate Fstab')"

    return 0
}
# <==========================================================>
#  Sets system and software
# <==========================================================>
#  Uses flavor extracts:
# <==========================================================>
#  > Arch Packages
#  *> Starter Packages
#  *> Local Packages
#  *>-> Nebula Directory
# <==========================================================>
software() {
    output "[Software Packages]" PURPLE

    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Arch Packages')"

    # <==========================================================>
	#  Update mirrorlist:
	# <==========================================================>
	output "~ Starting mirrorlist reflector update..." YELLOW
	{
		start_spinner "Updating mirrorlist with reflector";
		reflector --connection-timeout 10 --download-timeout 30 \
		--cache-timeout 300 --url https://archlinux.org/mirrors/status/json/ \
		--save /etc/pacman.d/mirrorlist --sort rate --threads "$(nproc)" --age 24 \
		--delay 2 --country Spain,Portugal,France, --latest 8 --protocol https || { stop_spinner; return 2; };
		stop_spinner;
	}
    output "# Mirrorlist reflector update completed successfully!" GREEN
	# <==========================================================>
	#  Install packages to new root:
	# <==========================================================>
	# Ensure [multilib] is enabled on host for lib32/multilib packages
	if grep -q '^#\[multilib\]' /etc/pacman.conf; then
		sed -i '/^#\[multilib\]/,+1 s/^#//' /etc/pacman.conf || return 2
	fi
	# Update host keyring before pacstrap -K initializes target keyring from it
	{ start_spinner "Updating host archlinux-keyring"; pacman -Sy --noconfirm archlinux-keyring || { stop_spinner; return 2; }; stop_spinner; }
	# Initialize (-K) an empty pacman keyring and copy host's reflector mirrorlist
	# <==========================================================>
    output "~ Starting packages installation to new root..." YELLOW
	{ start_spinner "Installing packages using pacstrap"; pacstrap -K /mnt $pkgs || { stop_spinner; return 2; }; stop_spinner; }
    output "# Packages installed successfully!" GREEN

	# Check for flavor entry
	if has_entry "$FLAVOR" 'Starter Packages'; then
		# Defer to flavor definition
   		eval "$(get_lines "$FLAVOR" 'Starter Packages')"
	fi

	# Check for flavor entry
	if has_entry "$FLAVOR" 'Local Packages'; then
		# Defer to flavor definition
   		eval "$(get_lines "$FLAVOR" 'Local Packages')"

		# <==============================================>
		#  Copy packages for building in archroot:
		# <==============================================>
		# Copy recursively (-r) all files and directories
		# <==============================================>
		output "~ Copying local packages to new root..." YELLOW
		# Get nebula directory
		local nebula_dir="/mnt$(get_line "$FLAVOR" 'Nebula Directory')"
		# Make target directory
		mkdir -p "$nebula_dir"
		# Copy nebula repo to target directory
		cp -r './packages/'* "$nebula_dir" || return 2
		chmod -R a+rX "$nebula_dir" || return 2
		# Loop through PKGBUILD packages
		for pkg in $pkgbuild_pkgs; do
			# Check if not locally defined
			if ! [[ -f "${nebula_dir}/${pkg}/PKGBUILD" ]]; then
				# Warn about missing
				output "Couldn't find local definition of '${pkg}' package!" YELLOW
				return 2
			fi
		done
		output "# Local packages copied successfully!" GREEN
	fi

    return 0
}
# <==========================================================>
#  Sets sysroot configuration and permissions
# <==========================================================>
#  Uses flavor extracts:
# <==========================================================>
#  > Sysroot Permissions
#  -> Temp Directory
# <==========================================================>
#  Uses sysroot: ./sysroots/${FLAVOR}.tar.xz
# <==========================================================>
sysroot() {
    output "[Sysroot Configuration]" PURPLE

	# <==============================================>
	#  Create a clean sysroot folder
	# <==============================================>
	[[ -d ./sysroot/ ]] && rm -fr ./sysroot/
	mkdir ./sysroot/

	# <==============================================>
	#  Uncompresses the flavor's sysroot
	# <==============================================>
	#  Extract from an archive (-x)
	#  Use XZ compression (-J)
	#  Select the archive to operate on (-f)
	#  Work on the specified directory (-C)
	# <==============================================>
	tar -xJf "./sysroots/${FLAVOR}.tar.xz" -C ./sysroot/ || return 2

	# <==============================================>
	#  Merges preconfigured files to the new system:
	# <==============================================>
	# Archive (-a) is equal to (-rlptgoD)
	# <==============================================>
	# Copy recursively (-r), copy symbolic links (-l),
	# copy permissions (-p), copy times (-t),
	# copy owner and group ownership (-og),
	# copy devices and special files (-D)
	# <==============================================>
	# Preserve ACLs (-A)
	# <==============================================>
	# Change ownership and group (--chown) to root:root
	# <==============================================>
	# Change directory and file permissions (--chmod)
	# <==============================================>
	rsync -aA --chown=root:root --chmod=D755,F644 ./sysroot/ /mnt || return 2

	# <==============================================>
	#  Delete the sysroot folder
	# <==============================================>
	rm -fr ./sysroot/

	# <==============================================>
	#  Copy keys to new root if any key is found
	# <==============================================>
	# Check if the keys directory exists
	if [[ -d './keys/' ]]; then
		# Enable nullglob so unmatched globs return empty
        shopt -s nullglob
		# Get public keys to trust
        local pub_keys=(./keys/*.pub.asc)
		# Get private keys to import
        local priv_keys=(./keys/priv/*.sec.asc)
		# Revert nullglob to default behavior
        shopt -u nullglob
		# Proceed if at least one public OR private key exists
        if [[ ${#pub_keys[@]} -gt 0 || ${#priv_keys[@]} -gt 0 ]]; then
			# <==============================================>
			#  Copy keys to new system
			# <==============================================>
			output "~ Copying keys to new root..." YELLOW
			# Get keys directory
			local keys_dir="/mnt$(get_line "$FLAVOR" 'Temp Directory')/keys"
			# Make target directory
			mkdir -p "$keys_dir"
			# Copy keys to target directory
			cp -r './keys/.' "$keys_dir" || return 2
			# Enforce strict root ownership and lock down permissions in the chroot
            chown -R root:root "$keys_dir"
            chmod -R u=rwX,go= "$keys_dir"
			output "# Keys copied successfully!" GREEN
		fi
	fi

    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Sysroot Permissions')"

	return 0
}
# <==========================================================>
#  Sets the time and locales inside the chroot
# <==========================================================>
#  Uses flavor extracts:
# <==========================================================>
#  -> Timezone
# <==========================================================>
chroot_locales() {
	output "[Time & Locales]" PURPLE

	# <==============================================>
	#  Set the timezone to use in localtime:
	# <==============================================>
	# If Windows Dualboot:
	#  - Make windows use UTC instead of localtime
	#  - Make windows disable ntp (time sync) client
	# <==============================================>
	output "~ Configuring timezone for new system..." YELLOW
	ln -sf "/usr/share/zoneinfo/$(get_line "$FLAVOR" "Timezone")" /etc/localtime || return 2
	output "# Timezone configured successfully!" GREEN
	# <==============================================>
	#  Sync hardware clock with system clock:
	# <==============================================>
	output "~ Syncing hardware clock with system clock..." YELLOW
	hwclock --systohc || return 2
	output "# Clocks synced successfully!" GREEN
	# <==============================================>
	#  Generate locales according to /etc/locale.gen:
	# <==============================================>
	output "~ Generating locales for new system..." YELLOW
	locale-gen || return 2
	output "# Locales generated successfully!" GREEN

	return 0
}
# <==========================================================>
#  Sets up groups and users
# <==========================================================>
#  Uses flavor extracts:
# <==========================================================>
#  *> Groups
#  *> Users
# <==========================================================>
chroot_users() {
	output "[Groups & Users]" PURPLE

	# Defer to flavor definition
    if has_entry "$FLAVOR" 'Groups'; then
        eval "$(get_lines "$FLAVOR" 'Groups')"
    fi

	# Defer to flavor definition
    if has_entry "$FLAVOR" 'Users'; then
        eval "$(get_lines "$FLAVOR" 'Users')"
    fi

	return 0
}
# <==========================================================>
#  Sets up GPG keys and trust
# <==========================================================>
#  Uses flavor extracts:
# <==========================================================>
#  *> Public Keys
#  *> Private Keys
# <==========================================================>
chroot_keys() {
	output "[Keys & Trust]" PURPLE

	# Defer to flavor definition
    if has_entry "$FLAVOR" 'Public Keys'; then
        eval "$(get_lines "$FLAVOR" 'Public Keys')"
    fi

	# Defer to flavor definition
    if has_entry "$FLAVOR" 'Private Keys'; then
        eval "$(get_lines "$FLAVOR" 'Private Keys')"
    fi

	return 0
}
# <==========================================================>
#  Compiles the local software and installs it
# <==========================================================>
#  Uses flavor extracts:
# <==========================================================>
#  *> Install Local Packages
#  *> Dependency Packages
#  *> Pull Assets
# <==========================================================>
chroot_software() {
	output "[Local Packages]" PURPLE

	# Check for flavor entry
	if has_entry "$FLAVOR" 'Install Local Packages'; then
		# Defer to flavor definition
		eval "$(get_lines "$FLAVOR" 'Install Local Packages')"
	fi

	# Check for flavor entry
	if has_entry "$FLAVOR" 'Dependency Packages'; then
		# Defer to flavor definition
		eval "$(get_lines "$FLAVOR" 'Dependency Packages')"
		# <==============================================>
		#  Mark packages as dependencies:
		# <==============================================>
		output "~ Marking dependency packages as dependencies..." YELLOW
		pacman -D --asdeps $pkgs || return 2
		output "# Dependency packages marked successfully!" GREEN
	fi

	# Check for flavor entry
	if has_entry "$FLAVOR" 'Pull Assets'; then
		# Defer to flavor definition
		eval "$(get_lines "$FLAVOR" 'Pull Assets')"
	fi

	return 0
}
# <==========================================================>
#  Sets up everything related to boot
# <==========================================================>
#  Uses flavor extracts:
# <==========================================================>
#  > Mkinitcpio
#  *> Boot Manager
#  *> EFI Boot Entries
#  *> EFI Boot Fallback
# <==========================================================>
chroot_boot() {
	output "[Boot & Mkinitcpio]" PURPLE

	# Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Mkinitcpio')"

	# Defer to flavor definition
	if has_entry "$FLAVOR" 'Boot Manager'; then
    	eval "$(get_lines "$FLAVOR" 'Boot Manager')"
	fi

	# Defer to flavor definition
    if has_entry "$FLAVOR" 'EFI Boot Entries'; then
        eval "$(get_lines "$FLAVOR" 'EFI Boot Entries')"
    fi

	# Defer to flavor definition
    if has_entry "$FLAVOR" 'EFI Boot Fallback'; then
        eval "$(get_lines "$FLAVOR" 'EFI Boot Fallback')"
    fi

	return 0
}
# <==========================================================>
#  Sets up user and system services
# <==========================================================>
#  Uses flavor extracts:
# <==========================================================>
#  *> User Services
#  > System Services
# <==========================================================>
chroot_services() {
	output "[Setup & Services]" PURPLE

	output "~ Setting up services..." YELLOW

	# Defer to flavor definition
    if has_entry "$FLAVOR" 'User Services'; then
		eval "$(get_lines "$FLAVOR" 'User Services')"
	fi

	# Defer to flavor definition
	eval "$(get_lines "$FLAVOR" 'System Services')"

	output "# Services set up successfully!" GREEN

	return 0
}
# <==========================================================>
#  Cleans after failed or successful installation
# <==========================================================>
#  Uses flavor extracts:
# <==========================================================>
#  *> Clean
#  -> Temp Directory
# <==========================================================>
clean() {
	output "[Clean]" PURPLE

	output "~ Cleaning after installation..." YELLOW

	# Defer to flavor definition
    if has_entry "$FLAVOR" 'Clean'; then
        eval "$(get_lines "$FLAVOR" 'Clean')"
    fi

	# <==============================================>
	#  Remove temp directory:
	# <==============================================>
	local tmp_dir="/mnt$(get_line "$FLAVOR" 'Temp Directory')"
	# <==============================================>
	if [[ -d "$tmp_dir" ]]; then
		rm -fr "$tmp_dir"
	fi

	# <==============================================>
	#  Unmount all mounts for new root:
	# <==============================================>
	# Unmount recursively (-R) all mounts
	# <==============================================>
	umount -R /mnt

	output "# Cleaned after installation successfully!" GREEN

	return 0
}
# <==========================================================>
#  Start Helios Installation Procedure
# <==========================================================>
#  Uses flavor extracts:
# <==========================================================>
#  *> Checks
# <==========================================================>
install() {
	export FLAVOR="$1"
	local stime=$(date +%s) etime
	# Clear $logfile creating it if it does not exist
	> "$logfile_out"
	# Start log
	log "$logfile_out"
	# Print title and description
	output "" off
	output "$TITLE" PURPLE
	output "    Helios Installation Procedure" PURPLE
	# Stage Flag
	output "<< PreInstallation Checks >>" BLUE
	# Defer to flavor definition
    if has_entry "$FLAVOR" 'Checks'; then
        eval "$(get_lines "$FLAVOR" 'Checks')" || { output "Installation Aborted: Some checks failed!" RED; clean; return 1; }
    fi
	# Execute checks
    (check_efi && check_net) || { output "Installation Aborted: Some checks failed!" RED; clean; return 1; }
	# Stage Flag
	output "<< External Installation Stage >>" BLUE
	# Execute external install procedure in current shell so exports and return codes propagate
    { device_fs && software && sysroot; } || { output "Installation Aborted: External Installation Failed!" RED; clean; return 1; }
	# Stage Flag
	output "<< Internal Installation Stage >>" BLUE
	# Copy flavors to new root
	cp -r ./flavors /mnt
	# Stop external logging
	unlog
	# Execute internal install procedure (preserve failure exit code across unlog)
	local chroot_rc=0
    arch-chroot /mnt /bin/bash -c "if log \"$logfile_in\"; then chroot_locales && chroot_users && chroot_keys && chroot_software && chroot_boot && chroot_services; rc=\$?; unlog; else rc=1; fi; exit \$rc" || chroot_rc=$?
	# Move internal log outside even on failure so diagnostics are preserved
	[[ -f "/mnt/${logfile_in}" ]] && mv "/mnt/${logfile_in}" "${logfile_in}"
	# Start logging again
	log "$logfile_out"
	if (( chroot_rc != 0 )); then
		output "Installation Aborted: Internal Installation Failed!" RED
		clean
		return 1
	fi
	# Remove flavors from new root
	rm -fr /mnt/flavors
	# Stage Flag
	output "<< CleanUp Stage >>" BLUE
	# Clean before finishing
	clean
	# Get elapsed time
	etime=$(($(date +%s) - stime))
	# Success messages
	output ">> Restart to log into the new system!" YELLOW
	output ">> Installation completed successfully!" GREEN
	output ">> Elapsed time: $((etime / 60)) minutes $((etime % 60)) seconds" PURPLE
	# Stop external logging
	unlog
	# Return success
	return 0
}
# <==========================================================>
#  [Sequential] Sparker:
# <==========================================================>
#  Set Hooks on all installation functions
# <==========================================================>
sprk_funcs=(
	check_efi
	check_net
	device_fs
	software
	sysroot
	chroot_locales
	chroot_users
	chroot_keys
	chroot_software
	chroot_boot
	chroot_services
)
# <==========================================================>
for func in ${sprk_funcs[@]}; do
    hooker ${func}
done
# <==========================================================>
#  Exports internal installer functions
# <==========================================================>
#  Exporting symbols used inside arch-chroot
#  is required as everything runs in a subshell
# <==========================================================>
export -f _color
export -f log
export -f unlog
export -f input
export -f output
export -f start_spinner
export -f stop_spinner
export -f start_beep
export -f stop_beep
export -f get_line
export -f get_lines
export -f has_entry
# Export hooker functions, and wrapped internals
for func in ${sprk_funcs[@]}; do
    export -f ${func}
    export -f _${func}
done
# <==========================================================>