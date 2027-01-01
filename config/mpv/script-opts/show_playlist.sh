#!/bin/sh

mpv_socket="/tmp/modern_labwc_mpv.sock"

hide_osc() {
    socket=$1
    if [ -S "$socket" ]; then
        echo '{ "command": ["script-message-to", "modernz", "osc-hide"] }' | socat - "$socket" >/dev/null 2>&1
    fi
}

show_osc_playlist() {
    socket=$1
    if [ -S "$socket" ]; then
        echo '{ "command": ["script-message-to", "modernz", "menu-toggle", "playlist" ] }' | socat - "$socket" >/dev/null 2>&1
    fi
}

if [ -S "$mpv_socket" ]; then
    hide_osc "$mpv_socket"
    show_osc_playlist "$mpv_socket"
else
    echo "No relevant mpv processes running."
fi
