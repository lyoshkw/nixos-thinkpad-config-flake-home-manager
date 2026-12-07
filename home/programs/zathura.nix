{ pkgs, ... }:

{
  home.packages = [
    pkgs.zathura
  ];

  xdg.configFile."zathura/zathurarc".text = ''
    include ~/.config/zathura/matugenrc
  '';
}
