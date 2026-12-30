# What the application does while it runs. Loaded by testbench.sh.
# The job variables come from load_job in testbench.sh.
# shellcheck shell=bash disable=SC2034,SC2154

# Looks at the session of the application twice a second and writes
#   usage.csv      seconds, memory in KB, processes, processor time in s
#   network.txt    addresses it connected to or listened on
#   window-*.png   pictures of its window, if they were asked for
# "before" has the windows that were open before the start.
watch_session() {
    local session=$1 begin=$SECONDS seen='' shot=0 page ticks count memory cpu pids id
    page=$(getconf PAGESIZE)
    ticks=$(getconf CLK_TCK)
    rm -f "$out/usage.csv"
    while kill -0 "$session" 2>/dev/null; do
        read -r count memory cpu pids < <(cat /proc/[0-9]*/stat 2>/dev/null | awk -v session="$session" '
            { pid = $1; sub(/^.*\) /, ""); if ($4 == session) { n++; memory += $22; cpu += $12 + $13; pids = pids "|" pid } }
            END { print n + 0, memory + 0, cpu + 0, substr(pids, 2) }')
        ((count)) && say "$((SECONDS - begin)),$((memory * page / 1024)),$count,$(awk "BEGIN { print $cpu / $ticks }")" >>"$out/usage.csv"
        [[ -n $pids ]] && ss -tunpaH 2>/dev/null | awk -v pids="pid=($pids)," '
            $0 ~ pids { print ($6 ~ /:\*$/) ? $1 " listens on " $5 : $1 " to " $6 }' >>"$out/network.all"
        if [[ -n $picture ]]; then
            [[ -n $seen ]] || {
                seen=$(comm -13 <(sort <<<"$before") <(windows | sort) | head -1)
                [[ -n $seen ]] && say "$((SECONDS - begin))" >"$out/.window" && shot=$((SECONDS + 1))
            }
            if [[ -n $seen ]] && ((SECONDS >= shot)); then
                id=$out/window-last.png
                [[ -e $out/window-first.png ]] || id=$out/window-first.png
                import -silent -window "$seen" "$id" 2>/dev/null
                shot=$((SECONDS + 3))
            fi
        fi
        sleep 0.5
    done
}

# Visible X11 windows with a name of their own; tooltips and helpers are smaller.
windows() {
    local id size
    xwininfo -root -tree 2>/dev/null | awk '/^ +0x/ && /\("/ { print $1, $0 }' |
        sed -nE 's/^(0x[0-9a-f]+) .*\)  ([0-9]+)x([0-9]+)\+.*/\1 \2 \3/p' | while read -r id size; do
        ((${size% *} >= 60 && ${size#* } >= 40)) && xwininfo -id "$id" 2>/dev/null | grep -q IsViewable && say "$id"
    done
}

# Adds the facts about the run to "facts", see write_result(), and prints them.
summarize() {
    local peak processes seconds cpu growth='' previous same colors count
    if [[ -s $out/usage.csv && $(wc -l <"$out/usage.csv") -ge 3 ]]; then
        IFS=, read -r peak processes cpu seconds growth < <(awk -F, '
            { time[NR] = $1; memory[NR] = $2; if ($2 > peak) peak = $2; if ($3 > most) most = $3; if ($4 > cpu) cpu = $4 }
            END {
                # Growth: the last quarter against the second one, when the start is over.
                for (i = 1; i <= NR; i++) { q = int((i - 1) * 4 / NR); sum[q] += memory[i]; n[q]++ }
                growth = (time[NR] >= 60) ? int((sum[3] / n[3] - sum[1] / n[1]) / 1024) : ""
                printf "%d,%d,%.1f,%d,%s\n", peak / 1024, most, cpu, time[NR], growth }' "$out/usage.csv")
        fact memoryMb "$peak"
        fact processes "$processes"
        fact cpuSeconds "$cpu"
        [[ -n $growth ]] && fact memoryGrowthMb "$growth"
        say "Used: $peak MB of memory, $cpu s of processor time, $processes processes"
        [[ -n $growth ]] && ((growth > 50 && growth * 5 > peak)) &&
            hint "Memory grew by $growth MB during the run. This can be a leak: repeat with a longer -Smoke."
    fi
    if [[ -s $out/network.all ]]; then
        sort -u "$out/network.all" >"$out/network.txt"
        count=$(wc -l <"$out/network.txt")
        fact networkAddresses "$count"
        say "Network: $count addresses, see network.txt"
    fi
    rm -f "$out/network.all"
    if [[ -n $picture ]]; then
        if [[ -s $out/window-first.png ]]; then
            fact windowSeconds "$(<"$out/.window")"
            say "Window: after $(<"$out/.window") s, see window-first.png"
            colors=$(identify -format '%k' "$out/window-first.png" 2>/dev/null)
            [[ $colors == 1 ]] && hint 'The window has one colour only: the application may not draw. Try -Software.'
            previous=$(find "${out%/*}" -maxdepth 2 -path "*-$name/window-first.png" ! -path "$out/*" 2>/dev/null | sort | tail -1)
            if [[ -n $previous && $(identify -format '%wx%h' "$previous") == "$(identify -format '%wx%h' "$out/window-first.png")" ]]; then
                same=$(compare -metric AE -fuzz 8% "$previous" "$out/window-first.png" null: 2>&1 | awk '{ printf "%d", $1 }')
                same=$(identify -format "%[fx:round(1000*${same:-0}/(w*h))/10]" "$out/window-first.png")
                fact pictureChangePercent "$same"
                say "Picture: $same% differs from the previous run"
            fi
        else
            say 'No window was seen.'
            fact windowSeconds null
        fi
        rm -f "$out/.window"
    fi
    # The caches of Testbench itself are in the home folder too.
    find "$home" -xdev -type f -newer "$folder/started" ! -path "$cache/*/unpacked*" ! -path "$folder/started" 2>/dev/null |
        grep -v "^$cache/[^/]*/[^/]*$" | sed "s|^$home/|~/|" | sort | head -500 >"$out/files.txt"
    if [[ -s $out/files.txt ]]; then
        fact filesWritten "$(wc -l <"$out/files.txt")"
        say "Files: $(wc -l <"$out/files.txt") written in the home folder, see files.txt"
    else
        rm -f "$out/files.txt"
    fi
}
