#!/usr/bin/env bash
# End-to-end check on Linux without WSL or USB hardware. Needs PowerShell 7,
# python3 and dpkg-deb. Stand-ins for wsl.exe and usbipd run the real scripts.
set -u
root=$(cd "$(dirname "$0")/../.." && pwd)
pwsh=${PWSH:-pwsh}
command -v "$pwsh" >/dev/null || { echo "PowerShell 7 is missing: https://aka.ms/powershell" >&2; exit 1; }
work=$(mktemp -d)
trap 'pkill -f "^sleep 86400"; kill "${listener:-}" 2>/dev/null; rm -rf "$work"' EXIT
mkdir "$work/app"
cp -r "$root/app/windows" "$root/app/linux" "$work/app/"
cp "$root/app/VERSION" "$work/app/"
mkdir -p "$work/app/profiles/local" "$work/docs" "$work/bin" "$work/home" "$work/files" "$work/sys/7-2/7-2:1.0"
cp "$root/app/profiles/testbench.schema.json" "$work/app/profiles/"; cp "$root/docs/OPTIONS.md" "$work/docs/"
# Linux has no hidden windows and no administrator prompt.
sed -i 's/ -WindowStyle Hidden//; s/ -Verb RunAs//' "$work/app/windows/"*.ps1
cat >"$work/bin/wsl.exe" <<'FAKE'
#!/usr/bin/env bash
echo "wsl $*" >>"$CALLS"
while (($#)); do
    case $1 in
        --shutdown) pkill -f '^sleep 86400'; exit 0 ;;
        -d | -u) shift 2 ;;
        --cd) cd "$2" || exit 1; shift 2 ;;
        --list) printf '  NAME            STATE           VERSION\n* Ubuntu          Running         2\n  Debian          Stopped         2\n'; exit 0 ;;
        --exec | --) shift; exec "$@" ;;
        *) echo "unexpected: $1" >&2; exit 9 ;;
    esac
done
FAKE
cat >"$work/bin/usbipd" <<'FAKE'
#!/usr/bin/env bash
echo "usbipd $*" >>"$CALLS"
[[ $1 == state ]] && cat <<'JSON'
{"Devices":[
{"BusId":"4-8","Description":"Audio","InstanceId":"USB\\VID_0414&PID_A00B\\1","PersistedGuid":null,"ClientIPAddress":null},
{"BusId":"7-2","Description":"Keyboard","InstanceId":"USB\\VID_3151&PID_5030\\1","PersistedGuid":"x","ClientIPAddress":null},
{"BusId":null,"Description":"Unplugged","InstanceId":"USB\\VID_1111&PID_2222\\1","PersistedGuid":"y","ClientIPAddress":null}]}
JSON
exit "${USBIPD_EXIT:-0}"
FAKE
printf '#!/usr/bin/env bash\nexec "%s" "$@"\n' "$(command -v "$pwsh")" >"$work/bin/powershell.exe"
printf '#!/usr/bin/env bash\nprintf "%%s\\n" "$1"\n' >"$work/bin/wslpath"
printf '#!/usr/bin/env bash\necho mirrored\n' >"$work/bin/wslinfo"
chmod +x "$work/bin/"*
echo 3151 >"$work/sys/7-2/idVendor"; echo 5030 >"$work/sys/7-2/idProduct"
printf 'DEVNAME=bus/usb/001/002\n' >"$work/sys/7-2/uevent"
mkdir -p "$work/sys/7-2/7-2:1.0/hidraw0" "$work/sys/7-2/7-2:1.0/sda"
printf 'DEVNAME=hidraw0\n' >"$work/sys/7-2/7-2:1.0/hidraw0/uevent"
printf 'DEVNAME=sda\n' >"$work/sys/7-2/7-2:1.0/sda/uevent"

