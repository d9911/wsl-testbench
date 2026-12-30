# Linux packages that an application needs. Loaded by testbench.sh.
# The job variables come from load_job in testbench.sh.
# shellcheck shell=bash disable=SC2034,SC2154

# Tools that unpack the chosen file and are not part of a small distribution.
tools() {
    local tool
    case ${app,,} in
        *.deb) need_tool dpkg-deb dpkg ;;
        *.rpm) for tool in rpm2cpio cpio; do need_tool "$tool" "$tool"; done ;;
        *.zip) need_tool unzip unzip ;;
        *.zst) need_tool zstd zstd ;;
        *.xz | *.txz) need_tool xz xz-utils ;;
    esac
}

# Sets "missing" to the listed packages that are not installed.
find_missing() {
    local package
    missing=()
    [[ -n $command ]] || tools
    for package in ${packages[@]+"${packages[@]}"}; do
        [[ $package =~ ^[A-Za-z0-9][A-Za-z0-9+._-]+(\(\)\(64bit\))?$ ]] || { say "Bad package name: $package" >&2; return 1; }
        is_installed "$package" || missing+=("$package")
    done
}

offline() {
    local missing server servers=()
    [[ $(manager) == apt ]] || return 0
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

prepare() {
    local module missing
    find_missing || return 1
    if ((${#missing[@]})); then
        [[ -z $offline ]] && install_missing || say "Not installed: ${missing[*]}. Trying without them."
    fi
    [[ -n $language && $language == *.* ]] && command -v localedef >/dev/null && ! locale -a 2>/dev/null | grep -qix "${language/UTF-8/utf8}" &&
        { localedef -i "${language%%.*}" -f "${language#*.}" "$language" || say "Linux does not know the language $language."; }
    [[ -n $usb ]] && modules+=(vhci-hcd)
    for module in ${modules[@]+"${modules[@]}"}; do
        [[ $module =~ ^[A-Za-z0-9_-]+$ ]] || { say "Bad module name: $module"; return 1; }
        modprobe "$module" 2>/dev/null || say "Kernel module is not available: $module"
    done
    return 0
}

# Debian package names that a .deb asks for and this system does not have.
missing_depends() {
    local item
    while read -r item; do
        item=${item%%[ (:|]*}
        [[ -z $item ]] || is_installed "$item" || say "$item"
    done < <(dpkg-deb -f "$1" Pre-Depends Depends 2>/dev/null | sed 's/^[A-Za-z-]*: //' | tr ',' '\n')
}

# Packages with the libraries that the chosen file lacks. On Debian and Ubuntu a
# .deb names its packages itself, see needs().
libraries() {
    local copy program root=$folder/unpacked files=() file library
    [[ -z $command && ( ${app,,} != *.deb || $(manager) != apt ) ]] || return 0
    mkdir -p "$folder"
    take_copy >/dev/null || return 0
    if is_archive "$copy"; then
        unpack >/dev/null 2>&1 || return 0
        files=("$root/$program")
        # A start script says nothing about libraries, the programs next to it do.
        is_elf "${files[0]}" || mapfile -t files < <(programs "$root")
    elif [[ ${copy,,} == *.appimage ]]; then
        chmod u+x "$copy"
        clear_root
        mkdir "$root" && (cd "$root" && timeout 120 "$copy" --appimage-extract >/dev/null 2>&1) || return 0
        mapfile -t files < <(programs "$root")
    else
        files=("$copy")
    fi
    for file in ${files[@]+"${files[@]}"}; do
        is_elf "$file" && LC_ALL=C ldd "$file" 2>/dev/null | awk '/not found/ && $1 ~ /\.so/ {print $1}'
    done | sort -u | while IFS= read -r library; do
        # Many packages bring libraries of their own.
        [[ -d $root && -n $(find "$root" -name "$library" -print -quit) ]] || library_package "$library"
    done | sort -u | while IFS= read -r library; do
        is_installed "$library" || say "$library"
    done | tr '\n' ' '
}

# Packages for the options of the run, and what a .deb itself asks for.
needs() {
    local emulator package
    packages=()
    if [[ -n $picture ]]; then need_tool xwininfo x11-utils; need_tool import imagemagick; fi
    [[ -n $language && $language != C* && $(manager) == apt ]] && packages+=(locales)
    if [[ -z $command ]]; then
        emulator=$(emulator_for "$(local_path "$app")")
        [[ -z $emulator ]] || need_tool "$emulator" qemu-user-static
        [[ ${app,,} != *.deb || $(manager) != apt ]] || mapfile -t -O "${#packages[@]}" packages < <(missing_depends "$(local_path "$app")")
    fi
    for package in ${packages[@]+"${packages[@]}"}; do is_installed "$package" || say "$package"; done | tr '\n' ' '
}
