{ pkgs, ... }:

{
  home.packages = [
    pkgs.cava
  ];

  xdg.configFile."cava/config".text = ''
    [color]
    theme = "matugen"
  '';
}
