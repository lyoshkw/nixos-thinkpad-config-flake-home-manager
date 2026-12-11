{ pkgs, ... }:

{
  # Pas de CUDA sur le ThinkPad (Intel UHD 620).
  home.packages = [ pkgs.btop ];
}
