
mount_flavor() {
    FLAVOR="$1"
    # Print current devices table
    output "$(lsblk -o NAME,PARTLABEL,LABEL,FSTYPE,SIZE)" BLUE
    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Device Prompts')"
    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Mount Options')"
    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Mount Partitions')"
}

unmount_flavor() {
    umount -R /mnt
}