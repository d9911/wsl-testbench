#!/bin/sh
# Packs the files that a user needs into build/wsl-testbench.zip.
exec "${PWSH:-pwsh}" -NoProfile -File "$(dirname -- "$0")/../tools/build.ps1"
