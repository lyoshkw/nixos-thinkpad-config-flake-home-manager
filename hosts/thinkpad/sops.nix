{ pkgs, lib, ... }:

let
  # Auto-login Tailscale : branché dès que ce fichier chiffré existe.
  tailscaleKeyFile = ../../secrets/tailscale.yaml;
in
{
  sops = {
    # Fichier chiffré contenant les secrets (voir .sops.yaml).
    defaultSopsFile = ../../secrets/rkvm.yaml;

    secrets = {
      # L'identité age par défaut est la clé SSH hôte ed25519
      # (/etc/ssh/ssh_host_ed25519_key), grâce à services.openssh.enable.
      "rkvm-password" = { };
    } // lib.optionalAttrs (builtins.pathExists tailscaleKeyFile) {
      "tailscale-authkey" = {
        sopsFile = tailscaleKeyFile;
        key = "tailscale-authkey";
        mode = "0400";
      };
    };
  };

  # Outils pour éditer/rotater les secrets.
  environment.systemPackages = [
    pkgs.sops
    pkgs.age
    pkgs.ssh-to-age
  ];
}
