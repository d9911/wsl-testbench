# Logs, hints and the result of a run. Loaded by testbench.sh.
# The job variables come from load_job in testbench.sh.
# shellcheck shell=bash disable=SC2034,SC2154

collect() {
    local pattern file target number
    for pattern in ${logs[@]+"${logs[@]}"}; do
        # shellcheck disable=SC2088
        [[ $pattern == '~/'* ]] && pattern=$home/${pattern#\~/}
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

# Text for JSON: quotes, backslashes and control characters are escaped.
json() {
    local text=$1
    text=${text//\\/\\\\}
    text=${text//\"/\\\"}
    text=${text//$'\n'/\\n}
    text=${text//$'\t'/\\t}
    printf '"%s"' "${text//[$'\001'-$'\037']/}"
}

# One more field of result.json. The value is a number, null or finished JSON.
fact() { facts+=("$1" "$2"); }

hint() {
    hints+=("$1")
    say "Hint: $1"
}

# Frequent reasons in the output of an application and what helps.
find_hints() {
    local pattern text
    [[ ! -s $out/app.log ]] || while IFS='|' read -r pattern text; do
        grep -qiE -- "${pattern//;/|}" "$out/app.log" && hint "$text"
    done <<'HINTS'
version .GLIBC_[0-9.]+. not found|The program was built on a newer Linux. Build it on an older one, for example Ubuntu 22.04, or use a newer distribution.
version .GLIBCXX_[0-9.]+. not found|The C++ library of this Linux is too old for the program.
error while loading shared libraries|A library is missing. Start again and agree to install the packages.
libEGL;ZINK;failed to (create;load).*(gl;driver)|The messages about libEGL and MESA are usual in WSL. If the window stays empty, try -Software.
cannot open display;could not connect to display;no protocol specified|There is no Linux screen. Run: Start.cmd -Check
no Qt platform plugin could be initialized;could not load the Qt platform plugin|Qt cannot open a window. The package libxcb-cursor0 is often missing.
Cannot autolaunch D-Bus;Failed to connect to the bus;dbus.*connection refused|The application looks for D-Bus. In WSL it needs systemd=true in /etc/wsl.conf.
Fontconfig error;Cannot load default config file|There are no font settings. Install the packages fontconfig and fonts-dejavu-core.
Failed to load module .canberra-gtk-module|The message about canberra-gtk-module is harmless, only sounds are missing.
SUID sandbox helper;No usable sandbox|A browser engine cannot start its sandbox. For a test, pass --no-sandbox with -Arguments.
Permission denied.*/dev/;/dev/.*Permission denied|A device is closed for this user. List it under "access" in the profile.
No such file or directory.*/dev/uinput;/dev/uinput.*No such file|The module uinput is not loaded. Add it under "modules" in the profile.
GTK_THEME;Theme parsing error|Messages about the theme are harmless.
Address already in use|Another program uses the same port. An earlier start may still be running.
Out of memory;Cannot allocate memory;std::bad_alloc|Linux has no memory left. The limit is memory= in .wslconfig.
No space left on device|The Linux disk is full. command\Clean.cmd deletes the copies of earlier runs.
HINTS
    [[ $status == 139 ]] && hint 'Exit code 139: the application crashed (segmentation fault).'
    [[ $status == 134 ]] && hint 'Exit code 134: the application stopped itself (abort).'
    [[ $status == 127 ]] && hint 'Exit code 127: the program or one of its libraries was not found.'
    [[ $status == 126 ]] && hint 'Exit code 126: the file is not a program that Linux can start.'
    return 0
}

# result.txt is for people, result.json for scripts. Both have the same facts.
write_result() {
    local code=null device=null system facts=() hints=() i list='' item size
    system=$(uname -rm)
    [[ $status =~ ^[0-9]+$ ]] && code=$status
    [[ -n $usb ]] && device=$(json "$usb")
    [[ -e $out/app.log ]] && summarize
    if [[ -z $command && -r $folder/file ]]; then
        read -r size item <"$folder/file"
        fact fileBytes "$size"
        fact sha256 "$(json "$item")"
    fi
    [[ -n $glibc ]] && fact glibcNeeded "$(json "$glibc")"
    find_hints
    for item in ${hints[@]+"${hints[@]}"}; do list+="${list:+, }$(json "$item")"; done
    fact hints "[$list]"
    printf 'result=%s\nexit=%s\nreason=%s\nattempts=%s\nusb=%s\nsystem=%s\n' \
        "$verdict" "$status" "$reason" "$attempt" "${usb:-none}" "$system" >"$out/result.txt"
    {
        printf '{\n  "format": 1,\n  "name": %s,\n  "app": %s,\n  "result": "%s",\n  "exit": %s,\n  "stillRunning": %s,\n  "reason": %s,\n  "attempts": %s,\n  "seconds": %s,\n  "usb": %s,\n  "system": %s,\n  "distribution": %s' \
            "$(json "$name")" "$(json "${app:-$command}")" "$verdict" "$code" "$([[ $status == running ]] && echo true || echo false)" \
            "$(json "$reason")" "$attempt" "$SECONDS" "$device" "$(json "$system")" "$(json "$(distribution)")"
        for ((i = 0; i < ${#facts[@]}; i += 2)); do printf ',\n  "%s": %s' "${facts[i]}" "${facts[i + 1]}"; done
        printf '\n}\n'
    } >"$out/result.json"
}
