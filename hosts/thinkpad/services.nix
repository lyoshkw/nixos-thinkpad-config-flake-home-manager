{ config, ... }:

{
  programs.fish.enable = true;

  security.pam.services.swaylock = {};

  programs.mtr.enable = true;

  services.gvfs.enable = true;

  services.avahi.enable = true;

  # Bus i2c accessible (capteurs, touchpad, ddcutil…).
  hardware.i2c.enable = true;

  # Tailscale via le module réutilisable my.tailscale.
  # "client" suffit sur un laptop : accepte les routes/exit nodes, sans
  # annoncer de routes ni activer l'IP forwarding (réservé à "server"/"both").
  my.tailscale = {
    enable = true;
    operator = "lain";
    useRoutingFeatures = "client";
    acceptRoutes = true;
    acceptDns = true;

    # Auto-login : secrets/tailscale.yaml → /run/secrets/tailscale-authkey.
    # Tant que le secret n'existe pas, premier login manuel :
    #   sudo tailscale up --accept-routes --accept-dns
    # puis le secret prend le relais au prochain rebuild.
    authKeyFile =
      if config.sops.secrets ? "tailscale-authkey"
      then config.sops.secrets."tailscale-authkey".path
      else null;
  };

  # Le module commun n'applique accept-routes/accept-dns qu'au premier
  # `tailscale up` avec auth key. On les rend persistants via tailscaled-set
  # pour qu'ils valent aussi avant/après un login manuel.
  services.tailscale.extraSetFlags = [
    "--accept-routes=true"
    "--accept-dns=true"
    "--hostname=thinkpad"
  ];


  programs.mango = {
    enable = true;
    addLoginEntry = true;
  };

  programs.nh = {
  enable = true;

  clean = {
    enable = true;
    extraArgs = "--keep-since 4d --keep 3";
  };

  flake = "/etc/nixos";
};
}
