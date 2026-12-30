#!/usr/bin/env bash
# Linux half of WSL Testbench. testbench.ps1 writes the job file and calls:
#   prepare JOB        (root) install listed packages, load kernel modules
#   needs JOB          print the packages that a .deb asks for and Linux lacks
#   libraries JOB      print the packages with libraries that an RPM or an archive lacks
#   offline JOB        print the package servers if packages are missing and Linux
#                      cannot reach the servers
#   port               print the state of the usbipd port as seen from Linux
#   nodes ID           print the /dev nodes of a USB device such as 3151:5030
#   grant JOB USER     (root) give USER the attached device and listed nodes
#   run JOB            start the application, collect logs, write result.txt
#   follow JOB USER    (root) repeat "grant" while the application runs: a device can
#                      come back under another node
#   inspect JOB        look into a package without starting it
#   trial JOB          (root) install and remove a package in a throw-away copy of Linux
#   facts              print what -Check needs to know
#   stop JOB           end an application whose console window was closed
#   space              print the size of the copies that earlier runs left
#   clean              delete these copies
set -u
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

cache=${XDG_CACHE_HOME:-$HOME/.cache}/wsl-testbench

say() { printf '%s\n' "$*"; }

for part in system install devices unpack screen watch result run inspect trial facts; do
    # shellcheck disable=SC1090
    source "$here/$part.sh"
done

# The fields of a job file. The other parts of this script read them too.
# shellcheck disable=SC2034
load_job() {
    name=app app='' command='' entry='' usb='' smoke=0 proxy='' offline='' terminal=''
    exitcode='' expect='' timeout=0 workdir='' cleanhome='' display='' software='' language=''
    nonetwork='' nodrives='' picture='' previous='' glibc=''
    args=() report=() access=() modules=() packages=() logs=() env=()
    # shellcheck disable=SC1090
    source "$1"
    out=$(cd "$(dirname "$1")" && pwd)
    folder=$cache/$name
}

case ${1:-} in
    prepare | needs | libraries | offline | run | stop | inspect | trial) load_job "$2"; "$1" ;;
    grant | follow) load_job "$2"; "$1" "$3" ;;
    port | facts) "$1" ;;
    nodes) usb_nodes "$2" ;;
    space) if [[ -d $cache ]]; then du -sk "$cache" | cut -f1; else say 0; fi ;;
    clean) if [[ -d $cache ]]; then chmod -R u+w "$cache" && rm -rf "$cache"; fi ;;
    *) say "Usage: $0 COMMAND [JOB], see the first lines of this file"; exit 2 ;;
esac
