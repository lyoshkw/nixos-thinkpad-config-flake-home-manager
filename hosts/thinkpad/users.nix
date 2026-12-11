{ config, pkgs, ... }:
{
  users.users."lain" = {
    isNormalUser = true;
    description = "Lain";
    extraGroups = [ "networkmanager" "wheel" "uinput" "gamemode" ];
    shell = pkgs.fish;

  };
}
