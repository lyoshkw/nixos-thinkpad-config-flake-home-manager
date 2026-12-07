{ config, pkgs, ... }:

{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = false;
  };

  environment.systemPackages = with pkgs; [
    # ==============================
    # Gaming
    # ==============================

    heroic
    mangohud
    protontricks
    gamescope
    protonplus

    # --- Wine ---
    wineWow64Packages.full
    winetricks

  ];
}
