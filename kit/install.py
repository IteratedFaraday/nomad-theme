#!/usr/bin/env python3
"""Install the NOMAD Constellation look from this folder (visual pieces only).

Run through ../install.sh. Every file it replaces and every config file it edits is
backed up under ~/.local/state/nomad-kit first; ../restore.sh puts them back.
"""
import argparse
import configparser
import json
import os
import re
import shutil
import subprocess
import sys
import time
from datetime import datetime
from pathlib import Path

KIT = Path(__file__).resolve().parent.parent
HOME = Path.home()
CONFIG = HOME / ".config"
STATE = HOME / ".local/state/nomad-kit"
RECORD = STATE / "install.json"
TOKEN = b"@HOME@"

UI_FONT = "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0"
LOCK_WALLPAPER = f"file://{HOME}/.local/share/wallpapers/NomadConstellationSharp.png"
SETTINGS = [  # (file, groups, key, value)
    ("kdeglobals", ["General"], "AccentColor", "230,177,105"),
    ("kdeglobals", ["General"], "accentColorFromWallpaper", "false"),
    ("kdeglobals", ["General"], "font", UI_FONT),
    ("kdeglobals", ["General"], "menuFont", UI_FONT),
    ("kdeglobals", ["General"], "toolBarFont", UI_FONT),
    ("kdeglobals", ["General"], "smallestReadableFont", "Inter,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0"),
    ("kdeglobals", ["General"], "fixed", "Terminus,14,-1,5,400,0,0,0,0,0"),
    ("kdeglobals", ["WM"], "activeFont", "Inter,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1,,0,0"),
    ("kdeglobals", ["KDE"], "contrast", "4"),
    ("kdeglobals", ["KDE"], "frameContrast", "0.2"),
    ("kcminputrc", ["Mouse"], "cursorSize", "24"),
    ("kwinrc", ["org.kde.kdecoration2"], "library", "org.kde.kwin.aurorae"),
    ("kwinrc", ["org.kde.kdecoration2"], "theme", "org.faraday.nomad.orbit"),
    ("kwinrc", ["org.kde.kdecoration2"], "ButtonsOnLeft", "XIA"),
    ("kwinrc", ["org.kde.kdecoration2"], "ButtonsOnRight", ""),
    ("kwinrc", ["org.kde.kdecoration2"], "BorderSize", "Tiny"),
    ("kwinrc", ["org.kde.kdecoration2"], "BorderSizeAuto", "false"),
    ("kwinrc", ["Plugins"], "blurEnabled", "true"),
    ("ksplashrc", ["KSplash"], "Engine", "KSplashQML"),
    ("ksplashrc", ["KSplash"], "Theme", "org.faraday.nomad.constellation.splash"),
    ("kscreenlockerrc", ["Greeter"], "WallpaperPlugin", "org.kde.image"),
    ("kscreenlockerrc", ["Greeter", "LnF"], "alwaysShowClock", "true"),
    ("kscreenlockerrc", ["Greeter", "LnF"], "hideClockWhenIdle", "false"),
    ("kscreenlockerrc", ["Greeter", "Wallpaper", "org.kde.image", "General"], "FillMode", "2"),
    ("kscreenlockerrc", ["Greeter", "Wallpaper", "org.kde.image", "General"], "Image", LOCK_WALLPAPER),
    ("kscreenlockerrc", ["Greeter", "Wallpaper", "org.kde.image", "General"], "PreviewImage", LOCK_WALLPAPER),
    ("krunnerrc", ["General"], "FreeFloating", "true"),
    ("konsolerc", ["Desktop Entry"], "DefaultProfile", "NomadConstellation.profile"),
]
# Files the theme tools, Plasma and the GTK bridge rewrite; backed up whole for an exact restore.
CONFIG_FILES = sorted({s[0] for s in SETTINGS} | {
    "plasmarc", "plasma-org.kde.plasma.desktop-appletsrc", "plasmashellrc",
    "gtk-3.0/settings.ini", "gtk-4.0/settings.ini", "gtkrc-2.0", "xsettingsd/xsettingsd.conf"})

# Dock launchers; apps that aren't installed are simply left out of the dock.
LAUNCHERS = ["firefox", "systemsettings", "org.kde.dolphin", "org.kde.konsole", "dev.zed.Zed", "code-oss",
             "start-mullvad-browser", "tor-browser", "librewolf", "vesktop"]
BANNER = HOME / ".local/share/orbital-console/banner_card"
BASHRC_BLOCK = ('# >>> orbital-console >>>\n'
                '[[ -r "$HOME/.local/share/orbital-console/shell.bash" ]] && '
                'source "$HOME/.local/share/orbital-console/shell.bash"\n'
                '# <<< orbital-console <<<\n')
FIREFOX_PREF = 'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true); // NOMAD Constellation\n'
NOMAD_CSS = re.compile(r"/\* BEGIN NOMAD [^*]*\*/.*?/\* END NOMAD [^*]*\*/\n?", re.S)


