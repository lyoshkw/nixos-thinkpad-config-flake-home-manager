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
in
{

  xdg.configFile."matugen" = {
    source = matugenConfigDir;
    recursive = true;
    force = true;
  };

  home.file.".local/share/katugen/template-apply.sh" = {
    source = ./scripts/template-apply.sh;
    executable = true;
    force = true;
  };

  home.file.".local/bin/matugen-generate.sh" = {
    source = ./scripts/matugen-generate.sh;
    executable = true;
    force = true;
  };

  home.packages = [ pkgs.librsvg pkgs.imagemagick ];


  home.file.".local/bin/starship-matugen" = {
    source = ./scripts/starship-matugen;
    executable = true;
    force = true;
  };

  home.file.".local/bin/waypaper-matugen" = {
    source = ./scripts/waypaper-matugen.sh;
    executable = true;
    force = true;
  };

  home.activation.prepareMangobarStyle = ''
    mkdir -p "$HOME/.config/mangobar"
    if [ -L "$HOME/.config/mangobar/style.css" ]; then
      rm "$HOME/.config/mangobar/style.css"
    fi
  '';
}
