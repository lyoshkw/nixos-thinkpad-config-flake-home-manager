{ config, inputs, pkgs, ... }:

let
  mangobar-patched = pkgs.stdenv.mkDerivation {
    pname = "mangobar";
    version = "0.1.1-hover-fix";
    src = ./../../local/mangobar-patch;

    nativeBuildInputs = with pkgs; [
      meson
      ninja
      pkg-config
      python3
      wayland-scanner
      wayland-protocols
    ];

    buildInputs = with pkgs; [
      cairo
      cjson
      fcft
      gdk-pixbuf
      libpulseaudio
      pango
      pixman
      systemd
      wayland
    ];

    meta.mainProgram = "mangobar";
  };
in
{
  imports = [
    inputs.mangobar.homeManagerModules.default
  ];

  home.packages = with pkgs; [
    bluez
    networkmanagerapplet
    blueman
    pavucontrol
    playerctl

    # Menu Tailscale (rofi) + lancement du systray, utilisés par mangobar.
    (writeShellApplication {
      name = "tailscale-menu";
      runtimeInputs = [ coreutils jq libnotify procps rofi tailscale wl-clipboard xdg-utils ];
      text = ''
        state() {
          if ! command -v tailscale >/dev/null 2>&1; then
            printf 'off'
            return
          fi
          case "$(tailscale status --json 2>/dev/null | jq -r '.BackendState // empty' 2>/dev/null)" in
            Running) printf 'ts' ;;
            NeedsLogin) printf 'login' ;;
            Stopped | NoState) printf 'off' ;;
            *) printf '?' ;;
          esac
        }

        ip4() {
          tailscale ip -4 2>/dev/null | head -n 1
        }

        exit_node() {
          tailscale status --json 2>/dev/null |
            jq -r '.ExitNodeStatus.TailscaleIPs[0] // empty' 2>/dev/null
        }

        exit_nodes() {
          tailscale status --json 2>/dev/null |
            jq -r '.Peer // {} | to_entries[] | select(.value.ExitNodeOption == true) | "\(.value.HostName)\t\(.value.TailscaleIPs[0])"' 2>/dev/null
        }

        systray() {
          command -v tailscale >/dev/null 2>&1 || return 0
          tailscale help 2>/dev/null | grep -q '^  systray' || return 0
          pgrep -f 'tailscale systray' >/dev/null 2>&1 && return 0
          tailscale systray >/dev/null 2>&1 &
        }

        exit_menu() {
          local current choice ip name
          current="$(exit_node)"
          local -a items=()
          if [ -n "$current" ]; then
            items+=("Désactiver l'exit node ($current)")
          fi
          while IFS=$'\t' read -r name ip; do
            [ -n "$ip" ] || continue
            [ "$ip" = "$current" ] && continue
            items+=("$name ($ip)")
          done < <(exit_nodes)
          if [ "''${#items[@]}" -eq 0 ]; then
            items=("Aucun exit node disponible")
          fi
          choice="$(printf '%s\n' "''${items[@]}" | rofi -dmenu -p 'Exit node')" || return 0
          case "$choice" in
            "Désactiver"*) tailscale set --exit-node= ;;
            "Aucun"*) return 0 ;;
            *)
              ip="''${choice##*\(}"
              ip="''${ip%)}"
              tailscale set --exit-node="$ip"
              ;;
          esac
        }

        menu() {
          local st choice ip
          st="$(state)"
          local -a items=()
          case "$st" in
            ts) items=("Déconnecter" "Exit node…" "Statut" "Copier l'IP" "Admin web" "Interface systray") ;;
            login) items=("Se connecter" "Statut" "Admin web" "Interface systray") ;;
            *) items=("Se connecter" "Statut" "Admin web") ;;
          esac
          choice="$(printf '%s\n' "''${items[@]}" | rofi -dmenu -p 'Tailscale')" || return 0
          case "$choice" in
            "Se connecter") tailscale up --accept-routes --accept-dns ;;
            "Déconnecter") tailscale down ;;
            "Exit node…") exit_menu ;;
            "Statut") tailscale status | rofi -dmenu -p 'Tailscale' ;;
            "Copier l'IP")
              ip="$(ip4)"
              if [ -n "$ip" ]; then
                printf '%s' "$ip" | wl-copy
                notify-send "Tailscale" "IP copiée : $ip"
              fi
              ;;
            "Admin web") xdg-open 'https://login.tailscale.com/admin/machines' >/dev/null 2>&1 & ;;
            "Interface systray") systray ;;
          esac
        }

        case "''${1:-status}" in
          status) state ;;
          menu) menu ;;
          systray) systray ;;
          *)
            echo "usage: tailscale-menu {status|menu|systray}" >&2
            exit 1
            ;;
        esac
      '';
    })
  ];

  services.mangobar = {
    enable = true;
    package = mangobar-patched;
    systemdTarget = "mango-session.target";

    settings = {
      layer = "top";
      height = 30;
      "buffer-scale" = 1;

      "modules-left" = [ "workspaces" ];

      "modules-center" = [ ];

      "modules-right" = [
        "custom/player"
        "pulseaudio"
        "custom/bluetooth"
        "network"
        "custom/kdeconnect"
        "tray"
        "battery"
        "clock#date"
        "clock#time"
      ];

      workspaces = {
        "hide-empty" = false;
        "overview-label" = "OVERVIEW";
        "on-click" = "activate";
        "on-click-right" = "toggle";
      };

      network = {
        format = "{icon}";
        "format-wifi" = "{icon}";
        "format-disconnected" = "{icon}";
        "on-click" =
          "env XDG_CONFIG_HOME=${config.home.homeDirectory}/.config/gtk-matugen-apps GTK_THEME=Breeze-Dark-Matugen nm-connection-editor";
      };

      "custom/bluetooth" = {
        exec = "bash -lc 'bluetoothctl show | grep -q \"Powered: yes\" && printf \"󰂯\" || printf \"󰂲\"'";
        interval = 5;
        format = "{}";
        "on-click" =
          "env XDG_CONFIG_HOME=${config.home.homeDirectory}/.config/gtk-matugen-apps GTK_THEME=Breeze-Dark-Matugen blueman-manager";
      };

      # Lecteur multimédia
      "custom/player" = {
        exec = "playerctl metadata --format '{{artist}} - {{title}}' 2>/dev/null || printf 'Aucun média'";
        interval = 2;
        format = "{}";
        "on-click" = "playerctl play-pause";
        "on-click-right" = "playerctl next";
        "on-click-middle" = "playerctl previous";
      };

      # KDE Connect
      "custom/kdeconnect" = {
        exec = "printf '󰄡'";
        interval = 60;
        format = "{}";
        "on-click" = "kdeconnect-app";
      };

      "pulseaudio" = {
    format = "{icon} {volume}%";
    format-muted = " {volume}%";
    icons = ["" "" "" "" "" "" "" ""];
    icon-bluetooth = "󰂯";
    scroll-step = 5;
    max-volume = 150;
      };


      # Batterie
      "battery" = {
        format = "{icon} {percent}% {ac}";
        icons = [ "󰂎" "󰁺" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰂂" "󰁹" ];
        icon-charging = "󰂄";
        icon-full = "󰁹";
        icon-ac = "";
        hide-on-ac = true;
      };

      "tray" = {
        icon-size = 16;
        spacing = 5;
      };
    };
  };

  systemd.user.services.cliphist = {
    Unit = {
      Description = "Clipboard history";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };

    Service = {
      ExecStart = "${pkgs.wl-clipboard}/bin/wl-paste --type text --watch ${pkgs.cliphist}/bin/cliphist store";
      Restart = "on-failure";
    };

    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}
