{ lib, pkgs, monitors, ... }:

let
  # Le script Python est généré avec la sortie principale de l'hôte.
  waypaperMonitor = pkgs.replaceVars ../scripts/waypaper-monitor.py {
    defaultMonitor = monitors.primary.name;
  };

  monitorRule = m:
    "name:^${m.name}$,width:${toString m.width},height:${toString m.height},refresh:${m.refresh},x:${toString m.x},y:${toString m.y},scale:${m.scale}${lib.optionalString m.primary ",primary:1"}";
in

{
  home.packages = with pkgs; [
    grim
    slurp
    satty
    wl-clip-persist
    wl-clipboard
    cliphist
    (pkgs.writeShellScriptBin "swww" ''
      exec ${pkgs.awww}/bin/awww "$@"
    '')
    (pkgs.writeShellScriptBin "swww-daemon" ''
      set -eu

      if ${pkgs.awww}/bin/awww query >/dev/null 2>&1; then
        exit 0
      fi

      lock="''${XDG_RUNTIME_DIR:-/tmp}/awww-waypaper.lock"

      ${pkgs.util-linux}/bin/flock -n "$lock" \
        ${pkgs.awww}/bin/awww-daemon &

      launcher=$!
      attempt=0

      while [ "$attempt" -lt 50 ]; do
        if ${pkgs.awww}/bin/awww query >/dev/null 2>&1; then
          exit 0
        fi

        if ! kill -0 "$launcher" 2>/dev/null; then
          wait "$launcher" 2>/dev/null || true
          launcher=""
        fi

        ${pkgs.coreutils}/bin/sleep 0.1
        attempt=$((attempt + 1))
      done

      if ${pkgs.awww}/bin/awww query >/dev/null 2>&1; then
        exit 0
      fi

      echo "Erreur : impossible de démarrer awww-daemon." >&2
      exit 1
    '')

    wlogout
    waypaper
    swayidle
  ];

  programs.swaylock = {
    enable = true;
    package = pkgs.swaylock-effects;

    settings = {
      color = "1e1e2e";
      inside-color = "313244";
      ring-color = "89b4fa";
      key-hl-color = "a6e3a1";
      line-color = "313244";
      separator-color = "45475a";
      text-color = "cdd6f4";
      inside-clear-color = "f9e2af";
      inside-ver-color = "89b4fa";
      inside-wrong-color = "f38ba8";
      show-failed-attempts = true;
      indicator-radius = 100;
      indicator-thickness = 10;
    };
  };

  home.file.".local/bin/swaylock-matugen" = {
    executable = true;

    text = ''
                #!/usr/bin/env bash
                set -euo pipefail

                THEME="$HOME/.config/swaylock/matugen.conf"
                WAYPAPER="$HOME/.config/waypaper/config.ini"


                WALLPAPER="$(${pkgs.python3}/bin/python3 ${waypaperMonitor} "$WAYPAPER")"


                if [[ ! -f "$THEME" ]]; then
                  echo "Thème Matugen introuvable : $THEME" >&2
                  exit 1
                fi

                if [[ ! -f "$WALLPAPER" ]]; then
                  echo "Fond Waypaper introuvable : $WALLPAPER" >&2
                  exit 1
                fi

                exec ${pkgs.swaylock-effects}/bin/swaylock \
                  -f \
                  -C "$THEME" \
                  --image "$WALLPAPER"
    '';
  };

  services.swayidle = {
    enable = true;

    timeouts = [
      {
        timeout = 3600;
        command = "/home/lain/.local/bin/swaylock-matugen";
      }
      {
        timeout = 7200;
        command = "${pkgs.systemd}/bin/systemctl suspend";
      }
    ];

    events = {
      before-sleep = "/home/lain/.local/bin/swaylock-matugen";
    };
  };

  wayland.windowManager.mango = {
    enable = true;

    settings = {
      xkb_rules_layout = "fr";

      source_optional = [
        "/home/lain/.config/mango/matugen.conf"
      ];

      # Moniteurs définis par hôte via my.monitors (modules/monitors.nix).
      # Le moniteur principal doit correspondre à ~/.config/katugen/monitor
      # (utilisé par Matugen et swaylock).
      monitor_rule = map monitorRule [
        monitors.primary
        monitors.secondary
      ];

      # Layouts
      circle_layout = "dwindle,tile,monocle,scroller";

      # Dwindle par défaut sur tous les tags
      tag_rule = [
        "id:*,layout_name:dwindle"
      ];

      # Fenêtres flottantes
      window_rule = [
        "is_floating:1,app_id:waypaper"
        "is_floating:1,app_id:blueman-manager"
        "is_floating:1,app_id:nm-connection-editor"
        "is_floating:1,app_id:pavucontrol"
      ];

      # Effets de fenêtre
      blur = 1;
      blur_layer = 1;
      blur_optimized = 1;
      blur_params_num_passes = 2;
      blur_params_radius = 5;
      blur_params_noise = 0.02;
      blur_params_brightness = 0.9;
      blur_params_contrast = 0.9;
      blur_params_saturation = 1.2;

      focused_opacity = 1.0;
      unfocused_opacity = 1.0;

      # Animation Configuration (support type: zoom, slide)
      # tag_animation_direction: 1-horizontal, 0-vertical
      animations = 1;
      layer_animations = 1;

      animation_type_open = "slide";
      animation_type_close = "slide";

      animation_fade_in = 1;
      animation_fade_out = 1;
      tag_animation_direction = 1;

      zoom_initial_ratio = 0.4;
      zoom_end_ratio = 0.8;

      fade_in_begin_opacity = 0.5;
      fade_out_begin_opacity = 0.8;

      animation_duration_move = 500;
      animation_duration_open = 400;
      animation_duration_tag = 350;
      animation_duration_close = 200;
      animation_duration_focus = 0;

      animation_curve_open = "0.46,1.0,0.29,1";
      animation_curve_move = "0.46,1.0,0.29,1";
      animation_curve_tag = "0.46,1.0,0.29,1";
      animation_curve_close = "0.08,0.92,0,1";
      animation_curve_focus = "0.46,1.0,0.29,1";

      animation_curve_opacity_fade_out = "0.5,0.5,0.5,0.5";
      animation_curve_opacity_fade_in = "0.46,1.0,0.29,1";

      bind = [
        # Applications
        "SUPER,t,spawn,foot"
        "SUPER,d,spawn,discord"
        "SUPER,w,spawn,librewolf"
        "SUPER,a,spawn,heroic"
        "SUPER,z,spawn,steam"
        "SUPER,v,spawn,zeditor"
        "SUPER,o,spawn,obs"
        "SUPER,s,spawn,spotify"
        "SUPER,e,spawn,luciole"
        "SUPER,y,spawn,/home/lain/Documents/app/YouTube-Music-3.12.0.appimage"
        "SUPER,l,spawn,wlogout -b 5"
        "SUPER+CTRL,l,spawn,/home/lain/.local/bin/swaylock-matugen"

        # Fond d'écran
        "SUPER+SHIFT,a,spawn,waypaper"

        # Profil d'alimentation TLP (notification via mako)
        "SUPER,b,spawn,/home/lain/.local/bin/tlp-cycle"

        # Captures d'écran
        "SUPER+SHIFT,s,spawn_shell,grim -g \"$(slurp)\" - | wl-copy"
        "SUPER+SHIFT,x,spawn_shell,mkdir -p \"$HOME/Images/Screenshots\" && grim -g \"$(slurp)\" - | tee \"$HOME/Images/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png\" | wl-copy"

        # Fenêtres
        "SUPER,q,killclient"
        "SUPER,f,togglefullscreen"
        "SUPER+SHIFT,SPACE,togglefloating"
        "SUPER,n,switch_layout"
        "SUPER,g,toggleoverview"
        "SUPER+SHIFT,r,reload_config"

        # switch window focus
        "SUPER,Tab,focusstack,next"
        "ALT,Left,focusdir,left"
        "ALT,Right,focusdir,right"
        "ALT,Up,focusdir,up"
        "ALT,Down,focusdir,down"

        # move window
        "SUPER+SHIFT,Up,move_client,up"
        "SUPER+SHIFT,Down,move_client,down"
        "SUPER+SHIFT,Left,move_client,left"
        "SUPER+SHIFT,Right,move_client,right"

        # resizewin
        "CTRL+SHIFT,Up,resizewin,+0,-50"
        "CTRL+SHIFT,Down,resizewin,+0,+50"
        "CTRL+SHIFT,Left,resizewin,-50,+0"
        "CTRL+SHIFT,Right,resizewin,+50,+0"

        # Changer d'espace
        "SUPER+CTRL,left,viewtoleft"
        "SUPER+CTRL,right,viewtoright"
        "SUPER+CTRL+SHIFT,left,tagtoleft"
        "SUPER+CTRL+SHIFT,right,tagtoright"

        "SUPER,1,view,1"
        "SUPER,2,view,2"
        "SUPER,3,view,3"
        "SUPER,4,view,4"
        "SUPER,5,view,5"
        "SUPER,6,view,6"
        "SUPER,7,view,7"
        "SUPER,8,view,8"
        "SUPER,9,view,9"

        # Volume
        "NONE,XF86AudioRaiseVolume,spawn,wpctl set-volume @DEFAULT_SINK@ 5%+"
        "NONE,XF86AudioLowerVolume,spawn,wpctl set-volume @DEFAULT_SINK@ 5%-"
        "NONE,XF86AudioMute,spawn,wpctl set-mute @DEFAULT_SINK@ toggle"

        # Multimédia
        "NONE,XF86AudioPlay,spawn,playerctl play-pause"
        "NONE,XF86AudioNext,spawn,playerctl next"
        "NONE,XF86AudioPrev,spawn,playerctl previous"
      ];

      bindr = [
        "SUPER,Super_L,spawn,/home/lain/.local/bin/rofi-launcher"
      ];

      # Mouse Button Bindings
      mousebind = [
        "SUPER,btn_left,moveresize,curmove"
        "NONE,btn_middle,togglemaximizescreen,0"
        "SUPER,btn_right,moveresize,curresize"
      ];

      # Cursor Theme
      cursor_size = 24;
      cursor_theme = "volantes_cursors";

      # Layout Master-Stack
      new_is_master = 1;
      default_master_factor = 0.55;
      default_master_count = 1;
      smart_gaps = 0;

      # Layout Dwindle
      dwindle_smart_split = 0;
      dwindle_drop_simple_split = 1;
      dwindle_manual_split = 0;
      dwindle_horizontal_split = 1;
      dwindle_vertical_split = 1;
      dwindle_preserve_split = 0;

      # Scroller Layout Setting
      scroller_structs = 10;
      scroller_default_proportion = 0.95;
      scroller_focus_center = 1;
      scroller_prefer_center = 1;
      edge_scroller_pointer_focus = 1;
      scroller_default_proportion_single = 1.0;
      scroller_proportion_preset = "0.5,0.8,1.0";

      # Layout Monocle
      monocle_tab_mode = 1;
      monocle_no_border = 0;
      monocle_no_gap = 0;

      # Layout Deck
      deck_tab_mode = 1;

      # Overview
      hotarea_size = 10;
      enable_hotarea = 0;
      overview_gap_inner = 5;
      overview_gap_outer = 30;
      overcircle_center_ratio = 0.5;

      # mouse
      # need relogin to make it apply
      mouse_natural_scrolling = 0;

      # Divers
      no_border_when_single = 0;
      border_px = 3;
      gap_inner_horizontal = 5;
      gap_inner_vertical = 5;
      gap_outer_horizontal = 10;
      gap_outer_vertical = 10;
      axis_bind_apply_timeout = 100;
      focus_on_activate = 1;
      idle_inhibit_ignore_visible = 0;
      idle_inhibit_when_fullscreen = 0;
      sloppy_focus = 1;
      warp_cursor = 1;
      focus_cross_monitor = 0;
      focus_direction_only_zone_overlap = 1;
      focus_cross_tag = 0;
      enable_floating_snap = 0;
      snap_distance = 30;
      float_full_to_top = 0;
      drag_tile_to_tile = 1;
    };
    autostart_sh = ''
      systemctl --user import-environment MANGO_INSTANCE_SIGNATURE

      AWWW="${pkgs.awww}/bin/awww"
      AWWW_DAEMON="${pkgs.awww}/bin/awww-daemon"
      WAYPAPER="${pkgs.waypaper}/bin/waypaper"

      # Démarrage du daemon.
      if ! "$AWWW" query >/dev/null 2>&1; then
        "$AWWW_DAEMON" >> "$HOME/.cache/awww-daemon.log" 2>&1 &
        for attempt in {1..50}; do
          "$AWWW" query >/dev/null 2>&1 && break
          sleep 0.2
        done
      fi

      # Restauration des fonds.
      if "$AWWW" query >/dev/null 2>&1; then
        pkill -x swaybg 2>/dev/null || true
        "$WAYPAPER" --restore >> "$HOME/.cache/waypaper-restore.log" 2>&1 &
      else
        echo "Erreur : daemon awww indisponible" >&2
      fi

      pgrep -x mako >/dev/null || mako &

      # Interface système Tailscale : une seule instance, seulement si la
      # sous-commande existe dans cette version. setsid la détache de la
      # session Mango pour qu'elle survive à la fin du script d'autostart.
      if command -v tailscale >/dev/null 2>&1 &&
        tailscale help 2>/dev/null | grep -q '^  systray' &&
        ! pgrep -f 'tailscale systray' >/dev/null 2>&1; then
        setsid tailscale systray >> "$HOME/.cache/tailscale-systray.log" 2>&1 &
      fi
    '';
  };
}
