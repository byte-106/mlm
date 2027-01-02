#!/bin/bash

# --- Colors ---
red='\033[0;31m'
green='\033[0;32m'
yellow='\033[1;33m'
blue='\033[0;34m'
nc='\033[0m' # No Color

# --- Config Paths ---
source="./config"
dest="$HOME/.config"
font_source="./fonts.tar.xz"
font_dest="$HOME/.local/share"
cursor_source="./Bibata-Modern-Ice.tar.xz"
cursor_dest="$HOME/.local/share/icons"
theme_source="./themes.tar.xz"
theme_dest="$HOME/.themes/"

# Remove the cloned repo folder when setup finishes (set KEEP_REPO=1 to keep it)
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cleanup_repo() {
    [ "${KEEP_REPO:-0}" = "1" ] && return 0
    case "$script_dir" in
        ""|"/"|"$HOME"|/home) return 0 ;;
    esac
    if [ -f "$script_dir/setup.sh" ] && [ -f "$script_dir/fonts.tar.xz" ] && [ -d "$script_dir/config" ]; then
        cd "$HOME" 2>/dev/null || true
        rm -rf -- "$script_dir" && echo -e "${green}Removed repo folder: $script_dir${nc}"
    fi
}
trap cleanup_repo EXIT

# Create a timestamped backup folder so we never overwrite previous backups
timestamp=$(date +%Y%m%d-%H%M%S)
backup_root="$HOME/.config/BACKUP"
backup_dir="$backup_root/$timestamp"

# --- Distro / package manager detection (small, best-effort) ---
PM=""
detect_pm() {
    local id="" like=""
    if [ -f /etc/os-release ]; then . /etc/os-release; id="${ID:-}"; like="${ID_LIKE:-}"; fi
    case " $id $like " in
        *" arch "*) PM="pacman" ;;
        *" debian "*|*" ubuntu "*) PM="apt" ;;
        *" fedora "*|*" rhel "*) PM="dnf" ;;
        *" gentoo "*) PM="emerge" ;;
        *" slackware "*) PM="slackpkg" ;;
        *)
            if command -v pacman >/dev/null 2>&1; then PM="pacman"
            elif command -v apt-get >/dev/null 2>&1; then PM="apt"
            elif command -v dnf >/dev/null 2>&1; then PM="dnf"
            elif command -v emerge >/dev/null 2>&1; then PM="emerge"
            elif command -v slackpkg >/dev/null 2>&1; then PM="slackpkg"; fi ;;
    esac
}

# --- Dependencies (logical names; mapped per distro where needed) ---
dependencies=(
    "imagemagick" "labwc" "wl-clipboard" "cliphist" "wl-clip-persist" "waybar" "rofi"
    "ffmpegthumbnailer" "ffmpeg" "dunst" "matugen" "alacritty" "awww" "swayidle" "hyprlock"
    "qt5-wayland" "qt5ct" "qt6ct" "qt6-wayland" "nm-connection-editor" "lxqt-policykit"
    "gnome-keyring" "wf-recorder" "grim" "mpv-mpris" "slurp" "playerctl" "pavucontrol"
    "pamixer" "brightnessctl" "xdg-desktop-portal" "xdg-desktop-portal-wlr" "gvfs"
    "jq" "feh" "curl" "yt-dlp" "socat" "mpv" "python-watchdog"
    "alsa-utils" "wtype" "bc" "python-gobject" "gtk4-layer-shell" "qt6-5compat" "qt6-multimedia" "git" "base-devel"
    "otf-font-awesome" "inter-font" "ttf-roboto" "papirus-icon-theme" "adw-gtk-theme" "archlinux-wallpaper"
)
# "aur_dependencies" = Arch AUR; on other distros these are installed as normal packages (firefox = normal, never ESR).
aur_dependencies=("firefox-bin" "leafpad")

