{ config, pkgs, ... }:

{
  networking.hostName = "Copland-OS";

  networking.networkmanager.enable = true;

  networking.networkmanager.wifi.backend = "wpa_supplicant";

  services.openssh.enable = true;

  networking.firewall = {
    allowedTCPPorts = [
      22
      3389
      53317
    ];

    allowedTCPPortRanges = [
      {
        from = 1714;
        to = 1764;
      }
    ];

    allowedUDPPortRanges = [
      {
        from = 1714;
        to = 1764;
      }
    ];
  };
}
