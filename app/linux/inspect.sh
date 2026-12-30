# A look into a package without starting it. Loaded by testbench.sh.
# The job variables come from load_job in testbench.sh.
# shellcheck shell=bash disable=SC2034,SC2154

inspect() {
    local copy program='' root=$folder/unpacked warnings=0 file count
    mkdir -p "$folder"
    [[ -n $app ]] || { say 'Name a file to look into.'; return 1; }
    take_copy || return 1
    {
        read -r count file <"$folder/file"
        info "File: ${copy##*/}, $((count / 1024)) KB"
        info "SHA-256: $file"
        if is_archive "$copy"; then
            describe_package
            unpack >/dev/null || warn 'No program was found, or there are several: choose one with -Entry'
        elif [[ ${copy,,} == *.appimage ]]; then
            chmod u+x "$copy"
            clear_root
            mkdir "$root" && (cd "$root" && timeout 120 "$copy" --appimage-extract >/dev/null 2>&1) || warn 'The AppImage does not unpack'
            mv "$root/squashfs-root"/* "$root/" 2>/dev/null
            grep -qa 'libfuse\.so\.2' < <(head -c 1000000 "$copy") && warn 'The AppImage needs libfuse2, which new distributions do not have'
        else
            clear_root
            mkdir "$root" && cp "$copy" "$root/"
            program=${copy##*/}
        fi
        [[ -n $program ]] && info "Program: $program"
        inspect_desktop
        inspect_files
        inspect_programs
        say "Warnings: $warnings"
    } > >(tee "$out/inspect.txt")
    wait $! 2>/dev/null
    warnings=$(sed -n 's/^Warnings: //p' "$out/inspect.txt")
    ((warnings == 0))
}

info() { say "      $1"; }
warn() { say "WARN  $1"; warnings=$((warnings + 1)); }

describe_package() {
    local line
    info "Installed size: $(case ${copy,,} in
        *.deb) dpkg-deb -f "$copy" Installed-Size ;;
        *.rpm) command -v rpm >/dev/null && rpm -qp --qf '%{SIZE}' "$copy" 2>/dev/null | awk '{ print int($1 / 1024) }' ;;
        *.pkg.tar.*) tar -xOf "$copy" .PKGINFO 2>/dev/null | awk '/^size/ { print int($3 / 1024) }' ;;
    esac) KB"
    case ${copy,,} in
        *.deb)
            while IFS= read -r line; do info "$line"; done < <(dpkg-deb -f "$copy" Package Version Architecture Maintainer Depends Recommends)
            [[ -n $(dpkg-deb -f "$copy" Description) ]] || warn 'No description'
            [[ -n $(dpkg-deb -f "$copy" Homepage) ]] || info 'No homepage'
            line=$(dpkg-deb --ctrl-tarfile "$copy" | tar -t | grep -E '(pre|post)(inst|rm)$' | sed 's|^\./||' | tr '\n' ' ')
            [[ -z $line ]] || info "Scripts that run as root during installation: $line"
            ;;
        *.rpm)
            command -v rpm >/dev/null || return 0
            while IFS= read -r line; do info "$line"; done < <(rpm -qp --qf 'Package: %{NAME}\nVersion: %{VERSION}-%{RELEASE}\nArchitecture: %{ARCH}\nLicence: %{LICENSE}\n' "$copy" 2>/dev/null)
            [[ -z $(rpm -qp --scripts "$copy" 2>/dev/null) ]] || info 'Has scripts that run as root during installation'
            ;;
        *.pkg.tar.*)
            while IFS= read -r line; do info "$line"; done < <(tar -xOf "$copy" .PKGINFO 2>/dev/null | grep -E '^(pkgname|pkgver|arch|license|depend) ')
            ;;
    esac
}

