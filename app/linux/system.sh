# The package manager of this distribution. Loaded by testbench.sh.
# The job variables come from load_job in testbench.sh.
# shellcheck shell=bash disable=SC2034,SC2154

manager() {
    local tool
    for tool in apt-get dnf zypper pacman apk; do
        command -v "$tool" >/dev/null && { say "${tool%-get}"; return; }
    done
}

distribution() {
    # shellcheck disable=SC1090,SC1091
    (. "${OS_RELEASE:-/etc/os-release}" 2>/dev/null && say "${PRETTY_NAME:-Linux}")
}

is_installed() {
    case $(manager) in
        apt) dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q 'install ok installed' ;;
        dnf | zypper) rpm -q --whatprovides "$1" >/dev/null 2>&1 ;;
        pacman) pacman -Q "$1" >/dev/null 2>&1 ;;
        apk) apk info -e "$1" >/dev/null 2>&1 ;;
        *) return 1 ;;
    esac
}

# Adds the package of a tool to "packages". The second name is the one of Debian.
need_tool() {
    local package=$2
    command -v "$1" >/dev/null && return
    case $(manager):$package in
        dnf:rpm2cpio | zypper:rpm2cpio) return ;;
        pacman:rpm2cpio) package=rpm-tools ;;
        dnf:xz-utils | zypper:xz-utils | pacman:xz-utils | apk:xz-utils) package=xz ;;
        dnf:x11-utils) package=xwininfo ;;
        zypper:x11-utils) package=xwininfo ;;
        pacman:x11-utils) package=xorg-xwininfo ;;
        apk:x11-utils) package=xwininfo ;;
        dnf:imagemagick | zypper:imagemagick) package=ImageMagick ;;
        pacman:qemu-user-static) package=qemu-user-static ;;
        zypper:qemu-user-static) package=qemu-linux-user ;;
    esac
    packages+=("$package")
}

# The package that has a shared library, in the words of the package manager.
library_package() {
    case $(manager) in
        apt) debian_library "$1" ;;
        # These find a package by the library itself.
        dnf | zypper) say "$1()(64bit)" ;;
        pacman) pacman -Fq "/usr/lib/$1" 2>/dev/null | head -1 | sed 's|.*/||' ;;
    esac
}

# The naming rule of Debian and Ubuntu: libgtk-3.so.0 is in libgtk-3-0, libXtst.so.6
# in libxtst6. Only names that apt knows are printed. "t64" is the ending of many of
# them since 2024.
debian_library() {
    local base=${1%%.so*} version=${1#*.so} name
    version=${version#.}
    base=${base,,}
    base=${base//_/-}
    [[ -n $version && $base == *[0-9] ]] && version=-$version
    for name in "$base$version" "$base${version}t64" \
        "$(sed -E 's/-([0-9])/\1/' <<<"$base")$version" "$(sed -E 's/-([0-9])/\1/' <<<"$base")${version}t64"; do
        LC_ALL=C apt-cache policy "$name" 2>/dev/null | grep -q 'Candidate: [^(]' && { say "$name"; return; }
    done
}

install_missing() {
    local limits=(-o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 -o Acquire::Retries=1 -o DPkg::Lock::Timeout=30)
    say "Installing: ${missing[*]}"
    case $(manager) in
        apt)
            if [[ $proxy =~ ^http://127\.0\.0\.1:[0-9]+$ ]]; then
                limits+=(-o "Acquire::http::Proxy=$proxy" -o "Acquire::https::Proxy=$proxy" -o Acquire::http::Pipeline-Depth=0)
            fi
            timeout 180 apt-get "${limits[@]}" update
            DEBIAN_FRONTEND=noninteractive timeout --foreground 900 \
                apt-get "${limits[@]}" install -y --no-install-recommends "${missing[@]}"
            ;;
        dnf) timeout --foreground 900 dnf install -y --setopt=install_weak_deps=False --setopt=timeout=15 "${missing[@]}" ;;
        zypper) timeout --foreground 900 zypper --non-interactive install --no-recommends "${missing[@]}" ;;
        # A partial upgrade breaks Arch Linux, so the lists are not refreshed here.
        pacman) timeout --foreground 900 pacman -S --needed --noconfirm "${missing[@]}" ;;
        apk) timeout --foreground 900 apk add "${missing[@]}" ;;
        *) return 1 ;;
    esac
}
