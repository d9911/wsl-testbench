#!/usr/bin/env bash
# Linux half of WSL Testbench. testbench.ps1 writes the job file and calls:
#   prepare JOB        (root) install listed packages, load kernel modules
#   needs JOB          print the packages that a .deb asks for and Linux lacks
#   offline JOB        print the package servers if packages are missing and Linux
#                      cannot reach the servers
#   port               print the state of the usbipd port as seen from Linux
#   nodes ID           print the /dev nodes of a USB device such as 3151:5030
#   grant JOB USER     (root) give USER the attached device and listed nodes
#   run JOB            start the application, collect logs, write result.txt
#   stop JOB           end an application whose console window was closed
set -u
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

say() { printf '%s\n' "$*"; }

for part in install devices unpack; do
    # shellcheck disable=SC1090
    source "$here/$part.sh"
done

# The fields of a job file. The other parts of this script read them too.
# shellcheck disable=SC2034
load_job() {
    name=app app='' command='' entry='' usb='' smoke=0 proxy='' offline=''
    args=() report=() access=() modules=() packages=() logs=()
    # shellcheck disable=SC1090
    source "$1"
    out=$(cd "$(dirname "$1")" && pwd)
    folder=${XDG_CACHE_HOME:-$HOME/.cache}/wsl-testbench/$name
}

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
    *) say "Usage: $0 prepare|needs|offline|port|nodes|grant|run|stop"; exit 2 ;;
esac
