# Linux packages that an application needs. Loaded by testbench.sh.
# The job variables come from load_job in testbench.sh.
# shellcheck shell=bash disable=SC2034,SC2154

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
