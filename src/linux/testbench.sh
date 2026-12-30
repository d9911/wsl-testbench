#!/usr/bin/env bash
# Linux half of WSL Testbench. testbench.ps1 writes the job file and calls:
#   prepare JOB        (root) install listed packages, load kernel modules
#   port               print the state of the usbipd port as seen from Linux
#   grant JOB USER     (root) give USER the attached device and listed nodes
#   run JOB            start the application, collect logs, write result.txt
#   stop JOB           end an application whose console window was closed
set -u

say() { printf '%s\n' "$*"; }

load_job() {
    name=app app='' command='' entry='' usb='' smoke=0
    args=() report=() access=() modules=() packages=() logs=()
    # shellcheck disable=SC1090
    source "$1"
    out=$(cd "$(dirname "$1")" && pwd)
    folder=${XDG_CACHE_HOME:-$HOME/.cache}/wsl-testbench/$name
}

prepare() {
    local module package missing=()
    for package in ${packages[@]+"${packages[@]}"}; do
        [[ $package =~ ^[a-z0-9][a-z0-9+.-]+$ ]] || { say "Bad package name: $package"; return 1; }
        dpkg-query -W -f='${Status}' "$package" 2>/dev/null | grep -q 'install ok installed' || missing+=("$package")
    done
    if ((${#missing[@]})); then
        command -v apt-get >/dev/null || { say "Install these packages yourself: ${missing[*]}"; return 1; }
        say "Installing: ${missing[*]}"
        local limits=(-o Acquire::http::Timeout=20 -o Acquire::https::Timeout=20 -o Acquire::Retries=1 -o DPkg::Lock::Timeout=30)
        timeout 180 apt-get "${limits[@]}" update
        DEBIAN_FRONTEND=noninteractive timeout --foreground 900 \
            apt-get "${limits[@]}" install -y --no-install-recommends "${missing[@]}" || return 1
    fi
    [[ -n $usb ]] && modules+=(vhci-hcd)
    for module in ${modules[@]+"${modules[@]}"}; do
        [[ $module =~ ^[A-Za-z0-9_-]+$ ]] || { say "Bad module name: $module"; return 1; }
        modprobe "$module" 2>/dev/null || say "Kernel module is not available: $module"
    done
    return 0
}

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
    local user=$1 pattern node nodes=() try
    id "$user" >/dev/null || return 1
    if [[ -n $usb ]]; then
        # shellcheck disable=SC2034
        for try in 1 2 3 4 5 6 7 8 9 10; do
            mapfile -t nodes < <(usb_nodes "$usb")
            ((${#nodes[@]} > 1)) && break
            sleep 1
        done
        ((${#nodes[@]})) || say "Linux does not see USB device $usb."
    fi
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

find_screen() {
    [[ -n ${DISPLAY:-}${WAYLAND_DISPLAY:-} ]] && return
    [[ -S /mnt/wslg/runtime-dir/wayland-0 ]] && export WAYLAND_DISPLAY=/mnt/wslg/runtime-dir/wayland-0
    [[ -S /tmp/.X11-unix/X0 ]] && export DISPLAY=:0
    [[ -n ${DISPLAY:-}${WAYLAND_DISPLAY:-} ]] || say "No screen: only console applications will work."
}

is_elf() { [[ $(head -c 4 "$1" 2>/dev/null | od -An -tx1 | tr -d ' \n') == 7f454c46 ]]; }

check_elf() {
    is_elf "$1" || return 0
    local machine
    machine=$(od -An -tu2 -j18 -N2 "$1" | tr -d ' ')
    case $machine:$(uname -m) in
        62:x86_64 | 183:aarch64) ;;
        62:* | 183:*) say "This file is built for another processor ($(uname -m) is needed)."; return 1 ;;
    esac
    ldd "$1" 2>/dev/null | awk '/not found/ {print "Missing library: " $1}'
    return 0
}

# The program inside an archive: the one from the .desktop file, or the only executable.
find_entry() {
    local root=$1 desktop program found=() file
    if [[ -n $entry ]]; then
        [[ $entry != *..* && -f $root/$entry ]] && { say "$root/$entry"; return; }
        return 1
    fi
    desktop=$(find "$root" -name '*.desktop' -type f | sort | head -1)
    if [[ -n $desktop ]]; then
        program=$(sed -n 's/^Exec=//p' "$desktop" | head -1 | awk '{print $1}' | tr -d '"')
        file=$(find "$root" -type f -name "${program##*/}" -perm -u+x | head -1)
        [[ -n $program && -n $file ]] && { say "$file"; return; }
    fi
    while IFS= read -r file; do is_elf "$file" && found+=("$file"); done < <(find "$root" -type f -perm -u+x ! -name '*.so*')
    ((${#found[@]} == 1)) && { say "${found[0]}"; return; }
    return 1
}

# Sets "start" to the command line. Files run from the Linux disk: it is faster
# than a Windows drive and keeps the original untouched.
stage() {
    local source copy
    if [[ -n $command ]]; then start=(bash -c "$command"); return; fi
    source=$app
    [[ $app =~ ^[A-Za-z]:[\\/] || $app == \\\\* ]] && source=$(wslpath -u "$app")
    [[ -f $source ]] || { say "File not found: $app"; return 1; }
    copy=$folder/${source##*/}
    cmp -s "$source" "$copy" || cp "$source" "$copy" || return 1
    case ${copy,,} in
        *.tar | *.tar.* | *.tgz | *.txz | *.zip | *.deb)
            rm -rf "$folder/unpacked"
            mkdir "$folder/unpacked"
            case ${copy,,} in
                *.deb) dpkg-deb -x "$copy" "$folder/unpacked" ;;
                *.zip) if command -v unzip >/dev/null; then unzip -q "$copy" -d "$folder/unpacked"
                       else say 'Needs the "unzip" package.'; return 1; fi ;;
                *) tar -xf "$copy" -C "$folder/unpacked" ;;
            esac || { say "Could not unpack ${copy##*/}"; return 1; }
            copy=$(find_entry "$folder/unpacked") || {
                say 'Several programs or none inside. Set "entry" in the profile to one of:'
                find "$folder/unpacked" -type f -perm -u+x -printf '  %P\n' | head -20
                return 1
            }
            ;;
        *.rpm | *.exe | *.msi | *.dmg) say "This file type cannot run here: ${copy##*/}"; return 1 ;;
    esac
    chmod u+x "$copy" || return 1
    check_elf "$copy" || return 1
    if [[ ${copy,,} == *.appimage ]] && { [[ ! -r /dev/fuse || ! -w /dev/fuse ]] || ! { command -v fusermount3 || command -v fusermount; } >/dev/null; }; then
        export APPIMAGE_EXTRACT_AND_RUN=1
    fi
    start=("$copy")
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

collect() {
    local pattern file target number
    for pattern in ${logs[@]+"${logs[@]}"}; do
        # shellcheck disable=SC2088
        [[ $pattern == '~/'* ]] && pattern=$HOME/${pattern#\~/}
        while IFS= read -r file; do
            [[ -f $file && -s $file ]] || continue
            if [[ ! $file -nt $folder/started ]]; then say "Skipped, not from this run: $file"; continue; fi
            target=${file##*/}
            number=2
            while [[ -e $out/logs/$target ]]; do target=$number-${file##*/}; number=$((number + 1)); done
            mkdir -p "$out/logs" && cp "$file" "$out/logs/$target" && say "Log: logs/$target ($file)"
        done < <(compgen -G "$pattern")
    done
}

run() {
    local start=() tools pid='' status='' verdict='' reason='' screen attempt file
    say "$$" >"$out/pid"
    mkdir -p "$folder" && touch "$folder/started" || return 1
    find_screen
    if ! stage; then
        rm -f "$out/pid"
        printf 'result=FAIL\nreason=not started\n' >"$out/result.txt"
        return 1
    fi
    tools=$(mktemp -d) && write_opener "$tools"
    export PATH=$tools:$PATH
    if ((${#report[@]})); then
        timeout 30 "${start[@]}" "${report[@]}" >"$out/report.txt" 2>&1
        cat "$out/report.txt"
    fi
    trap 'kill -TERM -- "-$pid" 2>/dev/null; closing=1' INT TERM HUP
    closing=0
    for attempt in 1 2; do
        screen=$(screen_id)
        say "Starting $name"
        launch
        [[ $verdict == FAIL && $closing == 0 ]] && screen_lost || break
        reason='the WSL screen closed or restarted'
        say "Not an application error: $reason."
        ((attempt == 1)) && wait_for_screen || break
        say 'Trying once more.'
        reason=''
    done
    trap - INT TERM HUP
    rm -f "$out/pid"
    rm -rf "$tools"
    collect
    if [[ $verdict == FAIL ]]; then
        for file in weston.log stderr.log; do
            [[ -r /mnt/wslg/$file ]] && tail -n 200 "/mnt/wslg/$file" >"$out/wsl-$file"
        done
    fi
    printf 'result=%s\nexit=%s\nreason=%s\nattempts=%s\nusb=%s\nsystem=%s\n' \
        "$verdict" "$status" "$reason" "$attempt" "${usb:-none}" "$(uname -rm)" >"$out/result.txt"
    say "Result: $verdict (exit: $status)${reason:+, $reason}"
    [[ $verdict == PASS ]]
}

# One start. Sets "verdict" and "status" for run().
launch() {
    local waited=0
    verdict='' status=''
    # Its own process group: closing the console must end every child process.
    setsid "${start[@]}" ${args[@]+"${args[@]}"} > >(tee -a "$out/app.log") 2>&1 &
    pid=$!
    say "-$pid" >>"$out/pid"
    if ((smoke > 0)); then
        while ((waited < smoke * 5)) && kill -0 "$pid" 2>/dev/null; do sleep 0.2; waited=$((waited + 1)); done
        if kill -0 "$pid" 2>/dev/null; then
            verdict=PASS status=running
            kill -TERM -- "-$pid" 2>/dev/null
            wait "$pid" 2>/dev/null
        fi
    fi
    if [[ -z $verdict ]]; then
        wait "$pid"
        status=$?
        verdict=FAIL
        ((status == 0)) && verdict=PASS
    fi
    sleep 0.3
}

stop() {
    local pid
    # First line: this script. Second line: the process group of the application.
    if [[ -r $out/pid ]]; then
        while read -r pid; do [[ $pid =~ ^-?[0-9]+$ ]] && kill -TERM -- "$pid" 2>/dev/null; done <"$out/pid"
        sleep 1
    fi
    collect
}

case ${1:-} in
    prepare) load_job "$2"; prepare ;;
    port) port ;;
    nodes) usb_nodes "$2" ;;
    grant) load_job "$2"; grant "$3" ;;
    run) load_job "$2"; run ;;
    stop) load_job "$2"; stop ;;
    *) say "Usage: $0 prepare|port|grant|run|stop"; exit 2 ;;
esac
