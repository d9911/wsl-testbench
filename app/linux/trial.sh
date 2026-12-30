# Installing and removing a package in a throw-away copy of this Linux. Loaded by testbench.sh.
# The job variables come from load_job in testbench.sh.
# shellcheck shell=bash disable=SC2034,SC2154

# "previous" is an older version of the package: then the update is tried too.
trial() {
    local layer new old='' result=PASS kind
    new=$(local_path "$app")
    [[ -z $previous ]] || old=$(local_path "$previous")
    case ${new,,} in
        *.deb) kind=deb ;;
        *.rpm) kind=rpm ;;
        *.pkg.tar.*) kind=arch ;;
        *) say 'Only .deb, .rpm and Arch packages can be installed.'; return 1 ;;
    esac
    [[ -f $new && ( -z $old || -f $old ) ]] || { say 'File not found.'; return 1; }
    command -v "$(trial_tool "$kind")" >/dev/null || { say "This Linux cannot install $kind packages. Choose another one with -Distro."; return 1; }
    layer=$(mktemp -d /var/tmp/wsl-testbench.XXXXXX)
    mkdir "$layer/changes" "$layer/work" "$layer/root" "$layer/files"
    cp "$new" "$layer/files/new.${new##*/}" && [[ -z $old ]] || cp "$old" "$layer/files/old.${old##*/}"
    unshare --mount bash -c '
        mount --make-rprivate /
        mount -t overlay overlay -o "lowerdir=/,upperdir=$1/changes,workdir=$1/work" "$1/root" || exit 90
        mount -t proc proc "$1/root/proc"
        mount --rbind /dev "$1/root/dev"
        mkdir -p "$1/root/tmp/trial" && mount --bind "$1/files" "$1/root/tmp/trial"
        exec chroot "$1/root" bash -s "$2"' _ "$layer" "$kind" <<<"$(declare -f trial_steps trial_do); trial_steps $kind" | tee "$out/install.txt"
    case ${PIPESTATUS[0]} in
        0) ;;
        90) say 'This Linux does not allow a throw-away copy.'; result=FAIL ;;
        *) result=FAIL ;;
    esac
    (cd "$layer/changes" && find . \( -type f -o -type l \) -printf '/%P\n') |
        grep -vE '^/(var/(lib|cache|log|tmp)|tmp|run|dev|proc|root)/|^/etc/(ld\.so\.cache|.*-$)|/(mimeinfo\.cache|icon-theme\.cache|gschemas\.compiled|\.cache|__pycache__)|^/usr/share/(mime|info)/' |
        sort >"$out/left.txt"
    if [[ -s $out/left.txt ]]; then
        say 'Left after the removal:'
        head -20 "$out/left.txt" | sed 's/^/  /'
    else
        rm -f "$out/left.txt"
        say 'Nothing is left after the removal.'
    fi
    rm -rf "$layer"
    printf 'result=%s\n' "$result" >"$out/result.txt"
    say "Result: $result"
    [[ $result == PASS ]]
}

trial_tool() {
    case $1 in deb) say dpkg ;; rpm) say rpm ;; arch) say pacman ;; esac
}

# Both functions run inside the copy. Missing packages are not a question here, so
# dependencies are ignored.
trial_steps() {
    local new old name before
    export DEBIAN_FRONTEND=noninteractive LC_ALL=C
    cd /tmp/trial || return 1
    new=$(ls new.*) old=$(ls old.* 2>/dev/null)
    case $1 in
        deb)
            name=$(dpkg-deb -f "$new" Package)
            [[ -z $old ]] || trial_do "install $(dpkg-deb -f "$old" Version)" dpkg --force-depends -i "$old" || return 1
            trial_do "install $(dpkg-deb -f "$new" Version)" dpkg --force-depends -i "$new" || return 1
            trial_do remove dpkg --force-depends --purge "$name"
            ;;
        rpm)
            name=$(rpm -qp --qf '%{NAME}' "$new" 2>/dev/null)
            [[ -z $old ]] || trial_do 'install the older version' rpm -U --nodeps "$old" || return 1
            trial_do install rpm -U --nodeps "$new" || return 1
            trial_do remove rpm -e --nodeps "$name"
            ;;
        arch)
            name=$(tar -xOf "$new" .PKGINFO | awk '/^pkgname/ { print $3 }')
            [[ -z $old ]] || trial_do 'install the older version' pacman -Udd --noconfirm "$old" || return 1
            trial_do install pacman -Udd --noconfirm "$new" || return 1
            trial_do remove pacman -Rddn --noconfirm "$name"
            ;;
    esac
}

trial_do() {
    local text title=$1
    shift
    if text=$("$@" 2>&1); then echo "OK    $title"; else echo "FAIL  $title"; echo "$text" | tail -15; return 1; fi
}
