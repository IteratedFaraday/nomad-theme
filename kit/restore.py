#!/usr/bin/env python3
"""Undo the NOMAD Constellation kit: put back every backed-up file and remove the rest."""
import json
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from install import HOME, KIT, RECORD, BASHRC_BLOCK, restart_plasma, run, say  # noqa: E402


def put_back(entries, backup):
    for key, existed in entries.items():
        path = Path(key)
        if path.is_symlink():
            path.unlink()
        if existed:
            src = backup / path.relative_to(HOME)
            path.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, path)
        else:
            path.unlink(missing_ok=True)
            parent = path.parent
            while parent != HOME and parent.exists() and not any(parent.iterdir()):
                parent.rmdir()
                parent = parent.parent


def main():
    if not RECORD.exists():
        sys.exit("Nothing to restore: the NOMAD kit isn't installed for this user.")
    rec = json.loads(RECORD.read_text())
    backup = Path(rec["backup"])

    say("Stopping Plasma and restoring your previous settings")
    run(["systemctl", "--user", "stop", "plasma-plasmashell.service"], check=False)
    put_back(rec["configs"], backup)
    put_back(rec["files"], backup)
    if rec.get("bashrc"):
        bashrc = HOME / ".bashrc"
        bashrc.write_text(bashrc.read_text().replace(BASHRC_BLOCK, ""))
    if rec.get("shortcut_added"):  # left by the older, bigger kit
        print("  note: remove Meta+Space from KRunner in System Settings > Shortcuts if you don't want it")
    for part in reversed(rec.get("system", [])):
        say(f"Restoring the {'sign-in screen' if part == 'sddm' else 'boot menu'} (sudo)")
        subprocess.run(["sudo", "bash", str(KIT / "kit/system.sh"), f"restore-{part}"])

    run(["kbuildsycoca6"], check=False)
    run(["fc-cache", "-f"], check=False)
    run(["busctl", "--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure"], check=False)
    restart_plasma()
    RECORD.rename(RECORD.with_name(f"restored-{backup.name}.json"))
    say(f"Restored. Log out and back in to finish. Backup kept at {backup}")


if __name__ == "__main__":
    main()
