{ config, pkgs, ... }:
{
  users.users."lain" = {
    isNormalUser = true;
    description = "Lain";
    extraGroups = [ "networkmanager" "wheel" ];
    shell = pkgs.fish;

  };
}