def say(msg):
    print(f"\033[38;2;230;177;105m▸\033[0m {msg}", flush=True)


def run(cmd, check=True, **kw):
    return subprocess.run(cmd, check=check, text=True, capture_output=True, **kw)


def ask(question, default, assume):
    if assume:
        return default
    hint = "[Y/n]" if default else "[y/N]"
    reply = input(f"  {question} {hint} ").strip().lower()
    return default if not reply else reply.startswith("y")


class Record:
    """Backups and a list of what was installed, kept across repeated runs."""

    def __init__(self):
        if RECORD.exists():
            self.data = json.loads(RECORD.read_text())
        else:
            stamp = datetime.now().strftime("%Y%m%dT%H%M%S")
            self.data = {"backup": str(STATE / f"backup-{stamp}"), "files": {}, "configs": {},
                         "bashrc": False, "system": []}
        self.backup = Path(self.data["backup"])

    def keep(self, path, kind="files"):
        """Back up `path` once, before its first change by the kit."""
        key = str(path)
        if key in self.data[kind]:
            return
        existed = path.exists()
        if existed:
            dest = self.backup / path.relative_to(HOME)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(path, dest)
        self.data[kind][key] = existed

    def save(self):
        STATE.mkdir(parents=True, exist_ok=True)
        RECORD.write_text(json.dumps(self.data, indent=1))


def place(src, dest, rec):
    rec.keep(dest)
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.is_symlink() or (src.is_symlink() and dest.exists()):
        dest.unlink()
    if src.is_symlink():  # cursor aliases stay links
        os.symlink(os.readlink(src), dest)
        return
    data = src.read_bytes()
    if TOKEN in data:
        data = data.replace(TOKEN, str(HOME).encode())
    dest.write_bytes(data)
    shutil.copymode(src, dest)


def install_files(rec):
    say("Copying themes, widgets, icons, cursors and wallpaper")
    src_root = KIT / "home"
    for src in sorted(src_root.rglob("*")):
        if src.is_file() or src.is_symlink():
            place(src, HOME / src.relative_to(src_root), rec)
    cc = shutil.which("cc") or shutil.which("gcc")
    if cc:
        rec.keep(BANNER)
        built = run([cc, "-O2", "-std=c11", "-o", str(BANNER), str(BANNER.with_suffix(".c"))], check=False)
        if built.returncode != 0:
            print("  warning: couldn't build the terminal card; the prompt uses a plain title instead")
    run(["fc-cache", "-f"], check=False)
    run(["kbuildsycoca6"], check=False)


def write_settings(rec):
    say("Applying colors, fonts, window frames, cursors, icons and splash")
    for name in CONFIG_FILES:
        rec.keep(CONFIG / name, "configs")
    rec.save()
    for f, groups, key, value in SETTINGS:
        cmd = ["kwriteconfig6", "--notify", "--file", f]
        for g in groups:
            cmd += ["--group", g]
        run(cmd + ["--key", key, value])
    for cmd in (["plasma-apply-colorscheme", "NomadConstellation"],
                ["plasma-apply-desktoptheme", "NomadOrbitalGlass"],
                ["plasma-apply-cursortheme", "OrbitalIvory"],
                ["/usr/lib/plasma-changeicons", "NOMADTiles"]):
        result = run(cmd, check=False)
        if result.returncode not in (0, 1):  # 1 = already set
            print(f"  warning: {' '.join(cmd)}: {result.stderr.strip() or result.stdout.strip()}")
    run(["busctl", "--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure"], check=False)
    run(["busctl", "--user", "call", "org.kde.KWin", "/Effects", "org.kde.kwin.Effects", "loadEffect", "s", "blur"],
        check=False)


def plasma_ready():
    return run(["busctl", "--user", "introspect", "org.kde.plasmashell", "/PlasmaShell"], check=False).returncode == 0


