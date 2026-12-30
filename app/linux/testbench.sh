#!/usr/bin/env bash
# Linux half of WSL Testbench. testbench.ps1 writes the job file and calls:
#   prepare JOB        (root) install listed packages, load kernel modules
#   needs JOB          print the packages that a .deb asks for and Linux lacks
#   offline JOB        print the package servers if packages are missing and Linux
#                      cannot reach the servers
#   port               print the state of the usbipd port as seen from Linux
#   grant JOB USER     (root) give USER the attached device and listed nodes
#   run JOB            start the application, collect logs, write result.txt
#   stop JOB           end an application whose console window was closed
set -u
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

say() { printf '%s\n' "$*"; }

load_job() {
    name=app app='' command='' entry='' usb='' smoke=0 proxy='' offline=''
    args=() report=() access=() modules=() packages=() logs=()
    # shellcheck disable=SC1090
    source "$1"
    out=$(cd "$(dirname "$1")" && pwd)
    folder=${XDG_CACHE_HOME:-$HOME/.cache}/wsl-testbench/$name
}

# Tools that unpack the chosen file and are not part of a small distribution.
unpackers() {
    local tool
    case ${app,,} in
        *.rpm) for tool in rpm2cpio cpio; do command -v "$tool" >/dev/null || packages+=("$tool"); done ;;
        *.zip) command -v unzip >/dev/null || packages+=(unzip) ;;
        *.zst) command -v zstd >/dev/null || packages+=(zstd) ;;
        *.xz | *.txz) command -v xz >/dev/null || packages+=(xz-utils) ;;
    esac
}

# Sets "missing" to the listed packages that are not installed.
find_missing() {
    local package
    missing=()
    [[ -n $command ]] || unpackers
    for package in ${packages[@]+"${packages[@]}"}; do
        [[ $package =~ ^[a-z0-9][a-z0-9+.-]+$ ]] || { say "Bad package name: $package" >&2; return 1; }
        dpkg-query -W -f='${Status}' "$package" 2>/dev/null | grep -q 'install ok installed' || missing+=("$package")
    done
}