export PATH="$work/bin:$PATH" HOME="$work/home" USERPROFILE="$work/home" CALLS="$work/calls" SYS_USB="$work/sys"
# The checks compare English messages.
export LC_ALL=C.UTF-8
unset XDG_CACHE_HOME DISPLAY WAYLAND_DISPLAY no_proxy NO_PROXY http_proxy https_proxy
failed=0 passed=0
bench() { rm -rf "$work/build"; : >"$CALLS"; "$pwsh" -NoProfile -File "$work/app/windows/testbench.ps1" "$@" >"$work/text" 2>&1; code=$?; text=$(<"$work/text"); }
check() {
    if eval "$2"; then echo "ok    $1"; passed=$((passed + 1)); return; fi
    echo "FAIL  $1"; echo "$text" | sed 's/^/      /'; failed=$((failed + 1))
    # GitHub shows the log only after a sign-in, but these notes to everyone.
    [[ -z ${GITHUB_ACTIONS:-} ]] || echo "::error title=Check failed::$1%0A$(tail -n 15 <<<"$text" | sed 's/%/%25/g; s/\r//g' | sed ':a;N;$!ba;s/\n/%0A/g')"
}
has() { grep -qF -- "$1" <<<"$text"; }
result() { cat "$work"/build/runs/*/result.txt 2>/dev/null; }

app="$work/files/it's an app.sh"
printf '#!/bin/sh\necho "hello $1"\nmkdir -p ~/.config/demo; echo line > "$HOME/.config/demo/a b.log"\n' >"$app"
bench "$app" -NoUsb -Yes
check 'a file with a space and a quote runs' '((code == 0)) && has "hello" && [[ $(result) == *result=PASS* ]]'

bench -Command 'exit 3' -NoUsb -Yes
check 'a failing application gives FAIL and an exit code' '((code == 1)) && [[ $(result) == *result=FAIL*exit=3* ]]'

bench -Command 'sleep 60 & sleep 60' -NoUsb -Yes -Smoke 1
check 'smoke test passes while running and leaves no process' '((code == 0)) && [[ $(result) == *exit=running* ]] && ! pgrep -f "^sleep 60"'

cat >"$work/app/profiles/local/demo.json" <<JSON
{"app": "$app", "args": ["a \$(id) 'b'"], "report": ["--version"], "usb": ["3151:5030"], "logs": ["~/.config/demo/*.log"]}
JSON
bench demo -Yes
check 'a closed usbipd port offers mirrored networking and attaches nothing' '((code == 1)) && has "3240" && grep -qx networkingMode=mirrored "$HOME/.wslconfig" && ! grep -q "usbipd attach" "$CALLS"'
python3 -m http.server 3240 --bind 127.0.0.1 >/dev/null 2>&1 & listener=$!
sleep 1
bench demo -Yes
check 'profile arguments are passed literally' 'has "hello a \$(id) '"'"'b'"'"'"'
check 'profile logs and the report are collected' '[[ -f $(echo "$work"/build/runs/*/logs/"a b.log") && $(cat "$work"/build/runs/*/report.txt) == "hello --version" ]]'
check 'the USB device is attached and returned' 'grep -q "attach --wsl --busid 7-2" "$CALLS" && [[ $(grep usbipd "$CALLS" | tail -1) == "usbipd detach --busid 7-2" ]]'

mkdir -p "$HOME/.old" "$HOME/one" "$HOME/two"; echo old >"$HOME/.old/stale.log"; touch -d yesterday "$HOME/.old/stale.log"
printf '#!/bin/sh\necho 1 >~/one/x.log\necho 2 >~/two/x.log\n' >"$work/files/logs.sh"
echo "{\"app\": \"$work/files/logs.sh\", \"logs\": [\"~/.old/*.log\", \"~/one/*.log\", \"~/two/*.log\"]}" >"$work/app/profiles/local/logs.json"
bench logs -NoUsb -Yes
check 'old logs are skipped and equal names are kept' 'has "Skipped, not from this run" && [[ $(cd "$work"/build/runs/*/logs && echo * && cat *) == $'"'"'2-x.log x.log\n2\n1'"'"' ]]'

export SCREEN_SOCKET="$work/screen"; touch "$SCREEN_SOCKET"
printf '#!/bin/sh\n[ -e ~/second ] && exit 0\ntouch ~/second\nrm "$SCREEN_SOCKET"; sleep 1; touch "$SCREEN_SOCKET"\nexit 1\n' >"$work/files/screen.sh"
bench "$work/files/screen.sh" -NoUsb -Yes
check 'a restarted WSL screen is named and the application starts again' '((code == 0)) && has "Not an application error" && [[ $(result) == *result=PASS*attempts=2* ]]'
bench -Command 'exit 3' -NoUsb -Yes
check 'an ordinary failure is not repeated' '[[ $(result) == *result=FAIL*attempts=1* ]]'

USBIPD_EXIT=1 bench demo -Yes
check 'a refused USB device stops the run' '((code == 1)) && [[ ! -f $(echo "$work"/build/runs/*/app.log) ]]'
check 'only the chosen device is opened, disks are not' '[[ $(bash "$work/app/linux/testbench.sh" nodes 3151:5030 | sort | tr "\n" " ") == "/dev/bus/usb/001/002 /dev/hidraw0 " ]]'

