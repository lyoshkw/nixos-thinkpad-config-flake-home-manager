#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 mugi (https://github.com/notmugi)
#
# Usage: matugen-generate.sh <light|dark> /path/to/image [--lightglass|--darkglass]
# Génère un schéma Material You depuis $image et l'applique via les templates
# déclarés dans config.toml. Les post_hooks gèrent l'intégration par application.

set -euo pipefail

GLASS_TINT=""

# Parse args: pull out --lightglass / --darkglass before positional args.
ARGS=()
for arg in "$@"; do
  case "$arg" in
  --lightglass) GLASS_TINT=light ;;
  --darkglass) GLASS_TINT=dark ;;
  *) ARGS+=("$arg") ;;
  esac
done
set -- "${ARGS[@]}"

MODE="${1:-}"
IMAGE="${2:-}"

if [[ -z "$MODE" || -z "$IMAGE" ]]; then
  echo "Usage: $0 <light|dark> /path/to/image [--lightglass|--darkglass]" >&2
  exit 1
fi
if [[ "$MODE" != "light" && "$MODE" != "dark" ]]; then
  echo "Mode must be 'light' or 'dark' (got: $MODE)" >&2
  exit 1
fi

# Mémoriser le mode pour les changements de fond déclenchés par Waypaper.
MODE_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/matugen/mode"
mkdir -p "$(dirname "$MODE_FILE")"
printf '%s\n' "$MODE" > "$MODE_FILE"

WALLPAPER_PATH="$(realpath -- "$IMAGE")"
[[ -f "$WALLPAPER_PATH" ]] || {
  echo "File not found: $WALLPAPER_PATH" >&2
  exit 1
}

LOG="$HOME/.cache/matugen-generate.log"
mkdir -p "$(dirname "$LOG")"

# Une seule génération Matugen à la fois.
exec 9>"$HOME/.cache/matugen-generate.lock"
flock 9

# Borner le log : d'anciens chemins /nix/store disparus l'ont fait grossir
# inutilement (~1 Mio). Au-delà d'1 Mio, on ne garde que les 2 000 dernières
# lignes pour conserver les erreurs récentes sans noyer le fichier.
# Fait sous le verrou pour éviter deux rotations concurrentes.
if [[ -f "$LOG" ]] && (( $(stat -c %s -- "$LOG" 2>/dev/null || echo 0) > 1048576 )); then
  tail -n 2000 -- "$LOG" >"$LOG.tmp" && mv "$LOG.tmp" "$LOG"
fi

# Exported so per-template post_hooks (pywalfox, gtk4, …) can branch on mode.
export KATUGEN_MODE="$MODE"
export KATUGEN_GLASS_TINT="$GLASS_TINT"

# Apply-queue: per-template post_hooks just append to this file instead of
# running inline. We flush them in parallel below, so the ~30 hooks finish
# in one short burst rather than a 2-3s sequential stutter.
KATUGEN_QUEUE="$(mktemp -t katugen-queue.XXXXXX)"
export KATUGEN_QUEUE
trap 'rm -f "$KATUGEN_QUEUE" "${KATUGEN_QUEUE}.lock"' EXIT

# Path to the helper that handles each app. Honour XDG_DATA_HOME.
APPLY_DST="${XDG_DATA_HOME:-$HOME/.local/share}/katugen/template-apply.sh"

# Limiter les hooks parallèles : les appels D-Bus restent raisonnables.
PARALLEL="${KATUGEN_PARALLEL:-4}"
if ! [[ "$PARALLEL" =~ ^[1-9][0-9]*$ ]]; then
  PARALLEL=4
fi
if (( PARALLEL > 4 )); then
  PARALLEL=4
fi

{
  echo "==== $(date -Iseconds) | mode=$MODE | image=$WALLPAPER_PATH ===="

  # --continue-on-error : un template ou un hook en échec ne doit pas annuler
  # tout le thème. --fallback-color fournit une couleur de secours si l'image
  # ne permet pas d'extraire une palette exploitable.
  # --source-color-index 0 sélectionne la couleur dominante sans prompt.
  matugen image \
    --continue-on-error \
    --fallback-color '#7f2831' \
    --mode "$MODE" \
    --type scheme-fidelity \
    --source-color-index 0 \
    "$WALLPAPER_PATH"

  # Update Rofi wallpaper preview
  ROFI_PREVIEW="$HOME/.cache/rofi-wallpaper-preview.png"
  mkdir -p "$HOME/.cache"

  if ! magick "$WALLPAPER_PATH" \
    -auto-orient \
    -resize '1600x250^' \
    -gravity center \
    -extent 1600x250 \
    -strip "$ROFI_PREVIEW"; then
    echo "⚠  Aperçu Rofi non généré (image illisible ?) : $ROFI_PREVIEW" >&2
  fi

  # Convertir les icônes wlogout après génération Matugen.
  WLOGOUT_ICONS="$HOME/.config/wlogout/icons"

  for name in lock logout suspend reboot shutdown; do
    svg="$WLOGOUT_ICONS/$name.svg"
    png="$WLOGOUT_ICONS/$name.png"
    if [[ -f "$svg" && ( ! -e "$png" || "$svg" -nt "$png" ) ]]; then
      if ! rsvg-convert -w 48 -h 48 -o "$png" "$svg"; then
        echo "⚠  Icône wlogout non convertie : $svg" >&2
      fi
    fi
  done

  # Flush the queued per-app applies in parallel. Each line is "<app>\t<mode>".
  if [ -s "$KATUGEN_QUEUE" ] && [ -x "$APPLY_DST" ]; then
    echo "-- flushing $(wc -l <"$KATUGEN_QUEUE") queued apply jobs (parallel=$PARALLEL)"
    # Tell the helper we're inside the flush so it actually runs the case
    # body instead of re-queueing.
    export KATUGEN_QUEUE_FLUSHING=1
    # xargs -P runs N workers in parallel, one queue line per invocation.
    # `tr` strips the tab so $1 = app, $2 = mode for the helper.
    tr '\t' ' ' <"$KATUGEN_QUEUE" |
      xargs -P "$PARALLEL" -r -I{} bash -c 'set -- $1; "$0" "$@"' "$APPLY_DST" {} ||
      true
    unset KATUGEN_QUEUE_FLUSHING
  fi

  # Le CSS Mangobar est déjà généré ; un seul redémarrage après les hooks.
  systemctl --user try-restart mangobar.service || true

  # KDE : appliquer le thème uniquement dans une session Plasma.
  if [[ "${XDG_CURRENT_DESKTOP:-}" == *KDE* ]] &&
    [[ -n "${KDE_FULL_SESSION:-}" ]] &&
    command -v plasma-apply-colorscheme >/dev/null 2>&1 &&
    command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file kdeglobals --group General --key ColorScheme ""
    plasma-apply-colorscheme matugen || true
  fi


  echo "Done."
} >>"$LOG" 2>&1
