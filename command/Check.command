#!/bin/sh
# Checks the scripts on Linux. No Windows and no USB devices are needed.
exec bash "$(dirname -- "$0")/../tools/tests/run.sh"