offline() {
    local missing server servers=()
    find_missing && ((${#missing[@]})) || return 0
    while IFS= read -r server; do
        [[ $server == https://* ]] && server=${server#https://} && [[ $server != *:* ]] && server+=:443
        server=${server#http://}
        [[ $server == *:* ]] || server+=:80
        servers+=("$server")
    done < <(grep -rhsE '^[^#]*https?://' "${APT_FOLDER:-/etc/apt}/sources.list" "${APT_FOLDER:-/etc/apt}/sources.list.d" |
        grep -oE 'https?://[^/ ]+' | sort -u)
    ((${#servers[@]})) || return 0
    # One answering server is enough: a single broken mirror does not mean "no internet".
    for server in "${servers[@]}"; do
        timeout 4 bash -c "exec 3<>/dev/tcp/${server%:*}/${server##*:}" 2>/dev/null && return 0
    done
    say "${servers[*]}"
}

install_missing() {
    local limits=(-o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 -o Acquire::Retries=1 -o DPkg::Lock::Timeout=30)
    command -v apt-get >/dev/null || return 1
    if [[ $proxy =~ ^http://127\.0\.0\.1:[0-9]+$ ]]; then
        limits+=(-o "Acquire::http::Proxy=$proxy" -o "Acquire::https::Proxy=$proxy" -o Acquire::http::Pipeline-Depth=0)
    fi
    say "Installing: ${missing[*]}"
    timeout 180 apt-get "${limits[@]}" update
    DEBIAN_FRONTEND=noninteractive timeout --foreground 900 \
        apt-get "${limits[@]}" install -y --no-install-recommends "${missing[@]}"
}

prepare() {
    local module missing
    find_missing || return 1
    if ((${#missing[@]})); then
        [[ -z $offline ]] && install_missing || say "Not installed: ${missing[*]}. Trying without them."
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

# The program inside a package: "entry", the one from the .desktop file, the one
# named like the file, or the only executable. Prints a path relative to the root.
find_entry() {
    local root=$1 file program best='' found=()
    if [[ -n $entry ]]; then
        [[ $entry != *..* && -f $root/${entry#/} ]] && { say "${entry#/}"; return; }
        return 1
    fi
    file=$(find "$root" -name '*.desktop' -type f -path '*applications*' | sort | head -1)
    [[ -n $file ]] || file=$(find "$root" -name '*.desktop' -type f | sort | head -1)
    if [[ -n $file ]]; then
        program=$(sed -n 's/^Exec=//p' "$file" | head -1 | awk '{print $1}' | tr -d '"')
        [[ $program == /* && -f $root$program ]] && { say "${program#/}"; return; }
        file=$(find "$root" \( -type f -o -type l \) -name "${program##*/}" | sort | head -1)
        [[ -n $program && -f $file ]] && { say "${file#"$root/"}"; return; }
    fi
    while IFS= read -r file; do
        is_elf "$file" || continue
        found+=("$file")
        program=${file##*/}
        [[ ${2,,} == "${program,,}"* && ${#program} -gt ${#best} ]] && best=$program && entry=${file#"$root/"}
    done < <(find "$root" -type f -perm -u+x ! -name '*.so*' | sort)
    [[ -n $best ]] && { say "$entry"; return; }
    ((${#found[@]} == 1)) && { say "${found[0]#"$root/"}"; return; }
    return 1
}

# Debian package names that a .deb asks for and this system does not have.
missing_depends() {
    local item
    while read -r item; do
        item=${item%%[ (:|]*}
        [[ -z $item ]] || dpkg-query -W -f='${Status}' "$item" 2>/dev/null | grep -q 'install ok installed' || say "$item"
    done < <(dpkg-deb -f "$1" Pre-Depends Depends 2>/dev/null | sed 's/^[A-Za-z-]*: //' | tr ',' '\n')
}

needs() {
    [[ -z $command && ${app,,} == *.deb ]] || return 0
    local source=$app
    [[ $app =~ ^[A-Za-z]:[\\/] || $app == \\\\* ]] && source=$(wslpath -u "$app")
    missing_depends "$source" | tr '\n' ' '
}

# Starts a program with the package laid over the system folders. Only this program
# sees them there: nothing is installed. Without such a view it gets search paths.
start_unpacked() {
    local root=$1 program=$2 path libs='' schemas=$1.schemas
    local -a layers=() view
    for path in usr opt etc; do [[ -d $root/$path && -d /$path ]] && layers+=("$path"); done
    if [[ -d $root/usr/share/glib-2.0/schemas ]] && command -v glib-compile-schemas >/dev/null; then
        mkdir -p "$schemas" && glib-compile-schemas --targetdir="$schemas" "$root/usr/share/glib-2.0/schemas" 2>/dev/null &&
            export GSETTINGS_SCHEMA_DIR=$schemas
    fi
    mkdir -p "$root.view"
    view=(unshare --user --map-root-user --mount bash "$here/overlay.sh"
        "$root" "$root.view" "$(id -u)" "$(id -g)" "${layers[*]}")
    if [[ $program =~ ^(usr|opt|etc)/ && $root != *[:,\\]* ]] && "${view[@]}" true; then
        start=("${view[@]}" "/$program")
        return
    fi
    say 'The package cannot be shown in the system folders here. Using search paths instead.'
    for path in usr/lib usr/lib64 "usr/lib/$(uname -m)-linux-gnu" lib lib64; do
        [[ -d $root/$path ]] && libs+=$root/$path:
    done
    export LD_LIBRARY_PATH=$libs${LD_LIBRARY_PATH:-}
    export PATH=$root/usr/bin:$PATH
    export XDG_DATA_DIRS=$root/usr/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}
    start=("$root/$program")
}

# FUSE lets an AppImage run as it is. Older ones also need libfuse2, which current
# distributions no longer have.
can_mount() {
    [[ -r /dev/fuse && -w /dev/fuse ]] || return 1
    command -v fusermount3 >/dev/null || command -v fusermount >/dev/null || return 1
    ! head -c 1000000 "$1" | grep -qa 'libfuse\.so\.2' || PATH=$PATH:/sbin ldconfig -p | grep -q 'libfuse\.so\.2'
}

# Sets "start" to the command line. Files run from the Linux disk: it is faster
# than a Windows drive and keeps the original untouched.
stage() {
    local source copy program root=$folder/unpacked
    if [[ -n $command ]]; then start=(bash -c "$command"); return; fi
    source=$app
    [[ $app =~ ^[A-Za-z]:[\\/] || $app == \\\\* ]] && source=$(wslpath -u "$app")
    [[ -f $source ]] || { say "File not found: $app"; return 1; }
    copy=$folder/${source##*/}
    cmp -s "$source" "$copy" || cp "$source" "$copy" || return 1
    [[ -d $root ]] && chmod -R u+w "$root" && rm -rf "$root"
    case ${copy,,} in
        *.tar | *.tar.* | *.tgz | *.txz | *.zip | *.deb | *.rpm)
            mkdir "$root"
            case ${copy,,} in
                *.deb) dpkg-deb -x "$copy" "$root" ;;
                *.rpm) (cd "$root" && rpm2cpio "$copy" | cpio -idm --quiet --no-absolute-filenames) ;;
                *.zip) unzip -q "$copy" -d "$root" ;;
                *) tar -xf "$copy" -C "$root" ;;
            esac || { say "Could not unpack ${copy##*/}"; return 1; }
            program=$(find_entry "$root" "${copy##*/}") || {
                say 'Several programs or none inside. Choose one with -Entry:'
                find "$root" -type f -perm -u+x ! -name '*.so*' -printf '  %P\n' | sort | head -20
                return 1
            }
            chmod u+x "$root/$program"
            check_elf "$root/$program" || return 1
            start_unpacked "$root" "$program"
            return
            ;;
        *.exe | *.msi | *.dmg | *.apk | *.flatpak | *.snap) say "This file type cannot run here: ${copy##*/}"; return 1 ;;
    esac
    chmod u+x "$copy" || return 1
    check_elf "$copy" || return 1
    start=("$copy")
    if [[ ${copy,,} == *.appimage ]] && ! can_mount "$copy"; then
        say 'No FUSE for this AppImage, unpacking it.'
        mkdir "$root" && (cd "$root" && "$copy" --appimage-extract >/dev/null 2>&1) && [[ -x $root/squashfs-root/AppRun ]] ||
            { say 'Could not unpack this AppImage.'; return 1; }
        export APPIMAGE=$copy APPDIR=$root/squashfs-root
        start=("$root/squashfs-root/AppRun")
    fi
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
    offline) load_job "$2"; offline ;;
    port) port ;;
    needs) load_job "$2"; needs ;;
    nodes) usb_nodes "$2" ;;
    grant) load_job "$2"; grant "$3" ;;
    run) load_job "$2"; run ;;
    stop) load_job "$2"; stop ;;
    *) say "Usage: $0 prepare|port|grant|run|stop"; exit 2 ;;
esac
