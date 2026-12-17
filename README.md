# NOMAD Constellation

The look of the `nomad` laptop, packed to install on another KDE Plasma 6 machine.
Visual pieces only: no apps, tools or services.

## Install

```sh
git clone https://github.com/IteratedFaraday/nomad-theme.git
cd nomad-theme
./install.sh
```

Run it from a Plasma session, as your normal user. It asks three questions (Firefox
styling, sign-in screen, GRUB boot theme). Then log out and back in.

On Arch it first installs `inter-font`, `adwaita-fonts` and `terminus-font` from the official
repos if they're missing. It asks for sudo only for those and for the sign-in or boot theme.
`./install.sh --yes` takes the defaults: Firefox and sign-in screen yes, GRUB no.

## What you get

- **Colors and widgets:** the NomadConstellation color scheme with amber accent, and the
  NomadOrbitalGlass Plasma theme with blur.
- **Windows:** rounded frames with traffic-light buttons on the left.
- **Icons and cursor:** NOMADTiles icons and OrbitalIvory cursors.
- **Fonts:** Inter for the UI.
- **Wallpaper:** the orbital wallpaper on the desktop and lock screen, plus the startup splash.
- **Layout:** a 36px top bar (NOMAD wordmark, app menu, pager, tray, clock) and a floating
  58px dock that moves out of the way of windows. The four livery bars open the launcher. The
  instruments card (CPU, memory, temperature, storage) sits on the desktop. Your existing
  panels are replaced. Dock icons only appear for apps that are installed.
- **Terminal:** the NomadConstellation Konsole profile, and the `╭╴nomad╶╮` card with its
  prompt (added to `~/.bashrc`; the card is built with `cc` if it's there).
- **Optional:** Firefox toolbar colors and round window buttons (`userChrome.css`), the SDDM
  sign-in screen, and the GRUB boot theme (backs up `/etc/default/grub` and `grub.cfg`
  first, then runs `grub-mkconfig`).

## Undo

```sh
./restore.sh
```

This puts back every file and setting the installer changed, from the backup in
`~/.local/state/nomad-kit/`, and removes what it added. Then log out and back in.
`./install.sh --layout-only` rebuilds just the panels and desktop.

## Not included

- Apps and tools: NOMAD Burn, the command deck, NOMAD AI, Agent Link, the VPN readout.
- Laptop preferences: Night Color, clipboard history, shortcuts, touchpad and audio fixes.
- The sound theme.

`palette.json` lists the colors, if you want to match something else to the theme.
