{ config, ... }:

let
  # Auto-login Tailscale : actif dès que le secret chiffré existe.
  tailscaleKeyFile = ../../secrets/tailscale.yaml;
in
{
  programs.fish.enable = true;

  security.pam.services.swaylock = {};

  programs.mtr.enable = true;

  services.gvfs.enable = true;

  services.avahi.enable = true;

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
    # Tant que le fichier n'existe pas, connexion manuelle (first login).
    authKeyFile =
      if builtins.pathExists tailscaleKeyFile
      then config.sops.secrets."tailscale-authkey".path
      else null;
  };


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
