{ config, pkgs, ... }:

{
  programs.fish.enable = true;

  security.pam.services.swaylock = {};

  programs.mtr.enable = true;

  services.gvfs.enable = true;

  services.avahi.enable = true;

  services.tailscale.enable = true;


  programs.mango = {
    enable = true;
    addLoginEntry = true;
  };

  programs.nh = {
  enable = true;

  clean = {
    enable = true;
    extraArgs = "--keep-since 4d --keep 3";
  };

  flake = "/etc/nixos";
};
}
