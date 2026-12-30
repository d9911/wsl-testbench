# The usbipd port and access to device nodes. Loaded by testbench.sh.
# The job variables come from load_job in testbench.sh.
# shellcheck shell=bash disable=SC2034,SC2154

port() {
    local host=127.0.0.1
    [[ $(wslinfo --networking-mode 2>/dev/null) == mirrored ]] ||
        host=$(ip -4 route show default 2>/dev/null | awk '{print $3; exit}')
    if [[ -n $host ]] && timeout 4 bash -c "exec 3<>/dev/tcp/$host/3240" 2>/dev/null; then say open; else say closed; fi
}

# Every /dev node that belongs to one USB device: raw USB, HID, input, serial.
usb_nodes() {
    local vendor=${1%%:*} product=${1##*:} device node
    for device in "${SYS_USB:-/sys/bus/usb/devices}"/*; do
        [[ -r $device/idVendor && $(<"$device/idVendor") == "$vendor" && $(<"$device/idProduct") == "$product" ]] || continue
        grep -rhs --include=uevent '^DEVNAME=' "$device/" | sort -u | while IFS='=' read -r _ node; do
            node=${node#/dev/}
            # Disks stay with root: a test application has no reason to write to them.
            [[ $node == sd* || $node == sg* || $node == bsg/* ]] || say "/dev/$node"
        done
    done
}

grant() {
    local user=$1 pattern node nodes=() try device found
    id "$user" >/dev/null || return 1
    # Several devices are divided by spaces.
    for device in $usb; do
        # shellcheck disable=SC2034
        for try in 1 2 3 4 5 6 7 8 9 10; do
            mapfile -t found < <(usb_nodes "$device")
            ((${#found[@]} > 1)) && break
            sleep 1
        done
        if ((${#found[@]})); then nodes+=("${found[@]}"); else say "Linux does not see USB device $device."; fi
    done
    for pattern in ${access[@]+"${access[@]}"}; do
        [[ $pattern =~ ^/dev/[A-Za-z0-9/_*-]+$ ]] || { say "Only /dev paths can be listed: $pattern"; return 1; }
        while IFS= read -r node; do nodes+=("$node"); done < <(compgen -G "$pattern")
        compgen -G "$pattern" >/dev/null || say "Not present: $pattern"
    done
    # Ownership of device nodes lasts until the device is detached or WSL restarts.
    for node in ${nodes[@]+"${nodes[@]}"}; do
        [[ -c $node ]] && chown "$user" "$node" && chmod u+rw "$node" && say "Access: $node"
    done
    return 0
}

# A board in its boot mode comes back with another ID and gets a new node.
follow() {
    local user=$1 device node
    for ((device = 0; device < 50; device++)); do [[ -e $out/pid ]] && break; sleep 0.2; done
    while [[ -e $out/pid ]]; do
        for device in $usb; do
            while IFS= read -r node; do
                [[ -c $node && $(stat -c %U "$node") != "$user" ]] && chown "$user" "$node" && chmod u+rw "$node" && say "Access: $node"
            done < <(usb_nodes "$device")
        done
        sleep 1
    done
}
