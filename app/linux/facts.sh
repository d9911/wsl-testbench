# What -Check in Windows needs to know about this Linux. Loaded by testbench.sh.
# shellcheck shell=bash

facts() {
    local server=''
    say "distribution=$(distribution)"
    say "user=$(id -un)"
    say "processor=$(uname -m)"
    say "manager=$(manager)"
    say "glibc=$(getconf GNU_LIBC_VERSION 2>/dev/null | cut -d' ' -f2)"
    say "network=$(wslinfo --networking-mode 2>/dev/null)"
    say "screen=$([[ -S /mnt/wslg/runtime-dir/wayland-0 || -S /tmp/.X11-unix/X0 || -n ${DISPLAY:-} ]] && echo yes || echo no)"
    say "fuse=$([[ -r /dev/fuse && -w /dev/fuse ]] && { command -v fusermount3 || command -v fusermount; } >/dev/null && echo yes || echo no)"
    say "view=$(unshare --user --map-root-user --mount true 2>/dev/null && echo yes || echo no)"
    say "systemd=$([[ -d /run/systemd/system ]] && echo yes || echo no)"
    say "graphics=$([[ -e /dev/dxg ]] && echo yes || echo no)"
    say "sound=$([[ -S /mnt/wslg/PulseServer ]] && echo yes || echo no)"
    say "uinput=$([[ -e /dev/uinput ]] || modinfo uinput >/dev/null 2>&1 && echo yes || echo no)"
    say "usb=$([[ -d /sys/devices/platform/vhci_hcd.0 ]] || modinfo vhci-hcd >/dev/null 2>&1 && echo yes || echo no)"
    say "freeMb=$(df -Pm "$HOME" | awk 'NR == 2 { print $4 }')"
    say "memoryMb=$(awk '/^MemTotal/ { print int($2 / 1024) }' /proc/meminfo)"
    say "port=$(port)"
    if [[ $(manager) == apt ]]; then
        # shellcheck disable=SC2034
        server=$(packages=(wsl-testbench-check) app='' command=x picture='' language='' && offline)
        say "packages=$([[ -z $server ]] && echo yes || echo no)"
    fi
}
