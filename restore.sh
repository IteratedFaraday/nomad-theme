#!/usr/bin/env bash
# Undo the NOMAD Constellation kit and bring back the setup this machine had before.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
exec python3 kit/restore.py "$@"
