
mount() {
    FLAVOR="$1"
    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Device Prompts')"
    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Mount Options')"
    # Defer to flavor definition
    eval "$(get_lines "$FLAVOR" 'Mount Partitions')"
}

unmount() {
    umount -R /mnt
}