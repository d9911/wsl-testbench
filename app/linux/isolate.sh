#!/usr/bin/env bash
# Starts a program without the network or without the Windows drives.
#   isolate.sh UID GID DRIVES PROGRAM [ARGUMENTS]
# run.sh calls it inside its own namespaces; without a network the namespace has none.
set -eu
user=$1 group=$2 drives=$3
shift 3
if [[ $drives != 0 ]]; then
    for drive in /mnt/[a-z]; do
        if [[ -d $drive ]]; then mount -t tmpfs -o ro tmpfs "$drive"; fi
    done
fi
exec unshare --user --map-user="$user" --map-group="$group" -- "$@"
