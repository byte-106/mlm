# The Full Manual (for the curious)

> The long version. Simple, a little nerdy, slightly meme-y, still actually useful.  
> For the short "just install it bro" version, see [`Readme.md`](Readme.md). For old screenshots, see [`gallery.md`](gallery.md).

## Contents

- [Fork Changes](#fork-changes)
- [Features](#features)
- [Update Notes & Scripts](#update-and-fixes)
- [Installation](#installation)
- [Dependencies](#dependencies)
- [Keybindings](#keybindings)
- [Configuration](#configuration)
  - [1. Keybindings](#1-keybindings)
  - [2. Mouse & Touchpad Acceleration](#2-mouse--touchpad-acceleration)
  - [3. Workspaces](#3-workspaces)
  - [4. Waybar Customization](#4-waybar-customization)
  - [5. Changing Wallpaper Path](#5-changing-wallpaper-path)
  - [6. Adding context menu in Thunar to set wallpaper](#6-adding-context-menu-in-thunar-to-easily-set-wallpaper-by-right-clicking-on-images-or-gifs)
  - [7. Changing Lockscreen Profile Photo](#7-changing-lockscreen-profile-photo)
  - [8. Use TUI Version of clock-calendar](#8-use-tui-version-of-clock-calendar)
  - [9. Locale & Input](#9-locale--input)
  - [10. Changing Notification Daemon](#10-changing-notification-daemon)
- [Credits](#credits)
---
## Fork Changes

Personal trimmed-down fork of [Harsh-bin/modern-labwc](https://github.com/Harsh-bin/modern-labwc).

- `removed folders:` `btop`, `foot`, `kitty`, `rofi/nightlight`, `rofi/emoji-picker`, `rofi/rofi-tube` and waybar `todo`, `timer`, `countdown` scripts are deleted.
- `terminal:` Alacritty instead of Foot. `setup.sh` installs `alacritty` (and not `foot` or `gammastep`), and `W-Return`, waybar terminal icon and desktop menu open `alacritty`.
- `matugen:` Removed `foot`, `kitty` and `btop` templates and their blocks in `config.toml` so matugen won't recreate them. `alacritty` template is kept.
- `waybar:` Removed `todo`, `timer`, `countdown` and `custom/music` (YouTube) modules, their CSS from all bar layouts, nightlight click on brightness and nightlight in the bar position customizer.
- `pinned apps (waybar):` Browser icon opens `firefox` (`custom/chrome`), terminal opens `alacritty` (`custom/terminal`), text editor opens `leafpad` (`custom/code`) and file manager opens `loaf` (`custom/loaf`). On laptops, `setup.sh` also adds a small icon-only `battery` indicator between clipboard and sound (hover shows battery %).
- `dependencies:` `setup.sh` installs `alacritty`, `git` and `base-devel` via pacman, bootstraps `yay` from AUR if needed, then installs `firefox-bin` and `leafpad` via `yay`/`paru`. Removed `gammastep`, `foot` and `netcat` (only used by Rofi Tube).
- `desktop menu & shutdown:` Removed Proton VPN, Foot, Btop++ and Gammastep entries from the right-click menu (`menu.xml` and `menu-generator.py`) and `killall gammastep` from `labwc/shutdown`.
- `labwc theme pack (themes.tar.xz):` Contains `matugen-labwc`, `labwc-dark` and the two GTK3 themes (`do-not-delete-theme-1`, `do-not-delete-theme-2`). `labwc-light` was removed, so "Change Titlebar Button Theme" toggles between `matugen-labwc` and `labwc-dark`.
- `kept:` Hyprlock (`config/hypr`), Alarm and Clock-Calendar scripts (Rofi and TUI), data monitor, pin notes, launchers, powermenu, clipboard, network manager, nowplaying, screen tool and wallpaper picker.

---

## Features

- **Preconfigured Themes** - Preconfigured color schemes for labwc, GTK3, GTK4, Rofi, and waybar.
- **Wallpaper-Based Color Generation** - Generate themes from wallpapers using Matugen.
- **Rofi Applets** - Useful Rofi Applets
- **Audio Feedback** - Plays audio on system login and hardware changes.
- **Dynamic Desktop Menu** - A Python-based menu generator that builds beautiful, icon-rich `labwc` root menus with optional custom headers.
- **Idle Management** - Manage screen dimming, locking and device suspension.
- **Immersive Hyprlock** - Matugen-themed lockscreen with 'Now Playing' album art and direct wallpaper background rendering (not simple screenshot).
- **Wallpaper Picker On Steroids** - Handles both images and GIFs. It toggles system theme (dark/light) based on generated color scheme, extracts GIF frame for lockscreen consistency, and analyzes wallpaper brightness to generate readable text colors for Hyprlock.

   And many more.....

> Want receipts? See [gallery.md](gallery.md). (Warning: old pics, same vibes.)

---

## Update and Fixes

*Scripts are meant to be light (basically idle when you're not poking them). If your RAM catches fire, it's probably not these.*

### New Scripts

- `alarm:` A full function alarm with snoozing feature. you can set alarm once, specific day of week or daily with alarm title.
- `data monitor:` A script to monitor internet traffic. It shows internet speed, control data usage (you set data limit for day and month and it will notify when usage reaches 90%. **(It will not disconnect internet connection)**
- `pin notes:` A script that shows notes as waybar tooltip. It reads the files in `pins` folder in your home directory finds `.txt` file which are your notes and show them as tooltip. You can scroll to switch the notes and also use some basic markup.
  ```
     H3 (###) -> Medium Bold
     H2 (##)  -> Large Bold
     H1 (#)   -> Extra Large Bold Underline
     Bold (**text**) 
     Italic (*text*) 
     Bullets (- ) -> • 
  ```
- `dns changer:` A script to apply encrypted (DoT) dns to you system (requires systemd.resolved to work). It works!!!
- `clock-calendar` script for waybar. This script shows calendar tooltip with events.
- `Swaync:` You can use swaync as notification daemon. It will give you buttons in notification and animation.
  
and few more small scripts...

### Improvements

- Hover selection and single mouse click input for all rofi window.
- Fixes notification flooding by using notification id's
- Improved `wallselect` script, you can now use script as `wallselect.sh /path/to/img` and it will use that image. You can set context menu in thunar and now just right click the image and set it as wallpaper and everything will update colors, theme etc.
- Improved `rofi-nowplaying` script (more fast, improved notifications, player cache and more themes) It's great....
- Improved `screen-tool` script, Now you can record system audio too and also screen freez while taking screenshot so that you can take screenshot of tooltips, popups etc..
- Dynamic colors for `fallback_album_arts` for both hyprlock and rofi
- Added keybindings for volume and brightness buttons `XF86`buttons to `bash script` that shows real beautiful notification
- Added copied image as icon for notification when copying from history in `clipboard.sh`.
- New transparency(alpha) control app for waybar to customize.
  
and many more small changes...

(Visuals for this stuff live in [gallery.md](gallery.md).)

---

## Installation

**Supported (best-effort auto install):** Arch, Debian/Ubuntu, Fedora, Gentoo, Slackware.
```bash
git clone https://github.com/byte-106/mlm/
cd mlm
chmod +x setup.sh
./setup.sh
```
NOTE! Run `./setup.sh` from inside the repo folder. It moves existing folders in `~/.config/` to `~/.config/BACKUP/` before copying.

What the script does: detects your package manager, installs what it can (best-effort), and reports anything you need to install manually. On **Arch** it also makes sure `yay` is installed (bootstraps it if missing) for AUR packages. It installs normal **Firefox** (`firefox` / `firefox-bin`) — never `firefox-esr`.

**Manual / other distros:**
1. Install dependencies manually.
2. Copy config files to `~/.config/` matching the directory structure.
3. Extract `fonts.tar.xz` to `~/.local/share/` and run `fc-cache -fv`.
4. Extract `Bibata-Modern-Ice.tar.xz` to `~/.local/share/icons`.
5. Extract `themes.tar.xz` to `~/.themes`.

## Dependencies

**Automatic (best-effort):** `setup.sh` creates `Desktop`, `Documents`, `Downloads`, `Music`, `Pictures`, `Videos`, and `Projects` in your home directory, and deletes its cloned repo folder (e.g. `~/mlm`) when it finishes (run with `KEEP_REPO=1 ./setup.sh` to keep it). It supports Arch (`pacman`), Debian/Ubuntu (`apt`), Fedora (`dnf`), Gentoo (`emerge`), Slackware (`slackpkg`). It maps common package names and skips/report ones not in your repos. On Arch it installs `yay` if missing and uses it for AUR packages. Loaf is not in distro repos/AUR, so it is installed with the upstream script (`git clone https://github.com/m-uvex/loaf && cd loaf && chmod +x install.sh && bash install.sh`).

**Manual install (reference / fallback):**

`imagemagick`, `labwc`, `wl-clipboard`, `cliphist`, `wl-clip-persist`, `waybar`, `rofi`, `ffmpegthumbnailer`, `ffmpeg`, `dunst`, `matugen`, `alacritty`, `awww`, `swayidle`,
`hyprlock`, `qt5-wayland`, `qt5ct`, `qt6ct`, `qt6-wayland`, `nm-connection-editor`, `lxqt-policykit`, `gnome-keyring`, `wf-recorder`, `grim`, `mpv-mpris`,
`slurp`, `playerctl`, `pavucontrol`, `pamixer`, `brightnessctl`, `xdg-desktop-portal`, `xdg-desktop-portal-wlr`, `gvfs`, `jq`, `feh`, `curl`, `yt-dlp`,
`socat`, `mpv`, `python-watchdog`, `alsa-utils`, `wtype`, `bc`, `python-gobject`, `gtk4-layer-shell`, `qt6-5compat`, `qt6-multimedia`, `git`, `base-devel`, `otf-font-awesome`, `inter-font`, `ttf-roboto`, `papirus-icon-theme`, `adw-gtk-theme`, `archlinux-wallpaper` (Arch repo; installed files are copied into your chosen wallpaper folder), `firefox-bin`, `leafpad`.

---

## Keybindings

Keybindings are configured in `~/.config/labwc/rc.xml`.

**Keys Naming:**
--**Return**: Enter key
- **W**: Super / Windows key
- **A**: Alt key
- **S**: Shift key  (Note: lowercase `s` is just alphabate, uppercase `S` is shift)
- **C**: Ctrl key

**Example of how to edit:**
To change the terminal (Return key) shortcut:
```xml
<keybind key="W-Return">
    <action name="Execute" command="alacritty" />
</keybind>
```

### Main Shortcuts (used in this config)

| Key Combination | Action | Description |
| :--- | :--- | :--- |
| `W-Return` | Execute | Open Terminal (alacritty) |
| `F11` | ToggleFullscreen | Toggle fullscreen mode |
| `W-d` | Execute | Open Rofi Dmenu (Apps Launcher) |
| `W-c` | Execute | Customization Panel |
| `W-b` | Execute | Wallpaper selector |
| `W-Delete` | Execute | Power Menu |
| `W-g` | Execute | Generate desktop root menu (Apps Menu) |
| `W-s` | Execute | Open Screen Tool (Screenshot/Record) |
| `W-l` | Execute | Lock Session |
| `W-r` | Reconfigure | Reload Labwc Config |
| `A-Tab` | NextWindow | Switch to next window |
| `A-S-Tab` | PreviousWindow | Switch to previous window |

### Workspaces & Windows

| Key Combination | Description |
| :--- | :--- |
| `W-1` to `W-4` | Switch to Workspace 1-4 |
| `W-S-1` to `W-S-4` | Move window to Workspace 1-4 |
| `W-Arrow Keys` | Snap window to Top/Bottom/Left/Right |

---

## Configuration

> [!CAUTION]
> Important Configuration to control `Alarm` script from terminal <br></br>

<details>
<summary>
<strong>
 Click here to see instruction 
</strong>
</summary>

<br>

> [!WARNING]
> This script uses syntax compatible with **Bash** and **Zsh**.  
> It **will not work** on **Fish** or **NuShell** without modification.

Add the following lines to your `~/.bashrc` or `~/.zshrc` just copy paste it:

```bash
###################################
#### To Manage Alarms #############
###################################

alias alarm='~/.config/waybar/scripts/clock_calendar/alarm/alarm.sh'
```
</details>  

### 1. Keybindings
As mentioned above, all keybindings are handled in `~/.config/labwc/rc.xml` inside the `<keyboard>` section.

### 2. Mouse & Touchpad Acceleration
To change mouse/touchpad speed and acceleration, edit the `<libinput>` section in `~/.config/labwc/rc.xml`.

**Example:**
```xml
<libinput>
    <device category="touchpad">
        <pointerSpeed>0.3</pointerSpeed> <!-- -1.0 (slowest) to 1.0 (fastest) -->
        <accelProfile>adaptive</accelProfile> <!-- adaptive or flat -->
        <tap>yes</tap>
    </device>
</libinput>
```

### 3. Workspaces
To change the number of workspaces or their names, edit the `<desktops>` section in `~/.config/labwc/rc.xml`:

```xml
<desktops number="4" />
<desktops>
    <names>
        <name>WS 1</name>
        <name>WS 2</name>
    </names>
</desktops>
```

### 4. Waybar Customization
You can tweak `config.jsonc` to your needs.

*IMPORTANT!!! Don't change the module name like if you planed to modify the config to use `firefox` insted of chrome then you shouldn't change the module name form `custom/chrome` to `custom/firefox` as if you do then you have to edit the waybar css to apply the changes so it's best to just edit the command.*


**Example: Change the browser used by the `custom/chrome` module**

- **Open** the file `~/.config/waybar/config.jsonc` and edit `custom/chrome` (ships opening `firefox`):

```json
"custom/chrome":
{
	"format": "\uf269",
	"tooltip": true,
	"tooltip-format": "Firefox",
	"on-click": "firefox"
}
```

- **Edit** the `on-click`, `on-click-right`, or `on-click-middle` commands to your preferred browsers. For example:

```json
"custom/chrome":
{
	"format": "\uf269",
	"tooltip": true,
	"tooltip-format": "Browser",
	"on-click": "chromium",
	"on-click-right": "firefox"
}
```
Apply the same edit pattern to other `custom/*` modules.

To know more follow [waybar wiki](https://github.com/Alexays/Waybar/wiki/Module:-Custom)

### 5. Changing Wallpaper Path
To change the directory: Edit `~/.config/rofi/wallselect/wallselect.sh` and change the `wall_dir` path to your liking.

You can also change the wallpaper picker theme to `style-2`

```
# Change path to wallpaper
wall_dir="/usr/share/backgrounds/images/"

# Wallselect theme file
wallselect_theme="$HOME/.config/rofi/wallselect/style-1.rasi"
```

### 6. Adding context menu in thunar to easily set wallpaper by right clicking on Images or Gif's

- Open thunar go to Edit -> Configure custom actions
- Click `+` icon to add new
- In `command` field write this `$HOME/.config/rofi/wallselect/wallselect.sh %f`
- The go to `Appearance Conditions` and tick  `imgage files`

**Tip** If you don't use xfce4 and don't use the default `Set as wallpaper` option that is used to set background  in xfce4 then you can disable it by 
`sudo mv thunar-wallpaper-plugin.so thunar-wallpaper-plugin.so.old` and to re-enable it `sudo mv thunar-wallpaper-plugin.so.old thunar-wallpaper-plugin.so`

<table>
<tr>
<td><img src="https://github.com/user-attachments/assets/f10b3be8-fc95-41b2-9f19-751ffccbf39d" width="90%"></td>  
<td><img src="https://github.com/user-attachments/assets/08f95c53-a098-435b-95bd-513f2abf9502" width="90%"></td>
</tr>
</table>

### 7. Changing Lockscreen Profile Photo
To change the profile picture (pfp), you must replace the `~/.config/hypr/hyprlock/user.jpg` image.
1. Rename your desired photo to `user.jpg`.
2. Move it to `~/.config/hypr/hyprlock/`.

**Troubleshooting:**
*   **Extension Mismatch:** If you rename a `.png` file to `.jpg` manually, it may not load. The file extension must match the format.
*   **Convert Image:** Run `magick your_image.png output.jpg` to convert it properly.
*   **Use PNG:** If you prefer using a PNG, edit `~/.config/hypr/hyprlock.conf`. Look for line 34:
    `path = ~/.config/hypr/hyprlock/user.jpg`
    Change it to: `path = ~/.config/hypr/hyprlock/user.png`.

### 8. Use TUI Version of `clock-calendar`
Tui version of this script exist to use it you have to modify the waybar `config.jsonc` file 

**Example**
```
{
      "custom/clock":
      {
          "exec": "~/.config/waybar/scripts/clock_calendar/clock_calendar.sh",
          "return-type": "json",
          "format": "  {}",
          "format-alt": "  {alt}",
          "interval": 10,
          "tooltip": true,

          /// To use tui on right click use something like this
         ///  "on-click-right": "alacritty -e ~/.config/waybar/scripts/clock_calendar/clock_calendar.sh --show-tui",

          "on-click-right": "killall rofi || bash ~/.config/waybar/scripts/clock_calendar/choose.sh",
          "on-scroll-up": "$HOME/.config/waybar/scripts/clock_calendar/clock_calendar.sh --scroll-up",
          "on-scroll-down": "$HOME/.config/waybar/scripts/clock_calendar/clock_calendar.sh --scroll-down"
      },
}
```

### 9. Locale & Input
To change your keyboard layout or region, edit `~/.config/labwc/environment`:

```bash
# --- Input & Region ---
XKB_DEFAULT_LAYOUT=us
LANG=en.US.UTF-8
```

### 10. Changing Notification Daemon
To Change the notification daemon you have to edit the `~/.config/labwc/autostart` file.
Search the `dunst >/dev/null 2>&1 &` and replace it with `swaync >/dev/null 2>&1 &`
 
<h2>
<picture>
  <source srcset="https://fonts.gstatic.com/s/e/notoemoji/latest/1f91d_1f3fb/512.webp" type="image/webp">
  <img src="https://fonts.gstatic.com/s/e/notoemoji/latest/1f91d_1f3fb/512.gif" alt="🤝" width="32" height="32">
</picture>
  Contributing
</h2>
I am happy to collaborate! Feel free to contribute to this project in any way you can.
Whether it's fixing a bug, adding a new feature, or even a small change like enhancing README, every contribution matters and is highly appreciated.

### Credits
Rofi launcher and powermenu [adi1090x](https://github.com/adi1090x) Matugen [InioX](https://github.com/InioX)

<h4>
Enjoy your beautifully themed Labwc desktop!
<picture>
  <source srcset="https://fonts.gstatic.com/s/e/notoemoji/latest/1f389/512.webp" type="image/webp">
  <img src="https://fonts.gstatic.com/s/e/notoemoji/latest/1f389/512.gif" alt="🎉" width="32" height="32">
</picture>
</h4>

[![Star History Chart](https://api.star-history.com/svg?repos=Harsh-bin/modern-labwc&type=Timeline)](https://star-history.com/#Harsh-bin/modern-labw&Timeline)
