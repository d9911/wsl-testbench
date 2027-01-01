# Turns the chosen file into a command line, "start". Loaded by testbench.sh.
# The job variables come from load_job in testbench.sh.
# shellcheck shell=bash disable=SC2034,SC2154

is_elf() { [[ $(head -c 4 "$1" 2>/dev/null | od -An -tx1 | tr -d ' \n') == 7f454c46 ]]; }

check_elf() {
    is_elf "$1" || return 0
    local machine
    machine=$(od -An -tu2 -j18 -N2 "$1" | tr -d ' ')
    case $machine:$(uname -m) in
        62:x86_64 | 183:aarch64) ;;
        62:* | 183:*)
            [[ -n $(emulator_for "$1") ]] && command -v "$(emulator_for "$1")" >/dev/null && { say 'Another processor: starting through QEMU.'; return 0; }
            say "This file is built for another processor ($(uname -m) is needed)."
            return 1
            ;;
    esac
    note_glibc "$1"
    ldd "$1" 2>/dev/null | awk '/not found/ {print "Missing library: " $1}'
    return 0
}

# QEMU can start programs for another processor, slowly and only when they bring
# all libraries: Go, Rust with musl and other static programs.
emulator_for() {
    is_elf "$1" || return 0
    case $(od -An -tu2 -j18 -N2 "$1" | tr -d ' '):$(uname -m) in
        183:x86_64) say qemu-aarch64-static ;;
        62:aarch64) say qemu-x86_64-static ;;
    esac
}

