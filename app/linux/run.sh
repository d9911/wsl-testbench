# The start of the application and what is around it. Loaded by testbench.sh.
# The job variables come from load_job in testbench.sh.
# shellcheck shell=bash disable=SC2034,SC2154

run() {
    local start=() tools pid='' status='' verdict='' reason='' screen attempt=0 file home=$HOME
    say "$$" >"$out/pid"
    mkdir -p "$folder" && touch "$folder/started" || return 1
    find_screen
    if ! { stage && surround; }; then
        rm -f "$out/pid"
        verdict=FAIL reason='not started'
        write_result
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
        [[ $verdict == FAIL && -z $reason && $closing == 0 ]] && screen_lost || break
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
    write_result
    say "Result: $verdict (exit: $status)${reason:+, $reason}"
    [[ $verdict == PASS ]]
}

# Puts the settings of the profile around "start": folder, variables, language,
# screen, an empty home folder, no network, no Windows drives.
surround() {
    local -a variables=() options=()
    local item where=$workdir
    if [[ -n $where ]]; then
        where=$(local_path "$where")
        # shellcheck disable=SC2088
        [[ $where == '~' || $where == '~/'* ]] && where=$HOME${where#\~}
        [[ -d $where ]] || { say "Folder not found: $workdir"; return 1; }
        options+=(-C "$where")
    fi
    if [[ -n $cleanhome ]]; then
        home=$folder/home
        rm -rf "$home" && mkdir -p "$home" || return 1
        options+=(-u XDG_CONFIG_HOME -u XDG_DATA_HOME -u XDG_CACHE_HOME -u XDG_STATE_HOME)
        variables+=("HOME=$home")
    fi
    case $display in
        x11) options+=(-u WAYLAND_DISPLAY); variables+=(GDK_BACKEND=x11 QT_QPA_PLATFORM=xcb SDL_VIDEODRIVER=x11 XDG_SESSION_TYPE=x11) ;;
        wayland) options+=(-u DISPLAY); variables+=(GDK_BACKEND=wayland QT_QPA_PLATFORM=wayland SDL_VIDEODRIVER=wayland XDG_SESSION_TYPE=wayland) ;;
    esac
    [[ -n $software ]] && variables+=(LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe)
    [[ -n $language ]] && variables+=("LANG=$language" "LANGUAGE=${language%%.*}" "LC_ALL=$language")
    for item in ${env[@]+"${env[@]}"}; do
        [[ $item =~ ^[A-Za-z_][A-Za-z0-9_]*= ]] || { say "Expected NAME=VALUE, got: $item"; return 1; }
        variables+=("$item")
    done
    if ((${#variables[@]} + ${#options[@]})); then start=(env "${options[@]}" "${variables[@]}" "${start[@]}"); fi
    if [[ -n $nonetwork$nodrives ]]; then
        options=(unshare --user --map-root-user --mount ${nonetwork:+--net} bash "$here/isolate.sh" "$(id -u)" "$(id -g)" "${nodrives:-0}")
        "${options[@]}" true || { say 'Linux does not allow to close the network or the drives here.'; return 1; }
        start=("${options[@]}" "${start[@]}")
    fi
}

# One start. Sets "verdict", "status" and "reason" for run().
launch() {
    local waited=0 limit=$((smoke > 0 ? smoke : timeout)) watcher before=''
    verdict='' status=''
    [[ -n $picture ]] && before=$(windows)
    if [[ -n $terminal ]] && command -v script >/dev/null && [[ -t 0 || $smoke -gt 0 ]]; then
        launch_in_terminal
    else
        # Its own process group: closing the console must end every child process.
        setsid "${start[@]}" ${args[@]+"${args[@]}"} > >(tee -a "$out/app.log") 2>&1 &
        pid=$!
        say "-$pid" >>"$out/pid"
        watch_session "$pid" &
        watcher=$!
        if ((limit > 0)); then
            while ((waited < limit * 5)) && kill -0 "$pid" 2>/dev/null; do sleep 0.2; waited=$((waited + 1)); done
            if kill -0 "$pid" 2>/dev/null; then
                status=running
                kill -TERM -- "-$pid" 2>/dev/null
                wait_or_kill "$pid"
            fi
        fi
        if [[ -z $status ]]; then
            # Bash would report a crash in its own words, with the line of this file.
            { wait "$pid"; } 2>/dev/null
            status=$?
        fi
        kill "$watcher" 2>/dev/null
        wait "$watcher" 2>/dev/null
    fi
    sleep 0.3
    judge
}

# An application that ignores the request to close is ended after five seconds.
wait_or_kill() {
    local tries
    for ((tries = 0; tries < 25; tries++)); do kill -0 "$1" 2>/dev/null || break; sleep 0.2; done
    kill -KILL -- "-$1" 2>/dev/null
    wait "$1" 2>/dev/null
}

judge() {
    verdict=PASS
    if [[ $status == running ]]; then
        ((smoke > 0)) || { verdict=FAIL reason="still running after $timeout s"; return; }
    elif [[ $status != "${exitcode:-0}" ]]; then
        verdict=FAIL
        [[ -n $exitcode ]] && reason="expected exit code $exitcode"
        return
    fi
    if [[ -n $expect ]] && ! grep -qF -- "$expect" "$out/app.log"; then
        verdict=FAIL reason="expected text is missing: $expect"
    fi
}

# For applications that ask questions or draw in the console. "script" gives them
# a terminal of their own and still writes the log. During a check nobody types.
launch_in_terminal() {
    local line session watcher waited=0 size='stty rows 24 cols 80;'
    # The size belongs to the console of the user when there is one.
    [[ -t 0 ]] && size=''
    # shellcheck disable=SC2016
    line="exec $(printf '%q ' bash -c "$size"'echo "-$$" >>"$0"; exec "$@"' "$out/pid" "${start[@]}" ${args[@]+"${args[@]}"})"
    {
        while ! session=$(sed -n '2s/^-//p' "$out/pid" 2>/dev/null) || [[ -z $session ]]; do sleep 0.1; done
        watch_session "$session"
    } &
    watcher=$!
    if ((smoke > 0)); then
        TERM=${TERM:-xterm} SHELL=/bin/bash script -qefa "$out/app.log" -c "$line" < <(exec sleep $((smoke + 20))) >/dev/null &
        pid=$!
        while ((waited < smoke * 5)) && kill -0 "$pid" 2>/dev/null; do sleep 0.2; waited=$((waited + 1)); done
        if kill -0 "$pid" 2>/dev/null; then
            status=running
            kill -TERM -- "-$(sed -n '2s/^-//p' "$out/pid")" 2>/dev/null
            sleep 0.5
            kill "$pid" 2>/dev/null
            wait "$pid" 2>/dev/null
        else
            wait "$pid"
            status=$?
        fi
    else
        SHELL=/bin/bash script -qefa "$out/app.log" -c "$line"
        status=$?
    fi
    kill "$watcher" 2>/dev/null
    sed -i '/^Script \(started\|done\) on /d' "$out/app.log"
}

stop() {
    local pid home=$HOME
    [[ -n $cleanhome ]] && home=$folder/home
    # First line: this script. Second line: the process group of the application.
    if [[ -r $out/pid ]]; then
        while read -r pid; do [[ $pid =~ ^-?[0-9]+$ ]] && kill -TERM -- "$pid" 2>/dev/null; done <"$out/pid"
        sleep 1
    fi
    collect
}