mkdir -p "$work/pack/usr/bin" "$work/pack/usr/share/applications" "$work/pack/DEBIAN"
cp /bin/true "$work/pack/usr/bin/first"; cp /bin/false "$work/pack/usr/bin/second"
printf '[Desktop Entry]\nExec=/usr/bin/first %%U\n' >"$work/pack/usr/share/applications/x.desktop"
printf 'Package: x\nVersion: 1\nArchitecture: all\nMaintainer: x\nDescription: x\n' >"$work/pack/DEBIAN/control"
dpkg-deb -b "$work/pack" "$work/files/x.deb" >/dev/null; tar -czf "$work/files/x.tar.gz" -C "$work/pack" usr
bench "$work/files/x.deb" -NoUsb -Yes; check 'a .deb runs without installation' '((code == 0))'
bench "$work/files/x.tar.gz" -NoUsb -Yes; check 'an archive runs the program of its .desktop file' '((code == 0))'
mkdir -p "$work/project/build"; cp "$work/files/x.tar.gz" "$work/project/build/old-1.tar.gz"; cp "$app" "$work/project/build/new 2.sh"
touch -d yesterday "$work/project/build/old-1.tar.gz"
bench "$work/project" -NoUsb -Yes; check 'a folder with one Linux package runs it' '((code == 0)) && has "Starting old-1"'
cp "$work/files/x.deb" "$work/project/build/"
bench "$work/project" -NoUsb -Yes; check 'several packages in a folder are not guessed' '((code == 1)) && has "2 Linux files"'
echo '{"app": "build/new*.sh", "args": ["from project"]}' >"$work/project/testbench.json"
(cd "$work/files" && bench ../project -NoUsb -Yes; echo "$code" >"$work/code"); code=$(<"$work/code"); text=$(<"$work/text")
check 'testbench.json works with relative paths and patterns' '((code == 0)) && has "hello from project" && has "Starting project"'
(cd "$work/files" && bench ./x.deb -NoUsb -Yes; echo "$code" >"$work/code"); code=$(<"$work/code"); text=$(<"$work/text")
check 'a relative file path starts at the current folder' '((code == 0))'
if command -v rpm2cpio cpio rpmbuild >/dev/null; then
    printf 'Name: x\nVersion: 1\nRelease: 1\nSummary: x\nLicense: MIT\nBuildArch: noarch\n%%description\nx\n%%install\ncp -r %s/pack/usr %%{buildroot}/\n%%files\n/usr/bin/*\n/usr/share/applications/x.desktop\n' "$work" >"$work/x.spec"
    rpmbuild -bb --quiet --define "_topdir $work/rpm" --define '__os_install_post %{nil}' --define '_binaries_in_noarch_packages_terminate_build 0' --define 'debug_package %{nil}' "$work/x.spec" >/dev/null 2>&1
    bench "$work"/rpm/RPMS/noarch/x-1-1.noarch.rpm -NoUsb -Yes; check 'an .rpm runs without installation' '((code == 0))'
fi
if command -v zstd >/dev/null; then
    tar --zstd -cf "$work/files/x.pkg.tar.zst" -C "$work/pack" usr
    bench "$work/files/x.pkg.tar.zst" -NoUsb -Yes; check 'an Arch Linux package runs without installation' '((code == 0))'
fi
printf '#!/bin/sh\ncat /usr/share/wtb-test/data || cat "$(dirname "$0")/../share/wtb-test/data"\n' >"$work/pack/usr/bin/first"; mkdir -p "$work/pack/usr/share/wtb-test"; echo 'package data' >"$work/pack/usr/share/wtb-test/data"
sed -i '/^Description/i Depends: libc6 (>= 2.1), wtb-missing-one | other, wtb-missing-two:any' "$work/pack/DEBIAN/control"
dpkg-deb -b "$work/pack" "$work/files/data.deb" >/dev/null
bench "$work/files/data.deb" -NoUsb -Yes
check 'a .deb names the packages it lacks before asking to install them' 'has "wtb-missing-one wtb-missing-two" && ! has "libc6"'
tar -czf "$work/files/data.tar.gz" -C "$work/pack" usr; bench "$work/files/data.tar.gz" -NoUsb -Yes
check 'a package finds its data in /usr and the system stays clean' '((code == 0)) && has "package data" && [[ ! -e /usr/share/wtb-test ]]'
cp /bin/true "$work/pack/usr/bin/first"
mkdir -p "$work/pack/opt/wtb-test" "$work/pack/usr/lib/wtb-test"; echo 'in opt' >"$work/pack/opt/wtb-test/data"; echo 'in lib' >"$work/pack/usr/lib/wtb-test/data"
printf '#!/bin/sh\ncat /opt/wtb-test/data /usr/lib/wtb-test/data && ls /usr/lib/wtb-mount && id -u\n' >"$work/pack/usr/bin/first"
tar -czf "$work/files/mounts.tar.gz" -C "$work/pack" usr opt
if [[ $(id -u) == 0 ]] && mkdir -p /usr/lib/wtb-mount && mount -t tmpfs tmpfs /usr/lib/wtb-mount; then
    touch /usr/lib/wtb-mount/system-file
    bench "$work/files/mounts.tar.gz" -NoUsb -Yes
    umount /usr/lib/wtb-mount; rmdir /usr/lib/wtb-mount
    check 'a package works when /usr has other mounts inside, as in WSL' '((code == 0)) && has "in opt" && has "in lib" && has system-file && ! has "search paths"'
