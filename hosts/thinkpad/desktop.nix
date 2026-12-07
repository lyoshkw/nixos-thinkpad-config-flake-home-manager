{config,lib,pkgs, ...}:

{
  services.xserver.enable = true;

  services.flatpak.enable = true;
  xdg.portal.config.mango."org.freedesktop.impl.portal.Inhibit" = lib.mkForce [ "none" ];

  services.xserver.xkb = {
    layout = "fr";
    variant = "";
  };

  console.keyMap = "fr";
}
