{ config, pkgs, inputs, monitors, ... }:

{
  imports = [
    inputs.mangowm.hmModules.mango

    inputs.luciole.homeModules.default

    # PROGRAMS

    ./programs/icons.nix
    ./programs/librewolf.nix
    ./programs/mako.nix
    ./programs/git.nix
    ./programs/foot.nix
    ./programs/fish.nix
    ./programs/starship.nix
    ./programs/fastfetch.nix
    ./programs/rofi.nix
    ./programs/btop.nix
    ./programs/luciole.nix
    ./programs/zathura.nix
    ./programs/cava.nix
    ./programs/vesktop.nix
    ./programs/zed.nix
    ./programs/cli-tools.nix
    ./programs/obs.nix
    ./programs/mangobar.nix
    ./programs/wlogout.nix
    ./programs/neovim.nix

    # DESKTOP

    ./desktop/mango.nix
    ./desktop/session-services.nix

    # THEME

    ./matugen.nix
  ];

  home = {
    username = "lain";
    homeDirectory = "/home/lain";

    stateVersion = "26.05";
    enableNixpkgsReleaseCheck = false;

    sessionVariables.EDITOR = "zeditor";

    packages = with pkgs; [
      libnotify
      firefoxpwa
      patchelf

      # APPLICATIONS
    ];

    file = {
      ".local/share/applications/blueman-matugen.desktop".text = ''
        [Desktop Entry]
        Name=Bluetooth Manager Matugen
        Exec=/home/lain/.local/bin/blueman-manager-matugen
        Icon=blueman
        Type=Application
        Terminal=false
        Categories=System;
      '';

      ".local/share/applications/network-editor-matugen.desktop".text = ''
        [Desktop Entry]
        Name=Network Connections Matugen
        Exec=/home/lain/.local/bin/nm-connection-editor-matugen
        Icon=preferences-system-network
        Type=Application
        Terminal=false
        Categories=System;
      '';

      ".local/share/applications/pavucontrol-matugen.desktop".text = ''
        [Desktop Entry]
        Name=Volume Control Matugen
        Exec=/home/lain/.local/bin/pavucontrol-matugen
        Icon=audio-volume-high
        Type=Application
        Terminal=false
        Categories=AudioVideo;
      '';

      ".local/bin/blueman-manager-matugen" = {
        source = ./scripts/blueman-manager-matugen;
        executable = true;
        force = true;
      };

      ".local/bin/nm-connection-editor-matugen" = {
        source = ./scripts/nm-connection-editor-matugen;
        executable = true;
        force = true;
      };

      ".local/bin/pavucontrol-matugen" = {
        source = ./scripts/pavucontrol-matugen;
        executable = true;
        force = true;
      };

      ".local/bin/glass-opacity" = {
        source = ./scripts/glass-opacity;
        executable = true;
        force = true;
      };

      ".local/bin/screenshot-area" = {
        text = ''
          #!/usr/bin/env bash
          set -euo pipefail

          dir="$HOME/Images/Screenshots"
          mkdir -p "$dir"

          geometry="$(slurp)" || exit 0
          [[ -n "$geometry" ]] || exit 0

          grim -g "$geometry" \
            "$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
        '';
        executable = true;
      };
    };
  };

  programs.home-manager.enable = true;

  # La sortie qui pilote le thème est définie par hôte (my.monitors.primary).
  xdg.configFile."waypaper/config.ini" = {
    force = true;
    text = ''
      [Settings]
      language = fr
      backend = swww
      folder = ~/Images/wallpapers
      monitors = ${monitors.primary.name}
      wallpaper = ${config.home.homeDirectory}/Images/wallpapers/wallhaven-jedgo5.jpg
      show_path_in_tooltip = True
      fill = fill
      sort = name
      color = #FFFFFF
      subfolders = False
      all_subfolders = False
      show_hidden = False
      show_gifs_only = False
      zen_mode = False
      post_command = read -d \\'\\' fixed <<< "$wallpaper"; ${config.home.homeDirectory}/.local/bin/waypaper-matugen "$monitor" "$fixed" >> ${config.home.homeDirectory}/.cache/waypaper-matugen.log 2>&1
      number_of_columns = 3
      swww_transition_type = any
      swww_transition_step = 63
      swww_transition_angle = 0
      swww_transition_duration = 2
      swww_transition_fps = 60
      mpvpaper_sound = False
      mpvpaper_options =
      use_xdg_state = True
      stylesheet = ${config.home.homeDirectory}/.config/waypaper/style.css
      keybindings = ~/.config/waypaper/keybindings.ini
    '';
  };

  # SPOTIFY / SPICETIFY

  programs.spicetify =
    let
      spicePkgs = inputs.spicetify.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      enable = true;

      enabledExtensions = with spicePkgs.extensions; [
        adblockify
        hidePodcasts
        shuffle
      ];

      theme = spicePkgs.themes.default;
    };
}
