{ config, pkgs, ... }:

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.systemd-boot.editor = false;
  boot.loader.systemd-boot.consoleMode = "max";

  boot.loader.timeout = 3;

  boot.consoleLogLevel = 3;

  boot.kernelParams = [
    "quiet"
    "splash"
  ];

  boot.kernelModules = [ "i2c-dev" ];

  boot.plymouth.enable = true;
  boot.plymouth.theme = "nixos-bgrt";
  boot.plymouth.themePackages = [
    pkgs.nixos-bgrt-plymouth
  ];


  services.displayManager.ly = {
    enable = true;
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;

}
