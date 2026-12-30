# The screen of WSL and the link from Linux to Windows programs. Loaded by testbench.sh.
# The job variables come from load_job in testbench.sh.
# shellcheck shell=bash disable=SC2034,SC2154

find_screen() {
    [[ -n ${DISPLAY:-}${WAYLAND_DISPLAY:-} ]] && return
    [[ -S /mnt/wslg/runtime-dir/wayland-0 ]] && export WAYLAND_DISPLAY=/mnt/wslg/runtime-dir/wayland-0
    [[ -S /tmp/.X11-unix/X0 ]] && export DISPLAY=:0
    [[ -n ${DISPLAY:-}${WAYLAND_DISPLAY:-} ]] || say "No screen: only console applications will work."
}

# A minimal WSL distribution cannot open files or links, so Windows does it.
write_opener() {
    cat >"$1/xdg-open" <<'OPEN'
#!/usr/bin/env bash
program=explorer.exe item=$1
[[ -f $1 ]] && program=notepad.exe
if [[ -e $1 ]]; then item=$(wslpath -w "$1") || exit 1; fi
for folder in "" /mnt/c/Windows/ /mnt/c/Windows/System32/; do
    if command -v "$folder$program" >/dev/null; then
        cd /mnt/c 2>/dev/null
        setsid "$folder$program" "$item" >/dev/null 2>&1 </dev/null &
        exit 0
    fi
done
exit 1
OPEN
    chmod +x "$1/xdg-open"
}

# The Wayland socket of WSL. A new one means that the WSL screen restarted.
screen_id() { stat -Lc '%i %Y' "${SCREEN_SOCKET:-/mnt/wslg/runtime-dir/wayland-0}" 2>/dev/null; }

# An application cannot survive the loss of its screen, so this is not its fault.
screen_lost() {
    [[ $(screen_id) != "$screen" ]] ||
        grep -qE 'Broken pipe \(os error 32\)|Lost connection to Wayland|The Wayland connection broke|connection to .* broken' "$out/app.log"
}

wait_for_screen() {
    local waited
    for ((waited = 0; waited < 20; waited++)); do
        sleep 1
        [[ -n $(screen_id) ]] && { sleep 2; return; }
    done
    return 1
}
