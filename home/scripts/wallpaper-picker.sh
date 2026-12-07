#!/usr/bin/env bash
set -euo pipefail

WALL_DIR="$HOME/Images/wallpapers"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/mango"
STATE_FILE="$STATE_DIR/wallpaper"

main() {
    local selected wallpaper

    selected=$(
        find "$WALL_DIR" -type f \
            \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) \
            -printf '%P\n' |
        sort |
        rofi -dmenu -config "$HOME/.config/rofi/dmenu.rasi" -i -p "Fond d'écran > "
    ) || return 0

    [[ -n "$selected" ]] || return 0

    wallpaper="$WALL_DIR/$selected"
    [[ -f "$wallpaper" ]] || return 1

    mkdir -p "$STATE_DIR"

    local mode_file="${XDG_CACHE_HOME:-$HOME/.cache}/matugen/mode"
    local mode
    mode="$(cat "$mode_file" 2>/dev/null || true)"
    [[ "$mode" == "light" || "$mode" == "dark" ]] || mode=dark
    "$HOME/.local/bin/matugen-generate.sh" "$mode" "$wallpaper"

    pkill -x swaybg || true
    swaybg -i "$wallpaper" -m fill >/dev/null 2>&1 &

    printf '%s\n' "$wallpaper" > "$STATE_FILE"

    systemctl --user try-restart mangobar.service
}

if ! main; then
    notify-send -u critical "Fond d'écran" \
        "Impossible d'appliquer le fond d'écran."
    exit 1
fi
