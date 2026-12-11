#!/usr/bin/env python3
"""Sélectionne le fond d'écran Waypaper associé à la sortie Matugen.

La sortie cible est lue depuis ~/.config/katugen/monitor (une ligne, ex.
« @defaultMonitor@ »). Le script privilégie cette sortie, puis retombe sur le
premier fond valide afin que Waypaper reste utilisable si la configuration change.
"""

import configparser
import os
import sys

DEFAULT_MONITOR = "@defaultMonitor@"


def target_monitor() -> str:
    config_home = os.environ.get("XDG_CONFIG_HOME", os.path.expanduser("~/.config"))
    path = os.path.join(config_home, "katugen", "monitor")
    try:
        with open(path, encoding="utf-8") as handle:
            lines = [line.strip() for line in handle if line.strip()]
    except OSError:
        return DEFAULT_MONITOR
    return lines[0] if lines else DEFAULT_MONITOR


def main() -> int:
    waypaper = (
        sys.argv[1]
        if len(sys.argv) > 1
        else os.path.expanduser("~/.config/waypaper/config.ini")
    )

    config = configparser.ConfigParser(interpolation=None)
    if not config.read(waypaper):
        print(f"Config Waypaper introuvable : {waypaper}", file=sys.stderr)
        return 1

    monitors = [
        item.strip()
        for item in config.get("Settings", "monitors", fallback="").splitlines()
        if item.strip()
    ]
    wallpapers = [
        os.path.expanduser(item.strip())
        for item in config.get("Settings", "wallpaper", fallback="").splitlines()
        if item.strip()
    ]

    candidates = [
        (monitor, wallpaper)
        for monitor, wallpaper in zip(monitors, wallpapers)
        if os.path.isfile(wallpaper)
    ]

    wanted = target_monitor()
    for monitor, wallpaper in candidates:
        if monitor == wanted:
            print(wallpaper)
            return 0

    if candidates:
        print(candidates[0][1])
        return 0

    print("Aucun fond valide dans la config Waypaper", file=sys.stderr)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