inspect_desktop() {
    local file key value icon
    file=$(desktop_file "$root")
    [[ -n $file ]] || { info 'No .desktop file: the program will not be in the menu'; return; }
    info "Menu entry: ${file#"$root/"}"
    for key in Name Exec Icon Categories; do
        value=$(sed -n "s/^$key=//p" "$file" | head -1)
        [[ -n $value ]] || warn "The .desktop file has no $key"
    done
    value=$(sed -n 's/^Exec=//p' "$file" | head -1 | awk '{ print $1 }' | tr -d '"')
    [[ -z $value || -n $(find "$root" \( -type f -o -type l \) -name "${value##*/}" -print -quit) ]] || warn "The .desktop file starts $value, which is not in the package"
    icon=$(sed -n 's/^Icon=//p' "$file" | head -1)
    [[ -z $icon || -n $(find "$root" \( -type f -o -type l \) -name "$(basename "$icon")*" ! -name '*.desktop' -path '*[iI]con*' -print -quit) ||
        -n $(find "$root" -maxdepth 1 -name "$icon.*" ! -name '*.desktop' -print -quit) ]] || warn "The icon $icon is not in the package"
    if command -v desktop-file-validate >/dev/null; then
        while IFS= read -r value; do warn "${value#"$file: "}"; done < <(desktop-file-validate "$file" 2>/dev/null | grep error)
    fi
}

inspect_files() {
    local file
    info "Files: $(find "$root" -type f | wc -l)"
    [[ -n $(find "$root" -type f \( -iname 'licen[sc]e*' -o -iname 'copying*' -o -iname copyright \) -print -quit) ]] || warn 'No licence text'
    while IFS= read -r file; do warn "Runs with the rights of its owner (setuid): $file"; done < <(find "$root" -type f -perm /6000 -printf '%P\n')
    while IFS= read -r file; do warn "Everybody can change it: $file"; done < <(find "$root" -type f -perm -o+w -printf '%P\n' | head -5)
    while IFS= read -r file; do warn "The link leads nowhere: $file"; done < <(find "$root" -type l -printf '%P\t%l\n' | while IFS=$'\t' read -r file target; do
        if [[ $target == /* ]]; then [[ -e $root$target || -e $target ]] || say "$file"; else [[ -e $root/$file ]] || say "$file"; fi
    done | head -5)
    case ${copy,,} in
        *.deb | *.rpm | *.pkg.tar.*)
            while IFS= read -r file; do warn "An unusual place for a package: /$file"; done < <(find "$root" -mindepth 1 -maxdepth 1 -printf '%P\n' | grep -vxE 'usr|opt|etc|lib|lib64|bin|sbin|var|\..*')
            [[ ! -d $root/usr/local || -z $(find "$root/usr/local" -type f -print -quit) ]] || warn 'Files in /usr/local, which belongs to the administrator'
            ;;
    esac
}

inspect_programs() {
    local file newest='' own list=''
    while IFS= read -r file; do
        is_elf "$file" || continue
        note_glibc "$file"
        newest=$(printf '%s\n%s\n' "$newest" "$glibc" | sort -V | tail -1)
        [[ -z $(emulator_for "$file") ]] || warn "Built for another processor: ${file#"$root/"}"
        list+=$(LC_ALL=C ldd "$file" 2>/dev/null | awk '/not found/ && $1 ~ /\.so/ { print $1 }')$'\n'
    done < <(find "$root" -type f \( -perm -u+x -o -name '*.so*' \) | head -200)
    if [[ -n $newest ]]; then
        info "Needs glibc $newest: $(newer_systems "$newest")"
        own=$(getconf GNU_LIBC_VERSION 2>/dev/null | cut -d' ' -f2)
        [[ -z $own || $(printf '%s\n%s\n' "$newest" "$own" | sort -V | tail -1) == "$own" ]] || warn "This Linux has glibc $own, the program does not start here"
    fi
    while IFS= read -r file; do
        [[ -z $file || -n $(find "$root" -name "$file" -print -quit) ]] || info "Not in this Linux: $file"
    done < <(sort -u <<<"$list")
}

# Which distributions have this version of the C library or a newer one.
newer_systems() {
    local system version list=''
    while read -r version system; do
        [[ $(printf '%s\n%s\n' "$1" "$version" | sort -V | tail -1) == "$version" ]] && list+="${list:+, }$system"
    done <<'SYSTEMS'
2.31 Ubuntu 20.04
2.35 Ubuntu 22.04
2.36 Debian 12
2.39 Ubuntu 24.04
2.41 Debian 13
SYSTEMS
    say "${list:-newer than Debian 13}${list:+ and later}"
}