# --- Loaf file manager (not in AUR; install via upstream script) ---
install_loaf() {
    if command -v loaf &>/dev/null || [ -x "$HOME/.local/bin/loaf" ]; then
        echo -e "${green}Loaf is already installed.${nc}"
        return 0
    fi
    echo -e "${blue}Installing Loaf file manager (upstream installer)...${nc}"
    local tmpdir
    tmpdir="$(mktemp -d)"
    if git clone https://github.com/m-uvex/loaf "$tmpdir/loaf" && (cd "$tmpdir/loaf" && chmod +x install.sh && bash install.sh); then
        echo -e "${green}Successfully installed Loaf.${nc}"
    else
        echo -e "${red}Failed to install Loaf automatically.${nc}"
        echo -e "${yellow}Install manually: git clone https://github.com/m-uvex/loaf && cd loaf && chmod +x install.sh && bash install.sh${nc}"
    fi
    rm -rf "$tmpdir"
}

# Map logical package names to distro package names (small override list).
map_pkg() {
    local p="$1"
    case "$PM:$p" in
        apt:python-watchdog) echo python3-watchdog ;; dnf:python-watchdog) echo python3-watchdog ;; emerge:python-watchdog) echo dev-python/watchdog ;;
        apt:otf-font-awesome) echo fonts-font-awesome ;; dnf:otf-font-awesome) echo fontawesome-fonts ;; emerge:otf-font-awesome) echo media-fonts/fontawesome ;;
        apt:inter-font) echo fonts-inter ;; dnf:inter-font) echo rsms-inter-fonts ;; emerge:inter-font) echo media-fonts/inter ;;
        apt:ttf-roboto) echo fonts-roboto ;; dnf:ttf-roboto) echo google-roboto-fonts ;; emerge:ttf-roboto) echo media-fonts/roboto ;;
        apt:adw-gtk-theme) echo adw-gtk3-theme ;; dnf:adw-gtk-theme) echo adw-gtk3-theme ;; emerge:adw-gtk-theme) echo x11-themes/adw-gtk3 ;;
        apt:qt5-wayland) echo qtwayland5 ;; dnf:qt5-wayland) echo qt5-qtwayland ;; emerge:qt5-wayland) echo "dev-qt/qtwayland:5" ;;
        apt:qt6-wayland) echo qt6-wayland ;; dnf:qt6-wayland) echo qt6-qtwayland ;; emerge:qt6-wayland) echo "dev-qt/qtwayland:6" ;;
        apt:python-gobject) echo python3-gi ;; dnf:python-gobject) echo python3-gobject ;; emerge:python-gobject) echo dev-python/pygobject ;;
        apt:gtk4-layer-shell) echo gir1.2-gtk4layershell-1.0 ;; dnf:gtk4-layer-shell) echo gtk4-layer-shell ;; emerge:gtk4-layer-shell) echo gui-libs/gtk4-layer-shell ;;
        apt:base-devel) echo build-essential ;; dnf:base-devel) echo "@development-tools" ;; emerge:base-devel) echo "" ;; slackpkg:base-devel) echo "" ;;
        emerge:lxqt-policykit) echo lxqt-base/lxqt-policykit ;; emerge:nm-connection-editor) echo net-misc/networkmanager ;; emerge:gnome-keyring) echo gnome-base/gnome-keyring ;;
        emerge:xdg-desktop-portal-wlr) echo gui-libs/xdg-desktop-portal-wlr ;; emerge:mpv-mpris) echo mpv-plugin/mpv-mpris ;;
        # firefox: NORMAL ver only, never ESR
        apt:firefox-bin|apt:firefox) echo firefox ;;
        dnf:firefox-bin|dnf:firefox) echo firefox ;;
        emerge:firefox-bin|emerge:firefox) echo www-client/firefox-bin ;;
        slackpkg:firefox-bin|slackpkg:firefox) echo mozilla-firefox ;;
        pacman:firefox-bin) echo firefox-bin ;;
        emerge:leafpad) echo app-editors/leafpad ;;
        *) echo "$p" ;;
    esac
}

pkg_installed() {
    local p="$1"
    case "$PM" in
        pacman) pacman -Qi "$p" &>/dev/null ;;
        apt) dpkg -s "$p" &>/dev/null ;;
        dnf) rpm -q "$p" &>/dev/null ;;
        emerge) command -v qlist >/dev/null 2>&1 && qlist -I "$p" &>/dev/null || ls -d /var/db/pkg/${p}-* /var/db/pkg/*/${p#*/}-* &>/dev/null ;;
        slackpkg) ls /var/log/packages/"${p}"-[0-9]* &>/dev/null ;;
        *) return 1 ;;
    esac
}