# Sets "glibc" to the newest version of the C library that a program asks for.
note_glibc() {
    glibc=$(grep -aoE 'GLIBC_2\.[0-9]+' "$1" | sort -Vu | tail -1)
    glibc=${glibc#GLIBC_}
}

programs() { find "$1" -type f -perm -u+x ! -name '*.so*' | sort | head -20; }

# A Windows path as Linux sees it.
local_path() {
    if [[ $1 =~ ^[A-Za-z]:[\\/] || $1 == \\\\* ]]; then wslpath -u "$1"; else say "$1"; fi
}

desktop_file() {
    local file
    file=$(find "$1" -name '*.desktop' -type f -path '*applications*' | sort | head -1)
    [[ -n $file ]] || file=$(find "$1" -name '*.desktop' -type f | sort | head -1)
    say "$file"
}

# The program inside a package: "entry", the one from the .desktop file, the one
# named like the file, or the only executable. Prints a path relative to the root.
find_entry() {
    local root=$1 file program best='' found=()
    if [[ -n $entry ]]; then
        [[ $entry != *..* && -f $root/${entry#/} ]] && { say "${entry#/}"; return; }
        return 1
    fi
    file=$(desktop_file "$root")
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

# Starts a program with the package laid over the system folders. Only this program
# sees them there: nothing is installed. Without such a view it gets search paths.
start_unpacked() {
    local root=$1 program=$2 path libs='' schemas=$1.schemas emulator
    local -a layers=() view
    for path in usr opt etc; do [[ -d $root/$path && -d /$path ]] && layers+=("$path"); done
    if [[ -d $root/usr/share/glib-2.0/schemas ]] && command -v glib-compile-schemas >/dev/null; then
        mkdir -p "$schemas" && glib-compile-schemas --targetdir="$schemas" "$root/usr/share/glib-2.0/schemas" 2>/dev/null &&
            export GSETTINGS_SCHEMA_DIR=$schemas
    fi
    emulator=$(emulator_for "$root/$program")
    mkdir -p "$root.view"
    view=(unshare --user --map-root-user --mount bash "$here/overlay.sh"
        "$root" "$root.view" "$(id -u)" "$(id -g)" "${layers[*]}")
    if [[ $program =~ ^(usr|opt|etc)/ && $root != *[:,\\]* ]] && "${view[@]}" true; then
        start=("${view[@]}" ${emulator:+"$emulator"} "/$program")
        return
    fi
    # A plain archive has nothing for the system folders, so there is nothing to explain.
    [[ $program =~ ^(usr|opt|etc)/ ]] && say 'The package cannot be shown in the system folders here. Using search paths instead.'
    for path in usr/lib usr/lib64 "usr/lib/$(uname -m)-linux-gnu" lib lib64; do
        [[ -d $root/$path ]] && libs+=$root/$path:
    done
    export LD_LIBRARY_PATH=$libs${LD_LIBRARY_PATH:-}
    export PATH=$root/usr/bin:$PATH
    export XDG_DATA_DIRS=$root/usr/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}
    start=(${emulator:+"$emulator"} "$root/$program")
}

# FUSE lets an AppImage run as it is. Older ones also need libfuse2, which current
# distributions no longer have.
can_mount() {
    [[ -r /dev/fuse && -w /dev/fuse ]] || return 1
    command -v fusermount3 >/dev/null || command -v fusermount >/dev/null || return 1
    ! head -c 1000000 "$1" | grep -qa 'libfuse\.so\.2' || PATH=$PATH:/sbin ldconfig -p | grep -q 'libfuse\.so\.2'
}

# Sets "copy" to a copy of the chosen file on the Linux disk.
take_copy() {
    local source
    source=$(local_path "$app")
    [[ -f $source ]] || { say "File not found: $app"; return 1; }
    copy=$folder/${source##*/}
    cmp -s "$source" "$copy" || cp "$source" "$copy" || return 1
    say "$(stat -c %s "$copy") $(sha256sum "$copy" | cut -d' ' -f1)" >"$folder/file"
}

is_archive() { [[ ${1,,} =~ \.(tar(\.[a-z0-9]+)?|tgz|txz|zip|deb|rpm)$ ]]; }

# Unpacks "copy" into "root" and sets "program". The step that looks for missing
# libraries runs first and leaves the files for the start of the same run.
unpack() {
    if [[ ! -d $root || $(cat "$folder/unpacked.for" 2>/dev/null) != "$out ${copy##*/}" ]]; then
        clear_root
        mkdir "$root"
        case ${copy,,} in
            *.deb) dpkg-deb -x "$copy" "$root" ;;
            *.rpm) (cd "$root" && rpm2cpio "$copy" | cpio -idm --quiet --no-absolute-filenames) ;;
            *.zip) unzip -q "$copy" -d "$root" ;;
            *) tar -xf "$copy" -C "$root" ;;
        esac || { say "Could not unpack ${copy##*/}"; return 1; }
        say "$out ${copy##*/}" >"$folder/unpacked.for"
    fi
    program=$(find_entry "$root" "${copy##*/}") || {
        say 'Several programs or none inside. Choose one with -Entry:'
        find "$root" -type f -perm -u+x ! -name '*.so*' -printf '  %P\n' | sort | head -20
        return 1
    }
}

clear_root() {
    rm -f "$folder/unpacked.for"
    if [[ -d $root ]]; then chmod -R u+w "$root" && rm -rf "$root"; fi
}

# Sets "start" to the command line. Files run from the Linux disk: it is faster
# than a Windows drive and keeps the original untouched.
stage() {
    local copy program root=$folder/unpacked
    if [[ -n $command ]]; then start=(bash -c "$command"); return; fi
    take_copy || return 1
    if is_archive "$copy"; then
        unpack || return 1
        chmod u+x "$root/$program"
        check_elf "$root/$program" || return 1
        [[ -z $entry ]] && grep -qsi '^Terminal=true' "$(desktop_file "$root")" && terminal=1
        start_unpacked "$root" "$program"
        return
    fi
    clear_root
    case ${copy,,} in
        *.exe | *.msi | *.dmg | *.apk | *.flatpak | *.snap) say "This file type cannot run here: ${copy##*/}"; return 1 ;;
    esac
    chmod u+x "$copy" || return 1
    check_elf "$copy" || return 1
    start=("$copy")
    [[ -z $(emulator_for "$copy") ]] || start=("$(emulator_for "$copy")" "$copy")
    if [[ ${copy,,} == *.appimage ]] && ! can_mount "$copy"; then
        say 'No FUSE for this AppImage, unpacking it.'
        mkdir "$root" && (cd "$root" && "$copy" --appimage-extract >/dev/null 2>&1) && [[ -x $root/squashfs-root/AppRun ]] ||
            { say 'Could not unpack this AppImage.'; return 1; }
        export APPIMAGE=$copy APPDIR=$root/squashfs-root
        start=("$root/squashfs-root/AppRun")
    fi
}
