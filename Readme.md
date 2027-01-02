<div align="center">
<p align="center">
  <img src="https://capsule-render.vercel.app/api?text=MODERN-LABWC&type=waving&color=gradient&height=150&section=header&fontSize=50&fontColor=ffffff"/>
</p>

**A Labwc rice that mostly behaves.**  
*Personal fork energy: fewer apps, fewer surprises, same vibes.*

[Full docs](docs.md) · [Gallery (old pics, still cool)](gallery.md) · [Upstream](https://github.com/Harsh-bin/modern-labwc)

</div>

---

## What is this?

A ready-to-use **Labwc** (Wayland) setup with preconfigured themes, Rofi applets, Waybar, Matugen wallpaper colors, and scripts that do useful stuff without eating your RAM for breakfast.

This is my trimmed-down fork of [Harsh-bin/modern-labwc](https://github.com/Harsh-bin/modern-labwc) — aka *"I deleted things and nothing caught fire (yet)"*.

- **Terminal:** `alacritty` (Foot got voted off the island)
- **Pinned bar apps:** Firefox (`firefox-bin`), Alacritty, Leafpad, Thunar
- **Gone:** btop/foot/kitty, rofi nightlight/emoji-picker/rofi-tube, waybar todo/timer/countdown, Proton VPN menu entry, gammastep/netcat leftovers
- **Kept:** Hyprlock, Alarm, Clock-Calendar, data monitor, pin notes, launchers/powermenu/clipboard/network/nowplaying/screen tool/wallpaper picker

> Need the nerdy details? That's what [`docs.md`](docs.md) is for.

## Install (the "just yeet it" section)

**Linux** (Arch / Debian / Fedora / Gentoo / Slackware — best-effort):

```bash
git clone https://github.com/byte-106/mlm/
cd mlm
chmod +x setup.sh
./setup.sh
```

That's it. `setup.sh` detects your distro, installs deps (best-effort), bootstraps `yay` on Arch if missing (for AUR stuff like `firefox-bin` + `leafpad`), and backs up existing `~/.config` folders before copying.  
*It will not make you coffee. Feature request pending.*

> If a package isn't in your repos, the script tells you what to install manually. Details: [`docs.md`](docs.md#installation).

## Quick notes

- Run `./setup.sh` from inside the repo folder (don't raw-dog it from somewhere else).
- Screenshots exist, but they're old: see [`gallery.md`](gallery.md) before you @ me.
- Full keybinds/config/dependency list: [`docs.md`](docs.md).

---

<div align="center">

Made with dotfiles, caffeine, and `git push --force` restraint.  
Credit: [Harsh-bin/modern-labwc](https://github.com/Harsh-bin/modern-labwc)

</div>
