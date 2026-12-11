#!/usr/bin/env bash
# Matugen est piloté par le fond d'écran défini dans Waypaper.
set -Eeuo pipefail

MONITOR="${1:-}"
WALLPAPER="${2:-}"

# Waypaper exécute post_command pour chaque sortie lors de --restore.
# Les autres écrans gardent leur fond indépendant sans relancer Matugen.
# La sortie qui pilote le thème est centralisée dans ~/.config/katugen/monitor
# (gérée par home/matugen.nix), avec la sortie de l'hôte comme valeur par défaut.
MONITOR_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/katugen/monitor"
TARGET_MONITOR="$(head -n1 "$MONITOR_FILE" 2>/dev/null || true)"
TARGET_MONITOR="${TARGET_MONITOR:-@defaultMonitor@}"
[[ "$MONITOR" == "$TARGET_MONITOR" ]] || exit 0

if [[ -z "$WALLPAPER" || ! -f "$WALLPAPER" ]]; then
  printf 'Waypaper/Matugen : image absente pour %s : %s\n' \
    "$MONITOR" "$WALLPAPER" >&2
  exit 1
fi

# Respecter le dernier mode utilisé (dark par défaut au premier lancement).
MODE_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/matugen/mode"
MODE="$(cat "$MODE_FILE" 2>/dev/null || true)"
[[ "$MODE" == "light" || "$MODE" == "dark" ]] || MODE=dark

# Lancer Matugen en arrière-plan pour ne pas bloquer Waypaper.
mkdir -p "$HOME/.cache"
nohup "$HOME/.local/bin/matugen-generate.sh" "$MODE" "$WALLPAPER" \
    >> "$HOME/.cache/matugen-background.log" 2>&1 </dev/null &
exit 0