fi
cp /bin/true "$work/pack/usr/bin/first"
rm "$work/pack/usr/share/applications/x.desktop"; tar -czf "$work/files/y.tar.gz" -C "$work/pack" usr
cp "$work/files/y.tar.gz" "$work/files/second-1.0.tar.gz"
bench "$work/files/second-1.0.tar.gz" -NoUsb -Yes; check 'the program named like the archive is chosen' '((code == 1)) && [[ $(result) == *exit=1* ]]'
bench "$work/files/second-1.0.tar.gz" -Entry usr/bin/first -NoUsb -Yes; check '-Entry chooses another program' '((code == 0))'
bench "$work/files/y.tar.gz" -NoUsb -Yes; check 'an ambiguous archive lists its programs' '((code == 1)) && has "usr/bin/second"'
cp /bin/true "$work/files/arm"
printf '\267' | dd of="$work/files/arm" bs=1 seek=18 conv=notrunc 2>/dev/null
if [[ $(uname -m) == x86_64 ]]; then
    if ! command -v qemu-aarch64-static >/dev/null; then
        # The package server does not answer: a real one would install QEMU here.
        printf '#!/usr/bin/env bash\necho "apt-get $*" >>"$CALLS"\nexit 1\n' >"$work/bin/apt-get"; chmod +x "$work/bin/apt-get"
        bench "$work/files/arm" -NoUsb -Yes
        check 'a file for another processor is explained' '((code == 1)) && has "another processor" && grep -q "install .*qemu-user-static" "$CALLS"'
        rm "$work/bin/apt-get"
    fi
    printf '#!/usr/bin/env bash\necho "QEMU starts ${1##*/}"\n' >"$work/bin/qemu-aarch64-static"; chmod +x "$work/bin/qemu-aarch64-static"
    mkdir -p "$work/arm/usr/bin"; cp "$work/files/arm" "$work/arm/usr/bin/arm-tool"; tar -czf "$work/files/arm.tar.gz" -C "$work/arm" usr
    bench "$work/files/arm" -NoUsb -Yes; check 'QEMU starts a file for another processor' '((code == 0)) && has "QEMU starts arm"'
    bench "$work/files/arm.tar.gz" -NoUsb -Yes; check 'QEMU starts a package for another processor' '((code == 0)) && has "QEMU starts arm-tool"'
    rm "$work/bin/qemu-aarch64-static"
fi

if [[ $(id -u) == 0 ]] && command -v apt-get dpkg-scanpackages >/dev/null; then
    # A package server that answers only to download.ps1, and a Linux that cannot reach it.
    mkdir -p "$work/repo" "$work/net/DEBIAN" "$work/net/usr/share/wtb-net" "$work/apt"
    echo net >"$work/net/usr/share/wtb-net/data"
    printf 'Package: wtb-net\nVersion: 1\nArchitecture: all\nMaintainer: x\nDescription: x\n' >"$work/net/DEBIAN/control"
    dpkg-deb -b "$work/net" "$work/repo/wtb-net.deb" >/dev/null
    (cd "$work/repo" && dpkg-scanpackages . >Packages 2>/dev/null)
    cat >"$work/server.py" <<'SERVER'
import functools, http.server, sys
class Handler(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):
        if self.headers.get('Connection') != 'close': return self.send_error(403)
        super().do_GET()
    def log_message(self, *args): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 3242), functools.partial(Handler, directory=sys.argv[1])).serve_forever()
