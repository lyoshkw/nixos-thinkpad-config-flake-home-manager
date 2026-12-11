{config,lib,pkgs, ...}:

{
  # Écran interne du T490 (1920x1080) + sortie HDMI éventuelle.
  # Les autres champs (taille, position, scale) viennent des défauts de
  # modules/monitors.nix.
  my.monitors = {
    primary = {
      name = "eDP-1";
      refresh = "59,96";
    };

    secondary = {
      name = "HDMI-A-1";
      x = 1920;
    };
  };

  services.xserver.enable = true;

  services.flatpak.enable = true;
  xdg.portal.config.mango."org.freedesktop.impl.portal.Inhibit" = lib.mkForce [ "none" ];

  # Même intégration du portail d'écran que le desktop, avec le clavier fr.
  systemd.user.services.xdg-desktop-portal-wlr = {
    path = with pkgs; [
      slurp
      rofi
    ];
    environment.XDPW_PERSIST_MODE = "transient";
  };

  services.xserver.xkb = {
    layout = "fr";
    variant = "";
  };

  console.keyMap = "fr";
}
