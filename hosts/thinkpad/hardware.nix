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

    # Drivers VAAPI : iHD (intel-media-driver) couvre Gen9+, libvdpau-va-gl
    # pour les applis VDPAU. Utile au décodage vidéo de LibreWolf/MPV.
    extraPackages = with pkgs; [
      intel-media-driver
      libvdpau-va-gl
    ];
  };

  # Gestion thermique : thermald refuse de démarrer sur ce T490
  # (« Unsupported cpu model or platform », dytc_lapmode). Le refroidissement
  # est géré par l'EC/BIOS Lenovo et HWP (intel_pstate), donc on le désactive.
  services.thermald.enable = false;
}
