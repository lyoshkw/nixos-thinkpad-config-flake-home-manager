{ config, pkgs, ... }:

let
  # Les templates sont référencés par des chemins relatifs dans config.toml :
  # Matugen les résout depuis le dossier du fichier de configuration. Cela évite
  # de figer dans la config un chemin /nix/store/...-source qui peut disparaître
  # lors d'un garbage collection après un changement de flake.
  matugenConfigDir = pkgs.runCommand "matugen-config" { } ''
    mkdir -p "$out"
    cp -r ${./matugen}/. "$out/"
    chmod -R u+w "$out"
    rm -f "$out"/templates/*.bak

    substitute "$out/config.toml" "$out/config.toml.tmp" \
      --replace-fail '@HOME@' '${config.home.homeDirectory}'

    mv "$out/config.toml.tmp" "$out/config.toml"
  '';

  # gsettings-desktop-schemas place son cache compilé sous
  # share/gsettings-schemas/<nom>/glib-2.0/schemas (et non directement dans
  # share/glib-2.0/schemas). On expose ce dossier via GSETTINGS_SCHEMA_DIR pour
  # que le hook gtk puisse réellement lire/écrire color-scheme et gtk-theme.
  gsettingsSchemas = pkgs.runCommand "katugen-gsettings-schemas" { } ''
    mkdir -p "$out"
    ln -s ${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/gsettings-desktop-schemas-*/glib-2.0/schemas "$out/schemas"
  '';
in
{

  xdg.configFile."matugen" = {
    source = matugenConfigDir;
    recursive = true;
    force = true;
  };

  # Sortie Waypaper qui pilote le thème. Doit correspondre au monitor_rule de
  # home/desktop/mango.nix et à ~/.config/waypaper/config.ini.
  xdg.configFile."katugen/monitor".text = "eDP-1\n";

  home.file = {
    ".local/bin/waypaper-monitor" = {
      source = ./scripts/waypaper-monitor.py;
      executable = true;
      force = true;
    };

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
      source = ./scripts/waypaper-matugen.sh;
      executable = true;
      force = true;
    };
  };

  home.packages = with pkgs; [
    matugen
    adw-gtk3
    gsettings-desktop-schemas
    libnotify
    glib
    imagemagick
    librsvg
  ];

  # Nécessaire pour que le hook gtk trouve les schémas GNOME (sinon
  # `gsettings list-schemas` ne renvoie aucun schéma sur Mango).
  home.sessionVariables.GSETTINGS_SCHEMA_DIR = "${gsettingsSchemas}/schemas";

  home.activation.prepareMangobarStyle = ''
    mkdir -p "$HOME/.config/mangobar"
    if [ -L "$HOME/.config/mangobar/style.css" ]; then
      rm "$HOME/.config/mangobar/style.css"
    fi
  '';
}