def restart_plasma():
    if run(["systemctl", "--user", "restart", "plasma-plasmashell.service"], check=False).returncode != 0:
        run(["kquitapp6", "plasmashell"], check=False)
        subprocess.Popen(["kstart", "plasmashell"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    time.sleep(2)
    for _ in range(40):
        if plasma_ready():
            time.sleep(3)  # let the containments finish loading
            return True
        time.sleep(0.5)
    return False


def apply_layout(rec):
    say("Building the top bar, dock and desktop")
    rec.keep(CONFIG / "plasma-org.kde.plasma.desktop-appletsrc", "configs")
    rec.keep(CONFIG / "plasmashellrc", "configs")
    rec.save()
    if not restart_plasma():
        print("  Plasma isn't running here. Log into the Plasma desktop and run: ./install.sh --layout-only")
        return False
    script = (KIT / "kit/layout.js").read_text()
    script = script.replace("@HOME@", str(HOME)).replace(
        "@LAUNCHERS@", json.dumps([f"applications:{n}.desktop" for n in LAUNCHERS]))
    out = run(["busctl", "--user", "--json=short", "call", "org.kde.plasmashell", "/PlasmaShell",
               "org.kde.PlasmaShell", "evaluateScript", "s", script], check=False)
    if out.returncode != 0:
        print(f"  warning: layout script failed: {out.stderr.strip()}")
        return False
    print("  " + json.loads(out.stdout)["data"][0])
    return True


def install_bashrc(rec):
    bashrc = HOME / ".bashrc"
    text = bashrc.read_text() if bashrc.exists() else ""
    if "orbital-console/shell.bash" not in text:
        say("Adding the NOMAD terminal card and prompt to ~/.bashrc")
        bashrc.write_text(text + ("\n" if text and not text.endswith("\n") else "") + BASHRC_BLOCK)
        rec.data["bashrc"] = True


def firefox_profiles():
    for root in (CONFIG / "mozilla/firefox", HOME / ".mozilla/firefox"):
        ini = root / "profiles.ini"
        if not ini.exists():
            continue
        cp = configparser.ConfigParser(interpolation=None)
        cp.read(ini)
        paths = [cp[s]["Default"] for s in cp.sections() if s.startswith("Install") and "Default" in cp[s]]
        if not paths:
            paths = [cp[s]["Path"] for s in cp.sections() if s.startswith("Profile") and cp[s].get("Default") == "1"]
        for p in dict.fromkeys(paths):
            prof = Path(p) if p.startswith("/") else root / p
            if prof.is_dir():
                yield prof


def install_firefox(rec):
    done = []
    for prof in firefox_profiles():
        css = prof / "chrome/userChrome.css"
        rec.keep(css)
        old = NOMAD_CSS.sub("", css.read_text()) if css.exists() else ""
        css.parent.mkdir(exist_ok=True)
        css.write_text(old + (KIT / "apps/firefox/userChrome.css").read_text())
        userjs = prof / "user.js"
        rec.keep(userjs)
        js = userjs.read_text() if userjs.exists() else ""
        if "legacyUserProfileCustomizations.stylesheets" not in js:
            userjs.write_text(js + FIREFOX_PREF)
        done.append(prof.name)
    if done:
        say(f"Styled Firefox ({', '.join(done)}); restart Firefox to see it")
    else:
        say("No Firefox profile found; skipped (open Firefox once, then run ./install.sh again)")


def install_system(rec, sddm, grub):
    helper = ["sudo", "bash", str(KIT / "kit/system.sh")]
    if sddm:
        if Path("/usr/bin/sddm").exists():
            say("Installing the sign-in screen (sudo)")
            if subprocess.run(helper + ["install-sddm", str(KIT)]).returncode == 0:
                rec.data["system"].append("sddm")
        else:
            say("SDDM isn't installed here; skipped the sign-in screen")
    if grub:
        if Path("/etc/default/grub").exists() and shutil.which("grub-mkconfig") and Path("/boot/grub").is_dir():
            say("Installing the GRUB boot theme (sudo)")
            if subprocess.run(helper + ["install-grub", str(KIT)]).returncode == 0:
                rec.data["system"].append("grub")
        else:
            say("This machine doesn't boot with GRUB at /boot/grub; skipped the boot theme")
    rec.data["system"] = sorted(set(rec.data["system"]))


def preflight():
    missing = [t for t in ("plasmashell", "kwriteconfig6", "kbuildsycoca6", "busctl", "konsole")
               if not shutil.which(t)]
    if missing:
        sys.exit(f"This needs KDE Plasma 6 with Konsole; missing: {', '.join(missing)}")
    fonts = run(["fc-list", ":", "family"], check=False).stdout
    for fam, pkg in (("Inter", "inter-font"), ("Adwaita Mono", "adwaita-fonts"), ("Terminus", "terminus-font")):
        if fam not in fonts:
            print(f"  warning: font '{fam}' not found (Arch package: {pkg})")


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--yes", action="store_true", help="accept the default answers")
    ap.add_argument("--layout-only", action="store_true", help="only rebuild the top bar, dock and desktop")
    args = ap.parse_args()
    preflight()
    rec = Record()
    laid_out = False
    try:
        if args.layout_only:
            apply_layout(rec)
            return
        print("NOMAD Constellation installer. Your current setup will be backed up first.")
        firefox = ask("Restyle Firefox's toolbar and window buttons too?", True, args.yes)
        sddm = ask("Install the matching sign-in screen? (needs sudo)", True, args.yes)
        grub = ask("Install the GRUB boot menu theme? (needs sudo, regenerates grub.cfg)", False, args.yes)
        install_files(rec)
        rec.save()
        write_settings(rec)
        install_bashrc(rec)
        if firefox:
            install_firefox(rec)
        rec.save()
        laid_out = apply_layout(rec)
        install_system(rec, sddm, grub)
    finally:
        rec.save()
    say("Done." + (" Log out and back in so every app picks up the fonts and cursors." if laid_out else ""))
    print(f"  Backup: {rec.backup}\n  Undo everything: {KIT}/restore.sh")


if __name__ == "__main__":
    main()