SERVER
    python3 "$work/server.py" "$work/repo" & repo=$!
    echo 'deb [trusted=yes] http://127.0.0.1:3242 ./' >"$work/apt/sources.list"
    printf 'Dir::Etc::sourcelist "%s/apt/sources.list";\nDir::Etc::sourceparts "-";\nDir::State::lists "%s/lists";\nDir::Cache::archives "%s/archives";\n' "$work" "$work" "$work" >"$work/apt.conf"
    mkdir -p "$work/lists/partial" "$work/archives/partial"
    printf '#!/usr/bin/env bash\n[[ $1 == 4 && $* == *dev/tcp*3242* ]] && exit 124\nexec /usr/bin/timeout "$@"\n' >"$work/bin/timeout"
    chmod +x "$work/bin/timeout"
    export APT_CONFIG="$work/apt.conf" APT_FOLDER="$work/apt"
    # It can be left from a run that was interrupted.
    dpkg -r wtb-net >/dev/null 2>&1
    bench -Command 'cat /usr/share/wtb-net/data' -Packages wtb-net -NoUsb -Yes
    check 'without internet in Linux the packages come through Windows' '((code == 0)) && has "127.0.0.1:3242" && has net'
    dpkg -r wtb-net >/dev/null 2>&1
    kill "$repo"; wait "$repo" 2>/dev/null
    # apt may keep the package it has downloaded and then needs no server.
    rm -f "$work/archives/"*.deb
    started=$SECONDS
    bench "$app" -Packages wtb-net -NoUsb -Yes
    check 'a failed download does not stop the application' '((code == 0)) && has "Trying without them" && ((SECONDS - started < 60))'
    "$pwsh" -NoProfile -File "$work/app/windows/download.ps1" -Owner $$ -PortFile "$work/port" -Servers 127.0.0.1:3240 & loader=$!
    for _ in $(seq 40); do [[ -s $work/port ]] && break; sleep 0.3; done
    text=$(for url in http://127.0.0.1:3240/ http://127.0.0.1:3241/ http://example.com/; do curl -s -o /dev/null -w '%{http_code} ' --noproxy '' -x "http://127.0.0.1:$(<"$work/port")" "$url"; done)
    kill "$loader"
    check 'the download helper serves only the listed servers' '[[ $text == "200 403 403 " ]]'
    rm "$work/bin/timeout"; unset APT_CONFIG APT_FOLDER
fi

bench "$app" "$work/files/x.deb" "$work/files/no-such.deb" -NoUsb -Yes
check 'several files end with a table and one exit code' '((code == 1)) && has "[3/3]" && grep -qx "PASS  it.s an app.sh" <<<"$text" && grep -qx "PASS  x.deb" <<<"$text" && has "FAIL  no-such.deb"'
mkdir "$work/release"; cp "$work/files/x.deb" "$work/files/x.tar.gz" "$work/release/"
bench "$work/release" -All -NoUsb -Yes
check '-All runs every package of a folder' '((code == 0)) && has "[2/2]" && [[ $(ls "$work"/build/runs/*/result.json | wc -l) == 2 ]]'
bench "$app" -Smke 15 -NoUsb -Yes
check 'a mistyped option is reported' '((code == 1)) && has "Unknown option: -Smke"'
bench -Command 'echo "a \"b\" \\"; exit 4' -NoUsb -Yes
check 'result.json has the facts of the run' '[[ $(python3 -c "import json,sys; d=json.load(open(sys.argv[1])); print(d[\"result\"], d[\"exit\"], d[\"usb\"], d[\"app\"])" "$work"/build/runs/*/result.json) == '"'"'FAIL 4 None echo "a \"b\" \\"; exit 4'"'"' ]]'

# A console application gets a terminal and the keyboard.
printf '#!/bin/bash\n[[ -t 0 && -t 1 ]] || exit 7\nread -rp "Name? " name; echo "Hello, $name"\n' >"$work/files/ask.sh"
rm -rf "$work/build"; text=$(python3 - "$pwsh" "$work" <<'ASK'
import os, pty, sys, time
pwsh, work = sys.argv[1:]
pid, terminal = pty.fork()
if pid == 0:
    os.execvp(pwsh, [pwsh, '-NoProfile', '-File', work + '/app/windows/testbench.ps1', work + '/files/ask.sh', '-Terminal', '-NoUsb', '-Yes'])
output, end = b'', time.time() + 60
while time.time() < end:
    try: part = os.read(terminal, 4096)
    except OSError: break
    if not part: break
    output += part
    if b'Name? ' in output and b'Hello' not in output and end: os.write(terminal, b'Denis\r'); output = output.replace(b'Name? ', b'')
print(output.decode(errors='replace'))
ASK
)
check 'a console application can ask questions' 'has "Hello, Denis" && [[ $(result) == *result=PASS* ]] && grep -q "Hello, Denis" "$work"/build/runs/*/app.log && ! grep -q "Script started" "$work"/build/runs/*/app.log'

mkdir -p "$work/build/runs/20260101-000000-old" "$work/build/runs/keep"
"$pwsh" -NoProfile -File "$work/app/windows/testbench.ps1" -Clean -Yes >"$work/text" 2>&1; code=$?; text=$(<"$work/text")
check '-Clean deletes old runs and copies, nothing else' '((code == 0)) && has "Deleted." && [[ $(ls "$work/build/runs") == keep && ! -e $HOME/.cache/wsl-testbench ]]'

mkdir -p "$work/bare/usr/bin" "$work/tools"
printf '#!/usr/bin/env bash\necho "	libgtk-3.so.0 => not found"; echo "	libXtst.so.6 => not found"; echo "	libunknown.so.1 => not found"\n' >"$work/tools/ldd"
printf '#!/usr/bin/env bash\n[[ $2 == libgtk-3-0t64 || $2 == libxtst6 ]] && echo "  Candidate: 1" || echo "  Candidate: (none)"\n' >"$work/tools/apt-cache"
printf '#!/usr/bin/env bash\nexit 1\n' >"$work/tools/dpkg-query"
chmod +x "$work/tools/"*; cp /bin/true "$work/bare/usr/bin/bare"; tar -czf "$work/files/bare.tar.gz" -C "$work/bare" usr
echo "app='$work/files/bare.tar.gz'" >"$work/job.sh"
text=$(PATH="$work/tools:$PATH" bash "$work/app/linux/testbench.sh" libraries "$work/job.sh")
check 'missing libraries of an archive become package names' '[[ $text == "libgtk-3-0t64 libxtst6 " ]]'

printf '[wsl2]\nmemory=4GB\nguiApplications=false\n\n[experimental]\nguiApplications=keep\n' >"$work/home/.wslconfig"
bench "$app" -NoUsb -Yes
check '.wslconfig changes one line and is backed up' '[[ $(cat "$work/home/.wslconfig") == $'"'"'[wsl2]\nguiApplications=true\nmemory=4GB\n\n[experimental]\nguiApplications=keep'"'"' ]] && grep -q "guiApplications=false" "$work"/home/.wslconfig.*.bak'

echo '{"app": "x", "ussb": []}' >"$work/app/profiles/local/typo.json"
bench typo -Yes; check 'a typo in a profile is reported' '((code == 1)) && has "ussb"'
bench nothing -Yes; check 'an unknown profile is reported' '((code == 1)) && has "nothing"'

# --- 0.0.3
bench "$app" -NoUsb -Yes -Expect hello -ExitCode 0 -Variables 'A=1;B=2 3' -WorkFolder /usr -Arguments "x 'y z'"
check 'options reach the application' '((code == 0)) && grep -q "^env=(.A=1. .B=2 3.)" "$work"/build/runs/*/job.sh && grep -q "^args=(.x. .y z.)" "$work"/build/runs/*/job.sh && grep -q "^workdir=./usr." "$work"/build/runs/*/job.sh'
bench -Command 'echo $HOME; echo $A; pwd; echo $LANG' -NoUsb -Yes -CleanHome -Variables 'A=b c' -WorkFolder /usr
check 'variables, folder and an empty home folder' '((code == 0)) && has "wsl-testbench/command/home" && has "b c" && grep -qx /usr <<<"$text"'
bench -Command 'exit 3' -NoUsb -Yes -ExitCode 3; check 'another exit code can mean success' '((code == 0))'
bench -Command 'echo x' -NoUsb -Yes -Expect missing; check 'a missing text is a failure' '((code == 1)) && has "expected text is missing: missing"'
bench -Command 'sleep 61' -NoUsb -Yes -Timeout 1; check 'a run that does not end is a failure' '((code == 1)) && has "still running after 1 s"'
bench -Command 'cat /proc/net/dev | wc -l; ls /mnt' -NoUsb -Yes -NoNetwork -NoDrives; check 'an application without a network sees only its own' '((code == 0)) && grep -qx 3 <<<"$text"'
bench -Command 'kill -SEGV $$' -NoUsb -Yes; check 'a crash is explained' '((code == 1)) && has "segmentation fault" && ! has "run.sh: line"'
bench -Command 'python3 -c "import time; a = bytearray(60000000); time.sleep(3)"' -NoUsb -Yes
check 'memory is measured' '(($(python3 -c "import json,sys; print(json.load(open(sys.argv[1]))[\"memoryMb\"])" "$work"/build/runs/*/result.json) >= 60))'
sum=$(sha256sum "$app" | cut -d' ' -f1)
bench "$app" -NoUsb -Yes -Sha256 "$sum"; check 'the right checksum starts the file' '((code == 0)) && grep -q "$sum" "$work"/build/runs/*/result.json'
bench "$app" -NoUsb -Yes -Sha256 "${sum/[0-9]/x}"; check 'a wrong checksum stops the run' '((code == 1)) && has "$sum" && [[ -z $(result) ]]'
bench "$app" -NoUsb -Yes -Repeat 2 -Distro Ubuntu,Debian
check 'repeats and distributions make one table' '((code == 0)) && has "[4/4]" && has "Debian, #2" && grep -q -- "-d Debian" "$CALLS" && ls "$work"/build/runs/*-report/index.html >/dev/null && python3 -c "import sys, xml.dom.minidom as x; assert x.parse(sys.argv[1]).documentElement.getAttribute(\"tests\") == \"4\"" "$work"/build/runs/*-report/junit.xml'
"$pwsh" -NoProfile -File "$work/app/windows/testbench.ps1" "$app" -NoUsb -Yes >"$work/text" 2>&1; text=$(<"$work/text")
check 'the last run is named' 'has "Last time: PASS"'
"$pwsh" -NoProfile -File "$work/app/windows/testbench.ps1" -Runs >"$work/text" 2>&1; code=$?; text=$(<"$work/text")
check '-Runs lists the runs and writes a page' '((code == 0)) && (($(grep -c ^PASS <<<"$text") == 5)) && [[ -f $work/build/runs/index.html ]]'
USERNAME=hello "$pwsh" -NoProfile -File "$work/app/windows/testbench.ps1" -Report -Yes >"$work/text" 2>&1; code=$?
mkdir "$work/zip"; python3 -m zipfile -e "$work"/build/report-*.zip "$work/zip"
check '-Report replaces the user name' '((code == 0)) && grep -qx "user" <(tr -d " " <"$work/zip/app.log") && [[ -f $work/zip/result.json ]]'

mkdir -p "$work/checks/build"; cp "$app" "$work/checks/build/tool 1.2.sh"
cat >"$work/checks/testbench.json" <<'JSON'
{"app": "build/tool*.sh", "env": {"X": "1"}, "checks": [
 {"name": "good", "args": ["one"], "expect": "hello one"}, {"name": "bad", "args": ["two"], "expect": "hello one"}]}
JSON
bench "$work/checks" -NoUsb -Yes; check 'checks of a project run one after another' '((code == 1)) && has "PASS  checks, good" && has "FAIL  checks, bad" && [[ $(grep -c "brings its own" <<<"$text") == 1 ]]'
bench "$work/checks" -Only good -NoUsb -Yes; check '-Only runs one check' '((code == 0)) && has "hello one"'
text=$(python3 - "$root" 2>&1 <<'PY'
import json, re, sys
keys = set(json.load(open(sys.argv[1] + '/app/profiles/testbench.schema.json'))['properties']) - {'$schema', 'checks', 'sha256'}
job = open(sys.argv[1] + '/app/windows/job.ps1', encoding='utf-8-sig').read().split('function Write-Job')[1]
sys.exit(' '.join(sorted(keys - set(re.findall(r"'(\w+)'", job)) - {'smoke', 'timeout'})) or 0)
PY
); code=$?
check 'the schema and the keys of the job agree' '((code == 0))'
mkdir -p "$work/fresh/out"; cp "$work/files/x.deb" "$work/fresh/out/tool_1.4.2_amd64.deb"
bench -New "$work/fresh"; check '-New writes settings with a pattern' '((code == 0)) && [[ $(python3 -c "import json,sys; print(json.load(open(sys.argv[1]))[\"app\"])" "$work/fresh/testbench.json") == "out/tool_*_amd64.deb" ]]'
bench "$work/fresh" -NoUsb -Yes -Smoke 0; check 'settings from -New start' '((code == 0))'
bench -New "$work/fresh"; check '-New does not replace settings' '((code == 1)) && has "already exists"'

python3 -m http.server 3243 --bind 127.0.0.1 --directory "$work/files" >/dev/null 2>&1 & web=$!
echo '{"tag_name": "v9.0.1"}' >"$work/files/latest.json"; sleep 1
bench 'http://127.0.0.1:3243/x.deb' -NoUsb -Yes; check 'a link is downloaded and started' '((code == 0)) && has "Download x.deb" || ((code == 0)) && [[ -f $work/build/downloads/x.deb ]]'
WSL_TESTBENCH_API=http://127.0.0.1:3243/latest.json bench -Update; check 'a new version is named' '((code == 0)) && has "9.0.1"'
kill "$web"

bench -Version; check '-Version' 'has "WSL Testbench $(<"$root/app/VERSION")"'
bench -Help; check '-Help shows every option' '((code == 0)) && python3 - "$root" "$work/text" <<<"
import re, sys
options = set(re.findall(r\"\\\$(\w+)\", open(sys.argv[1] + \"/app/windows/testbench.ps1\", encoding=\"utf-8-sig\").read().split(\"param(\")[1].split(\"\\n)\")[0])) - {\"App\", \"true\"}
shown = open(sys.argv[2]).read()
missing = [o for o in options if \"-\" + o not in shown]
sys.exit(\" \".join(missing) or 0)"'
bench -ListDistros; check '-ListDistros' '((code == 0)) && has "* Ubuntu  WSL 2"'
bench -ListUsb; check '-ListUsb' '((code == 0)) && has "3151:5030"'
bench -Check; check '-Check names what to fix' 'has "glibc" && has "usbipd" && grep -Eq "^(WARN|FAIL) .*(sound|graphics)" <<<"$text"'
cat >"$work/app/profiles/local/two.json" <<JSON
{"app": "$app", "usb": ["3151:5030", "0414:a00b"]}
JSON
bench two -Yes; check 'two USB devices go to Linux and come back' '((code == 0)) && grep -q "attach --wsl --busid 4-8" "$CALLS" && grep -q "attach --wsl --busid 7-2" "$CALLS" && [[ $(grep -c "usbipd detach" "$CALLS") -ge 2 ]]'
bench two -Yes -KeepUsb; check '-KeepUsb leaves them in Linux' '((code == 0)) && has "stay in Linux" && ! grep -q "usbipd detach" "$CALLS"'
bench "$app" -Usb 7-2 -Yes -Reattach; check '-Reattach leaves the work to usbipd' '((code == 0)) && grep -q -- "--busid 7-2 --auto-attach" "$CALLS" && grep -q "testbench.sh follow" "$CALLS" && grep -q "detach --busid 7-2" "$CALLS"'
printf '1\n\n' | "$pwsh" -NoProfile -File "$work/app/windows/testbench.ps1" -NoUsb >"$work/text" 2>&1; text=$(<"$work/text")
check 'the menu offers the last applications' 'has "an app.sh"'

chmod 4755 "$work/pack/usr/bin/second"; dpkg-deb -b "$work/pack" "$work/files/bad.deb" >/dev/null; chmod 755 "$work/pack/usr/bin/second"
bench "$work/files/bad.deb" -Inspect -Entry usr/bin/first; check '-Inspect finds problems and starts nothing' '((code == 1)) && has "setuid" && has "No licence" && ! has "Starting" && [[ -f $(echo "$work"/build/runs/*/inspect.txt) ]]'
if [[ $(id -u) == 0 ]]; then
    mkdir -p "$work/trial/DEBIAN" "$work/trial/usr/share/wtb-trial"; echo 1 >"$work/trial/usr/share/wtb-trial/data"
    printf 'Package: wtb-trial\nVersion: 1\nArchitecture: all\nMaintainer: x\nDescription: x\n' >"$work/trial/DEBIAN/control"
    dpkg-deb -b "$work/trial" "$work/files/trial1.deb" >/dev/null
    sed -i 's/Version: 1/Version: 2/' "$work/trial/DEBIAN/control"; printf '#!/bin/sh\necho x >/usr/share/wtb-left\n' >"$work/trial/DEBIAN/postinst"; chmod 755 "$work/trial/DEBIAN/postinst"
    dpkg-deb -b "$work/trial" "$work/files/trial2.deb" >/dev/null
    bench "$work/files/trial2.deb" -InstallTest -Previous "$work/files/trial1.deb"
    check '-InstallTest tries an update and finds what is left' '((code == 0)) && has "OK    install 1" && has "OK    install 2" && has "/usr/share/wtb-left" && [[ ! -e /usr/share/wtb-left ]] && ! dpkg -s wtb-trial >/dev/null 2>&1'
fi
if command -v Xvfb xwininfo import >/dev/null && command -v xmessage >/dev/null; then
    Xvfb :87 -screen 0 800x600x24 >/dev/null 2>&1 & screen=$!; sleep 1
    DISPLAY=:87 bench -Command 'xmessage -geometry 300x200 hello' -NoUsb -Yes -Smoke 5 -Picture
    check '-Picture saves the window' '((code == 0)) && [[ -s $(echo "$work"/build/runs/*/window-first.png) ]] && has "Window: after"'
    DISPLAY=:87 "$pwsh" -NoProfile -File "$work/app/windows/testbench.ps1" -Command 'xmessage -geometry 300x200 other' -NoUsb -Yes -Smoke 5 -Picture >"$work/text" 2>&1; text=$(<"$work/text"); kill "$screen"
    check 'pictures of two runs are compared' '[[ $text =~ Picture:\ [0-9.]+%\ differs ]] && ! has "Picture: 0% differs"'
fi

# Other distributions: stand-ins for their package managers.
mkdir "$work/fedora"; for tool in dnf rpm pacman; do printf '#!/usr/bin/env bash\necho "%s $*" >>"$CALLS"\n[[ "$*" == *whatprovides* || "$*" == "-Q "* ]] && exit 1\nexit 0\n' "$tool" >"$work/fedora/$tool"; done; chmod +x "$work/fedora/"*
: >"$CALLS"
text=$(PATH="$work/fedora:$PATH"; say() { printf '%s\n' "$*"; }; . "$work/app/linux/system.sh"; manager() { echo dnf; }; library_package libgtk-3.so.0; packages=(); need_tool wtb-none xz-utils; echo "${packages[*]}"; missing=('libgtk-3.so.0()(64bit)'); install_missing)
check 'Fedora gets its own package names' 'has "libgtk-3.so.0()(64bit)" && grep -qx xz <<<"$text" && grep -q "dnf install -y .*libgtk-3.so.0()(64bit)" "$CALLS"'

printf '#!/bin/sh\nsleep 71\n' >"$work/files/long.sh"
echo "{\"app\": \"$work/files/long.sh\", \"usb\": [\"3151:5030\"]}" >"$work/app/profiles/local/long.json"
rm -rf "$work/build"; : >"$CALLS"
"$pwsh" -NoProfile -File "$work/app/windows/testbench.ps1" long -Yes >/dev/null 2>&1 & window=$!
for _ in $(seq 60); do pgrep -f '^sleep 71' >/dev/null && break; sleep 0.5; done
kill -9 "$(pgrep -f "^[^ ]*pwsh[^ ]* .*testbench.ps1 long" | head -1)" 2>/dev/null; wait "$window" 2>/dev/null
for _ in $(seq 40); do pgrep -f '^sleep 71' >/dev/null || break; sleep 0.5; done; sleep 1
text=$(cat "$CALLS")
check 'closing the window returns the device and ends the application' '! pgrep -f "^sleep 71" >/dev/null && grep -q "usbipd detach --busid 7-2" "$CALLS"'
echo "$passed passed, $failed failed"
exit $((failed > 0))
