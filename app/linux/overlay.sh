#!/usr/bin/env bash
# Shows the files of an unpacked package in the system folders and starts a program.
#   overlay.sh PACKAGE VIEW UID GID "usr opt etc" PROGRAM [ARGUMENTS]
# testbench.sh calls it inside its own mount namespace, so nothing changes for
# other programs, and the view disappears with the program.
set -eu
shopt -s nullglob dotglob
package=$1 view=$2 user=$3 group=$4 layers=$5
shift 5
count=0

show() { # SOURCE TARGET
    if [[ -L $1 ]]; then
        cp -P "$1" "$2"
    elif [[ -d $1 ]]; then
        mkdir "$2" && mount --rbind "$1" "$2"
    else
        : >"$2" && mount --bind "$1" "$2"
    fi
}

merge() { # FOLDER
    local folder=$1 tree entry name both=()
    mount -t overlay overlay -o "lowerdir=$package$folder:$folder" "$folder" 2>/dev/null && return
    # The kernel refuses folders with other mounts inside, such as /usr/lib/wsl.
    # Then the folder is put together from its entries, one level at a time.
    count=$((count + 1))
    tree=$view/$count
    mkdir "$tree"
    for entry in "$package$folder"/*; do
        name=${entry##*/}
        if [[ -d $entry && ! -L $entry && -d $folder/$name ]]; then both+=("$name"); else show "$entry" "$tree/$name"; fi
    done
    for entry in "$folder"/*; do
        name=${entry##*/}
        [[ -e $tree/$name || -L $tree/$name ]] || show "$entry" "$tree/$name"
    done
    mount --rbind "$tree" "$folder"
    for name in ${both[@]+"${both[@]}"}; do merge "$(realpath "$folder/$name")"; done
}

mount -t tmpfs tmpfs "$view"
for layer in $layers; do merge "/$layer"; done
# Back to the ordinary user: the program must not think that it is root.
exec unshare --user --map-user="$user" --map-group="$group" -- "$@"