pkg_install_one() {
    local p="$1"
    case "$PM" in
        pacman) sudo pacman -S --noconfirm --needed "$p" ;;
        apt) sudo apt-get install -y "$p" ;;
        dnf) sudo dnf install -y "$p" ;;
        emerge) sudo emerge --ask=n "$p" ;;
        slackpkg) sudo slackpkg install "$p" ;;
        *) return 1 ;;
    esac
}

# --- AUR Helper Bootstrap (Arch only) ---
install_yay() {
    if command -v yay &>/dev/null; then
        echo -e "${green}yay is already installed.${nc}"; return 0
    fi
    echo -e "${blue}Installing yay (AUR helper)...${nc}"
    sudo pacman -S --noconfirm --needed git base-devel
    local tmpdir
    tmpdir=$(mktemp -d "${TMPDIR:-/tmp}/yay.XXXXXX")
    if git clone https://aur.archlinux.org/yay.git "$tmpdir/yay" && (cd "$tmpdir/yay" && makepkg -si --noconfirm --needed); then
        echo -e "${green}Successfully installed yay.${nc}"; rm -rf "$tmpdir"; return 0
    else
        echo -e "${red}Failed to install yay.${nc}"; rm -rf "$tmpdir"; return 1
    fi
}

# --- Dependency Checker Function ---
check_dependencies() {
    echo -e "${blue}[DEPENDENCY CHECK]${nc} Checking installed packages..."
    sleep 0.5
    detect_pm
    if [ -z "$PM" ]; then
        echo -e "${red}Unsupported distro/package manager.${nc} Install dependencies manually (see docs.md)."
        return 0
    fi
    echo -e "Detected package manager: ${green}$PM${nc}"

    local missing_pkg=() missing_aur=() manual=() pkg actual
    for pkg in "${dependencies[@]}"; do
        actual="$(map_pkg "$pkg")"
        [ -z "$actual" ] && { manual+=("$pkg (no package for $PM)"); continue; }
        pkg_installed "$actual" || missing_pkg+=("$actual")
    done
    for pkg in "${aur_dependencies[@]}"; do
        actual="$(map_pkg "$pkg")"
        [ -z "$actual" ] && { manual+=("$pkg (no package for $PM)"); continue; }
        if [ "$PM" = "pacman" ]; then pkg_installed "$actual" || missing_aur+=("$actual")
        else pkg_installed "$actual" || missing_pkg+=("$actual"); fi
    done

    if [ ${#missing_pkg[@]} -eq 0 ] && [ ${#missing_aur[@]} -eq 0 ]; then
        echo -e "${green}All dependencies are already installed!${nc}"; sleep 0.5; return
    fi

    echo -e "${yellow}Missing packages:${nc}"
    for pkg in "${missing_pkg[@]}"; do echo -e " - $pkg"; sleep 0.1; done
    for pkg in "${missing_aur[@]}"; do echo -e " - $pkg (AUR)"; sleep 0.1; done
    echo ""; sleep 0.5
    echo -e "${blue}Starting installation (best-effort)...${nc}"; sleep 0.5

    if [ "$PM" = "apt" ]; then sudo apt-get update -y || true; fi
    for pkg in "${missing_pkg[@]}"; do
        echo -e "Installing ${yellow}$pkg${nc}..."
        if pkg_install_one "$pkg"; then echo -e "${green}Successfully installed $pkg${nc}"
        else echo -e "${red}Failed to install $pkg (install manually if needed).${nc}"; manual+=("$pkg"); fi
        sleep 0.2
    done

    # Arch: make sure yay is installed, then install AUR packages (never firefox-esr)
    if [ "$PM" = "pacman" ] && { [ ${#missing_aur[@]} -gt 0 ] || ! command -v yay &>/dev/null; }; then
        install_yay
    fi
    if [ "$PM" = "pacman" ] && [ ${#missing_aur[@]} -gt 0 ]; then
        local aur_helper=""
        if command -v yay &>/dev/null; then aur_helper="yay"; elif command -v paru &>/dev/null; then aur_helper="paru"; fi
        if [ -z "$aur_helper" ]; then
            echo -e "${red}No AUR helper found. Install manually: ${missing_aur[*]}${nc}"; manual+=("${missing_aur[@]}")
        else
            for pkg in "${missing_aur[@]}"; do
                echo -e "Installing AUR package ${yellow}$pkg${nc} with $aur_helper..."
                if $aur_helper -S --noconfirm --needed "$pkg"; then echo -e "${green}Successfully installed $pkg${nc}"
                else echo -e "${red}Failed to install $pkg from AUR.${nc}"; manual+=("$pkg"); fi
                sleep 0.2
            done
        fi
    fi

    if [ ${#manual[@]} -gt 0 ]; then
        echo -e "${yellow}Manual attention (not installed / unavailable):${nc}"
        printf ' - %s\n' "${manual[@]}"
    fi
    # Loaf is not in distro repos/AUR; install via upstream script.
    install_loaf

    echo -e "${green}Dependency check finished.${nc}"
    echo "-------------------------------------------------"
    sleep 0.5
}

########################################
# --- Installation ---##################
########################################

# Ensure standard home directories exist
mkdir -p "$HOME"/{Desktop,Documents,Downloads,Music,Pictures,Videos,Projects}

check_dependencies

# --- Backup Section ---
echo -e "${yellow}Checking existing configurations...${nc}"
sleep 0.5
# Check if we actually need to backup anything
dirs_to_backup=()
for folder_path in "$source"/*; do
    folder_name=$(basename "$folder_path")
    if [ -d "$dest/$folder_name" ]; then
        dirs_to_backup+=("$folder_name")
    fi
done
if [ ${#dirs_to_backup[@]} -gt 0 ]; then
    echo -e "${blue}Existing configurations found. Creating backup...${nc}"
    sleep 0.5
    echo -e "Backup location: ${yellow}$backup_dir${nc}"
    mkdir -p "$backup_dir"
    sleep 0.5
    for folder_name in "${dirs_to_backup[@]}"; do
        echo -e "Backing up ${yellow}$folder_name${nc}..."
        mv "$dest/$folder_name" "$backup_dir/"
        sleep 0.5
    done
    echo -e "${green}Backup complete.${nc}"
else
    echo -e "${green}No existing configurations to backup.${nc}"
fi
echo "-------------------------------------------------"
sleep 0.5

# --- Config Copy Section ---
# Make sure config directory exist
mkdir -p "$dest"
echo -e "${yellow}Preparing to copy configurations...${nc}"
sleep 0.5
# Make .sh files executable inside source before copying
echo -e "${yellow}Making .sh files executable...${nc}"
find "$source" -name "*.sh" -type f -exec chmod +x {} +
sleep 0.5
echo -e "${yellow}Copying config files to $dest...${nc}"
cp -r "$source"/* "$dest/"
sleep 0.5
echo -e "${green}Configs copied successfully.${nc}"
echo "-------------------------------------------------"
sleep 0.5

# --- Font Installation Section ---
mkdir -p "$font_dest"
echo -e "Extracting fonts to ${yellow}$font_dest${nc}..."
tar -xJf "$font_source" -C "$font_dest"
sleep 0.5
echo -e "${blue}Updating font cache (this may take a moment)...${nc}"
fc-cache -fv >/dev/null 2>&1
echo -e "${green}Fonts installed and cache updated.${nc}"
echo "-------------------------------------------------"
sleep 0.5

# --- Cursor Installation Section ---
mkdir -p "$cursor_dest"
echo -e "Extracting cursor theme to ${yellow}$cursor_dest${nc}..."
tar -xJf "$cursor_source" -C "$cursor_dest"
sleep 0.5
echo -e "${green}Cursor theme installed.${nc}"
echo "-------------------------------------------------"
sleep 0.5

# --- Theme Installation Section ---
mkdir -p "$theme_dest"
echo -e "Copying labwc-theme to ${yellow}$theme_dest${nc}..."
tar -xJf "$theme_source" -C "$theme_dest"
sleep 0.5
echo -e "${green}Themes copied successfully.${nc}"
echo "-------------------------------------------------"
sleep 0.5

# --- Laptop Battery Indicator ---
is_laptop() {
    if ls /sys/class/power_supply/BAT* >/dev/null 2>&1; then
        return 0
    fi
    if [ -r /sys/class/dmi/id/chassis_type ]; then
        case "$(cat /sys/class/dmi/id/chassis_type)" in
            8|9|10|14) return 0 ;;
        esac
    fi
    return 1
}

enable_battery_indicator() {
    local bar_config="$HOME/.config/waybar/config.jsonc"
    if is_laptop && [ -f "$bar_config" ] && command -v python3 >/dev/null 2>&1; then
        if python3 - "$bar_config" <<'EOF'
import re, sys
p = sys.argv[1]
s = open(p).read()
m = re.search(r'("modules-right"\s*:\s*\[)(.*?)(\])', s, re.S)
if m and '"battery"' not in m.group(2):
    inner = m.group(2)
    if '"group/group-tools"' in inner and '"pulseaudio"' in inner:
        inner = inner.replace('"group/group-tools",', '"group/group-tools", "battery",', 1)
    else:
        inner = inner.rstrip() + ', "battery"'
    s = s[:m.start(2)] + inner + s[m.end(2):]
    open(p, 'w').write(s)
EOF
        then
            echo -e "${green}Laptop detected: battery indicator enabled in Waybar (icon only, hover for %).${nc}"
        fi
    fi
}
enable_battery_indicator

# --- Add user to groups
echo -e "${red}Adding user to groups...${nc}"
sleep 0.5
user=$(whoami)
# Add to input group
sudo usermod -aG input "$user"
echo -e "${green}Successfully added $user to 'input' group.${nc}"
sleep 0.5
# Add to seat group
sudo usermod -aG seat "$user"
echo -e "${green}Successfully added $user to 'seat' group.${nc}"

#########################################
# --- Post-Installation Setup ---########
#########################################

echo -e "${blue}[POST-INSTALLATION SETUP]${nc}"
sleep 1

# Wallpaper Path Input
echo "-------------------------------------------------"
echo -e "${yellow}Configure Wallpaper Directory${nc}"
echo -e "Enter the path to your wallpapers."
echo -e "If you leave this blank, it will default to: ${blue}/usr/share/backgrounds/${nc}"
read -p "Path: " user_wall_path

wall_script="$HOME/.config/rofi/wallselect/wallselect.sh"
default_path="/usr/share/backgrounds/"

# Validate input
if [[ -z "$user_wall_path" ]]; then
    final_wall_path="$default_path"
    echo -e "${blue}No input detected. Defaulting to: $final_wall_path${nc}"
else
    # Remove trailing slash if present for consistency
    final_wall_path="${user_wall_path%/}"
    # Add trailing slash back
    final_wall_path="$final_wall_path/"
    if [[ ! -d "$final_wall_path" ]]; then
        echo -e "${red}Warning: Directory does not exist!${nc} Setting to default to prevent errors."
        final_wall_path="$default_path"
    else
        echo -e "${green}Path accepted: $final_wall_path${nc}"
    fi
fi
if [[ -f "$wall_script" ]]; then
    sed -i "8s|.*|wall_dir=\"$final_wall_path\"|" "$wall_script"
    echo -e "${green}Updated wallpaper path in $wall_script${nc}"
else
    echo -e "${red}Error: $wall_script not found! Cannot update path.${nc}"
fi

# Copy archlinux-wallpaper images into the selected wallpaper directory
arch_bg_src="/usr/share/backgrounds/archlinux"
if [ -d "$arch_bg_src" ] && [ -d "$final_wall_path" ]; then
    echo -e "${yellow}Copying Arch Linux wallpapers into $final_wall_path ...${nc}"
    shopt -s nullglob
    arch_bgs=("$arch_bg_src"/*.png "$arch_bg_src"/*.jpg "$arch_bg_src"/*.jpeg)
    shopt -u nullglob
    if [ ${#arch_bgs[@]} -gt 0 ]; then
        if [ -w "$final_wall_path" ]; then
            cp "${arch_bgs[@]}" "$final_wall_path/" && echo -e "${green}Wallpapers copied.${nc}" || echo -e "${yellow}Some wallpapers could not be copied.${nc}"
        else
            sudo cp "${arch_bgs[@]}" "$final_wall_path/" && echo -e "${green}Wallpapers copied.${nc}" || echo -e "${yellow}Could not copy wallpapers (permission denied).${nc}"
        fi
    fi
fi
sleep 1

# Apply adw-gtk-theme
echo "-------------------------------------------------"
echo -e "${yellow}Applying adw-gtk-theme...${nc}"
bash "$HOME/.config/labwc/gtk.sh"
sleep 1

# Generate Desktop Menu
generate_menu() {
    echo "-------------------------------------------------"
    echo -e "${yellow}Generating Desktop Menu...${nc}"
    bash "$HOME/.config/labwc/menu-generator.sh"
}

# Background Services
background_services() {
    echo "-------------------------------------------------"
    echo -e "${yellow}Starting Background Services...${nc}"
    sleep 0.5
    echo "-------------------------------------------------"
    echo -e "${red} killing existing instances of wallpaper daemon, dunst and waybar...${nc}"
    killall -q -w awww-daemon swww-daemon dunst waybar
    # Run wallpaper daemon (awww preferred, swww fallback), dunst and waybar
    sleep 0.5
    echo -e "${yellow}Initializing wallpaper daemon, notification and waybar...${nc}"
    sleep 0.5
    if command -v awww-daemon >/dev/null 2>&1; then
        awww-daemon >/dev/null 2>&1 &
        echo -e "Started ${green}awww-daemon${nc}"
    elif command -v swww-daemon >/dev/null 2>&1; then
        swww-daemon >/dev/null 2>&1 &
        echo -e "Started ${green}swww-daemon${nc}"
    else
        echo -e "${yellow}No awww-daemon/swww-daemon found, skipping wallpaper daemon.${nc}"
    fi
    sleep 0.5
    dunst >/dev/null 2>&1 &
    echo -e "Started ${green}dunst${nc}"
    sleep 0.5
    waybar >/dev/null 2>&1 &
    echo -e "Started ${green}waybar${nc}"
    sleep 1

    # Device plugged audio
    echo "-------------------------------------------------"
    echo -e "${yellow}Starting Device Monitor in background...${nc}"
    bash ~/.config/labwc/device-monitor.sh >/dev/null 2>&1 &
    sleep 1
    # Idle device manager
    echo "-------------------------------------------------"
    echo -e "${yellow}Setting up Swayidle and Hyprlock...${nc}"
    swayidle -w \
        timeout 300 "~/.config/labwc/idle/brightness_ctrl.sh --fade-out" \
        resume "~/.config/labwc/idle/brightness_ctrl.sh --fade-in" \
        timeout 600 "loginctl lock-session" \
        timeout 1800 "systemctl suspend" \
        lock "~/.config/labwc/idle/lock_ctrl.sh" \
        before-sleep "~/.config/labwc/idle/sleep_ctrl.sh" \
        after-resume "~/.config/labwc/idle/brightness_ctrl.sh --fade-in" \
        >"$HOME/.config/labwc/idle/idle.log" 2>&1 &
}

# Check if labwc is running
if pgrep -x "labwc" >/dev/null; then
    echo -e "${green}labwc Session Detected${nc}"
    echo -e "${yellow}Refreshing Desktop...${nc}"
    background_services
    sleep 1
else
    generate_menu
    echo -e "${green}Setup Complete Enjoy....${nc}"
    exit 0
fi

# Generate Desktop Menu
generate_menu

# Set Desktop Wallpaper
echo "-------------------------------------------------"
echo -e "${yellow}Launching Wallpaper Selector...${nc}"
echo "Please select a wallpaper from the menu."
sleep 1
# Launches wallpaper selector
"$wall_script"

# Customize waybar
echo "-------------------------------------------------"
echo -e "${yellow}Customizing Waybar...${nc}"
waybar_script="$HOME/.config/waybar/scripts/waybar_customize.sh"
sleep 1
echo -e "${yellow}Choose waybar position:${nc}"
"$waybar_script"
sleep 1
echo -e "${yellow}Choose waybar style:${nc}"
sleep 1
"$waybar_script"

# Exit Prompt
echo "-------------------------------------------------"
echo -e "${red}IMPORTANT:${nc} Configuration is complete."
echo -e "To apply all changes, you should exit the current session."
read -p "Do you want to exit labwc now? (y/n): " exit_choice
if [[ "$exit_choice" == "y" || "$exit_choice" == "Y" ]]; then
    echo -e "${red}Exiting labwc...${nc}"
    sleep 5
    labwc --exit 2>/dev/null
else
    echo -e "${green}Installation finished. Please restart your session manually later.${nc}"
fi

exit 0
