{ pkgs, ... }:

{
  home.packages = with pkgs; [
    rofi
    imagemagick
  ];

  # Lanceur Rofi minimal
  home.file.".local/bin/rofi-launcher" = {
    executable = true;
    text = ''
      #!${pkgs.bash}/bin/bash
      exec ${pkgs.rofi}/bin/rofi -show drun "$@"
    '';
  };

  xdg.configFile = {
    "rofi/themes/waybar-style.rasi" = {
      force = true;

      # Thème principal
      text = ''
        configuration {
          modi: "drun,run";
          font: "Libertinus Mono 12";
          show-icons: false;
          drun-display-format: "{name}";
          hover-select: false;
        }

        @import "~/.config/rofi/colors.rasi"

        /* Fenêtre principale */
        window {
          location: center;
          anchor: center;
          width: 38%;
          height: 54%;
          border: 1px;
          border-color: @selected;
          border-radius: 0px;
          background-color: @background;
          transparency: "real";
        }

        /* Conteneur */
        mainbox {
          orientation: vertical;
          children: [ "inputbar", "message", "listview" ];
          background-color: transparent;
          spacing: 12px;
          margin: 0px;
          padding: 16px;
        }

        /* Bandeau avec fond d'écran */
        inputbar {
          children: [ "textbox-prompt-colon", "entry" ];
          orientation: horizontal;
          spacing: 12px;
          padding: 34px 24px;
          margin: 0px;
          border-radius: 20px;
          background-image: url("~/.cache/rofi-wallpaper-preview.png", both);
          background-color: @background;
          text-color: @text;
        }

        textbox-prompt-colon {
          expand: false;
          str: "⌕";
          padding: 12px;
          border-radius: 12px;
          background-color: @shade-bg;
          text-color: @text;
        }

        entry {
          expand: true;
          cursor: text;
          placeholder: "Rechercher une application...";
          placeholder-color: @foreground;
          padding: 12px 16px;
          border-radius: 12px;
          background-color: @shade-bg;
          text-color: @text;
        }

        /* Grille des applications */
        listview {
          columns: 2;
          lines: 6;
          cycle: true;
          dynamic: true;
          scrollbar: false;
          layout: vertical;
          reverse: false;
          fixed-height: true;
          fixed-columns: true;
          background-color: transparent;
          text-color: @text;
          spacing: 8px;
          margin: 0px;
          padding: 0px;
        }

        /* Applications */
        element {
          padding: 9px 12px;
          border-radius: 8px;
          background-color: @shade-bg;
          text-color: @text;
        }

        element normal.normal,
        element alternate.normal,
        element normal.active,
        element alternate.active,
        element normal.urgent,
        element alternate.urgent {
          background-color: @shade-bg;
          text-color: @text;
        }

        element selected,
        element selected.normal,
        element selected.active,
        element selected.urgent {
          background-color: @selected;
          text-color: @background;
        }

        element-text {
          background-color: transparent;
          text-color: inherit;
        }
      '';
    };

    # Configuration principale
    "rofi/config.rasi".text = ''
      @theme "~/.config/rofi/themes/waybar-style.rasi"
    '';

    # Thème indépendant pour les menus contextuels
    "rofi/dmenu.rasi".text = ''
      @import "~/.config/rofi/colors.rasi"

      configuration {
        font: "Libertinus Mono 11";
        show-icons: false;
      }

      window {
        width: 32%;
        location: center;
        anchor: center;
        border: 1px;
        border-color: @selected;
        border-radius: 14px;
        background-color: @background;
        padding: 8px;
      }

      mainbox {
        children: [ inputbar, listview ];
        background-color: transparent;
        spacing: 8px;
        padding: 8px;
      }

      inputbar {
        children: [ prompt, entry ];
        spacing: 8px;
        padding: 10px;
        border-radius: 8px;
        background-color: @shade-bg;
        text-color: @text;
      }

      prompt {
        text-color: @selected;
      }

      entry {
        background-color: transparent;
        text-color: @text;
        placeholder: "Rechercher...";
        placeholder-color: @foreground;
      }

      listview {
        columns: 1;
        lines: 7;
        fixed-height: true;
        spacing: 4px;
        background-color: transparent;
      }

      /* Applications du menu contextuel */
      element {
        padding: 9px 12px;
        border-radius: 8px;
        background-color: @shade-bg;
        text-color: @text;
      }

      element normal.normal,
      element alternate.normal,
      element normal.active,
      element alternate.active,
      element normal.urgent,
      element alternate.urgent {
        background-color: @shade-bg;
        text-color: @text;
      }

      element selected,
      element selected.normal,
      element selected.active,
      element selected.urgent {
        background-color: @selected;
        text-color: @background;
      }

      element-text {
        background-color: transparent;
        text-color: inherit;
      }
    '';

    # Sélecteur de partage d'écran
    "xdg-desktop-portal-wlr/mango".text = ''
      [screencast]
      chooser_type=dmenu
      chooser_cmd=${pkgs.rofi}/bin/rofi -dmenu -config /home/lain/.config/rofi/dmenu.rasi -i -no-custom -p "Partager écran"
    '';
  };
}
