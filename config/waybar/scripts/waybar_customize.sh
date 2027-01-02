#!/bin/bash

# Define the target CSS file and the Rofi themes to use
waybar_config_dir="$HOME/.config/waybar"
waybar_config="$waybar_config_dir/config.jsonc"
waybar_css="$waybar_config_dir/style.css"
waybar_css_dir="$waybar_config_dir/colors/"
waybar_layout_dir="$waybar_config_dir/layouts/"
change_alpha="$waybar_config_dir/scripts/alpha_changer.py"

# rofi menu styles
rofi_vertical_menu="$HOME/.config/rofi/vertical_style_menu.rasi"
rofi_horizontal_menu="$HOME/.config/rofi/horizontal_menu.rasi"

# --- Main Menu ---
main_options="Style\nColor_scheme"
main_choice=$(echo -e "$main_options" | rofi -dmenu -mesg "<b>Waybar Customize</b>" -theme "$rofi_horizontal_menu")

# Rofi launchers
clip="$HOME/.config/rofi/clipboard/clipboard.rasi"
clip_img="$HOME/.config/rofi/clipboard/clipboard_img.rasi"
networkmanager="$HOME/.config/rofi/networkmanager/list.rasi"
# nowplaying styles
nowplay_style_dir="$HOME/.config/rofi/nowplaying/styles"

rofi_position() {
    local loc_val=""
    local off_val=""

    # change rofi position based on bar's position
    case "$1" in
    top)
        loc_val="northeast"
        off_val="5px"
        ;;
    bottom)
        loc_val="southeast"
        off_val="-5px"
        ;;
    *)
        return 1
        ;;
    esac

    local files=("$clip" "$clip_img" "$networkmanager" "$nowplay_style_dir"/*.rasi)

    # Loop through files and apply sed
    for file in "${files[@]}"; do
        if [[ -f "$file" ]]; then            
            sed -i \
                -e "s/^\s*location:.*/    location:                    $loc_val;/g" "$file" \
                -e "s/^\s*y-offset:.*/    y-offset:                    $off_val;/g" "$file"
        fi
    done
}

bar_position() {
    position_options="top\nbottom"
    selected_position=$(echo -e "$position_options" | rofi -dmenu -mesg "<b>Select Position</b>" -theme "$rofi_horizontal_menu")

    if [ -n "$selected_position" ]; then
        # Changes bar position
        sed -i "s/^\s*\"position\":.*/      \"position\": \"${selected_position}\",/" "$waybar_config"
        # Changes rofi position
        rofi_position "$selected_position"

        # Killall Waybar
        killall waybar >/dev/null &
        sleep 0.2
        # Changes directory to home as opening filemanage eg a file manager will open ~/.config/waybar/scripts as home directory.
        cd "$HOME"
        waybar --log-level off &>/dev/null &
        notify-send "Waybar Position Changed to $selected_position"
    fi
}

bar_style_menu() {
    layout_options=$(find "$waybar_layout_dir" -maxdepth 1 -type f -name "*.css" -printf "%f\n" | sort | sed 's/\.css$//')
    style_options="Bar Position\nTransparency\n$layout_options"
    selected_option=$(echo -e "$style_options" | rofi -dmenu -mesg "<b>Select Options</b>" -theme "$rofi_vertical_menu" \
        -theme-str 'listview { lines: 7;}')

    case "$selected_option" in
    "Bar Position")
        bar_position
        ;;
    "Transparency")
        if ! python3 -c "import gi; gi.require_version('Gtk','4.0'); gi.require_version('Gtk4LayerShell','1.0')" >/dev/null 2>&1; then
            notify-send "Waybar Alpha" "Missing deps for alpha slider (python-gobject + gtk4-layer-shell)." 2>/dev/null || true
            echo "Missing python-gobject/gtk4-layer-shell for alpha_changer.py"
        else
            python3 "$change_alpha"
        fi
        ;;
    *)
        if [ -n "$selected_option" ]; then
            sed -i "s|@import \"layouts/.*\";|@import \"layouts/${selected_option}.css\";|" "$waybar_css"
        fi
        ;;
    esac
}

# --- Handle the choice with a case statement ---
case "$main_choice" in
"Style")
    bar_style_menu
    ;;

"Color_scheme")
    # Dynamically find all .css files in the colors directory
    color_files=$(find "$waybar_css_dir" -maxdepth 1 -type f -name "*.css" -printf "%f\n" | sort | sed 's/\.css$//')
    # Shows wallpaer color at top of list
    color_options="wallpaper\n$color_files"
    selected_color=$(echo -e "$color_options" | rofi -dmenu -mesg "<b>Select Color Scheme</b>" -theme "$rofi_vertical_menu" \
    -theme-str 'window {height: 90%;} element {border-radius: 8px 0px 0px 8px;} listview { lines: 8; scrollbar: true;}')

    if [ -n "$selected_color" ]; then
        sed -i "s|@import \"colors/.*\";|@import \"colors/${selected_color}.css\";|" "$waybar_css"
    fi
    ;;
*)
    exit 0
    ;;
esac
