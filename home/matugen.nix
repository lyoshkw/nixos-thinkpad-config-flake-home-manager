{ config, monitors, pkgs, ... }:

let
  # `gsettings` lit un cache compilé (gschemas.compiled) ; le paquet
  # gsettings-desktop-schemas ne le fournit pas. On le génère pour que
  # template-apply.sh puisse réellement appliquer le thème GTK.
  gsettingsSchemas = pkgs.runCommand "matugen-gsettings-schemas" {
    nativeBuildInputs = [ pkgs.glib.dev ];
  } ''
    mkdir -p "$out"
    cp -r ${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}/glib-2.0 "$out/"
    chmod -R u+w "$out"
    glib-compile-schemas "$out/glib-2.0/schemas"
  '';

  matugenConfigDir = pkgs.runCommand "matugen-config" { } ''
    mkdir -p "$out"
    cp -r ${./matugen}/. "$out/"
    chmod -R u+w "$out"

    substitute "$out/config.toml" "$out/config.toml.tmp" \
      --replace-fail '@HOME@' '${config.home.homeDirectory}' \
      --replace-fail '@TEMPLATES@' "$out/templates"

    mv "$out/config.toml.tmp" "$out/config.toml"
  '';

  # Le script est généré avec la sortie principale de l'hôte.
  waypaperMatugen = pkgs.replaceVars ./scripts/waypaper-matugen.sh {
    defaultMonitor = monitors.primary.name;
  };
in

{
  xdg.configFile."matugen" = {
    source = matugenConfigDir;
    recursive = true;
    force = true;
  };

  # Moniteur dont le fond pilote le thème (waypaper-matugen.sh et
  # swaylock-matugen). Défini par hôte via my.monitors.primary.
  xdg.configFile."katugen/monitor".text = "${monitors.primary.name}\n";

  home = {
    file = {
      ".local/share/katugen/template-apply.sh" = {
        source = ./scripts/template-apply.sh;
        executable = true;
        force = true;
      };

      ".local/bin/matugen-generate.sh" = {
        source = ./scripts/matugen-generate.sh;
        executable = true;
        force = true;
      };

      ".local/bin/starship-matugen" = {
        source = ./scripts/starship-matugen;
        executable = true;
        force = true;
      };

      ".local/bin/waypaper-matugen" = {
        source = waypaperMatugen;
        executable = true;
        force = true;
      };
    };

    packages = with pkgs; [
      adw-gtk3
      gsettings-desktop-schemas
      imagemagick
      libnotify
      librsvg
      matugen
    ];

    # Permet à `gsettings` de trouver les schémas GNOME sans dépendre du
    # profil système (le thème GTK est appliqué par template-apply.sh).
    sessionVariables.GSETTINGS_SCHEMA_DIR = "${gsettingsSchemas}/glib-2.0/schemas";

    activation.prepareMangobarStyle = ''
      mkdir -p "$HOME/.config/mangobar"
      if [ -L "$HOME/.config/mangobar/style.css" ]; then
        rm "$HOME/.config/mangobar/style.css"
      fi
    '';
  };
}
