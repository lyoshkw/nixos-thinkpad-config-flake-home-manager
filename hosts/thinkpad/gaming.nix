{ pkgs, ... }:

{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = false;
  };

  environment.systemPackages = with pkgs; [
    # Gaming
    heroic
    mangohud
    protontricks
    gamescope
    protonplus

    # Émulation Nintendo
    dolphin-emu
    cemu
    azahar
    melonds
    eden
    dusklight

    # Jeux
    prismlauncher

    # Wine

    wineWow64Packages.full
    winetricks
  ];
}
