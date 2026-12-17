#!/usr/bin/env bash
# NOMAD Constellation system pieces (run as root by install.py / restore.py).
#   system.sh install-sddm KIT | restore-sddm | install-grub KIT | restore-grub
set -euo pipefail
STATE=/var/lib/nomad-kit
SDDM_THEME=/usr/share/sddm/themes/nomad-constellation
SDDM_CONF=/etc/sddm.conf.d/95-nomad-constellation.conf
GRUB_THEME_DIR=/boot/grub/themes/nomad-constellation
install -d -m700 "$STATE"

# Config files that load after ours and could name another theme.
overrides() { for f in /etc/sddm.conf.d/kde_settings.conf /etc/sddm.conf; do [[ -f $f ]] && grep -q '^Current=' "$f" && echo "$f"; done; true; }

case "$1" in
install-sddm)
    kit=$2
    rm -rf "$SDDM_THEME"
    install -d /usr/share/sddm/themes /etc/sddm.conf.d
    cp -r "$kit/system/sddm/nomad-constellation" "$SDDM_THEME"
    chown -R root:root "$SDDM_THEME"; chmod -R u=rwX,go=rX "$SDDM_THEME"
    install -m644 "$kit/system/sddm/95-nomad-constellation.conf" "$SDDM_CONF"
    for f in $(overrides); do
        b="$STATE/sddm-$(basename "$f").orig"
        [[ -e $b ]] || cp -a "$f" "$b"
        sed -i 's/^Current=.*/Current=nomad-constellation/' "$f"
    done
    echo "sign-in screen installed (shows at next boot/logout)"
    ;;
restore-sddm)
    rm -rf "$SDDM_THEME" "$SDDM_CONF"
    for b in "$STATE"/sddm-*.orig; do
        [[ -e $b ]] || continue
        n=${b##*/sddm-}; n=${n%.orig}
        if [[ $n == sddm.conf ]]; then cp -a "$b" /etc/sddm.conf; else cp -a "$b" "/etc/sddm.conf.d/$n"; fi
        rm -f "$b"
    done
    echo "sign-in screen restored"
    ;;
install-grub)
    kit=$2
    install -d /boot/grub/themes
    rm -rf "$GRUB_THEME_DIR"
    cp -r "$kit/system/grub/nomad-constellation" "$GRUB_THEME_DIR"
    chown -R root:root "$GRUB_THEME_DIR"
    [[ -e $STATE/grub.default.orig ]] || cp -a /etc/default/grub "$STATE/grub.default.orig"
    [[ -e $STATE/grub.cfg.orig || ! -e /boot/grub/grub.cfg ]] || cp -a /boot/grub/grub.cfg "$STATE/grub.cfg.orig"
    line="GRUB_THEME=\"$GRUB_THEME_DIR/theme.txt\""
    if grep -q '^#\?GRUB_THEME=' /etc/default/grub; then
        sed -i "0,/^#\?GRUB_THEME=.*/s||$line|" /etc/default/grub
    else
        printf '\n%s\n' "$line" >> /etc/default/grub
    fi
    if grep -q '^GRUB_TERMINAL_OUTPUT=console' /etc/default/grub; then
        echo "note: GRUB_TERMINAL_OUTPUT=console in /etc/default/grub hides graphical themes"
    fi
    grub-mkconfig -o /boot/grub/grub.cfg
    echo "boot menu theme installed"
    ;;
restore-grub)
    [[ -e $STATE/grub.default.orig ]] && cp -a "$STATE/grub.default.orig" /etc/default/grub && rm -f "$STATE/grub.default.orig"
    [[ -e $STATE/grub.cfg.orig ]] && cp -a "$STATE/grub.cfg.orig" /boot/grub/grub.cfg && rm -f "$STATE/grub.cfg.orig"
    rm -rf "$GRUB_THEME_DIR"
    echo "boot menu restored"
    ;;
*)
    echo "usage: $0 install-sddm KIT | restore-sddm | install-grub KIT | restore-grub" >&2
    exit 2
    ;;
esac
