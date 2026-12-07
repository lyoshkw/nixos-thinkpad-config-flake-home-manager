{ config, pkgs, ... }:
{
  # Impression
  services.printing.enable = false;

  # Lecteur d'empreintes digitales
  services.fprintd.enable = true;

  # Firmware & microcode CPU
  hardware.enableRedistributableFirmware = true;

  # Accélération graphique (VAAPI, décodage vidéo matériel — pertinent pour l'Intel UHD 620)
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Gestion thermique
  services.thermald.enable = true;
}
