#!/usr/bin/env bash
# Install the NOMAD Constellation look on this machine (KDE Plasma 6).
#   ./install.sh               interactive
#   ./install.sh --yes         default answers (Firefox + sign-in screen, no GRUB)
#   ./install.sh --layout-only rebuild just the top bar, dock and desktop
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user, not root (it asks for sudo when needed)." >&2
    exit 1
fi

if command -v pacman >/dev/null; then
    need=()
    command -v python3 >/dev/null || need+=(python)
    command -v konsole >/dev/null || need+=(konsole)
    for pkg in inter-font adwaita-fonts terminus-font; do
        pacman -Q "$pkg" &>/dev/null || need+=("$pkg")
    done
    if ((${#need[@]})); then
        echo "Installing from the official Arch repos: ${need[*]}"
        sudo pacman -S --needed "${need[@]}"
    fi
elif ! command -v python3 >/dev/null; then
    echo "Install python3, Konsole and the Inter, Adwaita and Terminus fonts, then run this again." >&2
    exit 1
fi

exec python3 kit/install.py "$@"
