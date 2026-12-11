{ lib, ... }:

let
  # Auto-login Tailscale : branché dès que ce fichier chiffré existe.
  # Création (la clé vient de https://login.tailscale.com/admin/settings/keys) :
  #   sops secrets/tailscale.yaml
  #   # contenu clair : tailscale-authkey: tskey-auth-...
  # Puis `git add secrets/tailscale.yaml` (les flakes ne voient que le suivi git)
  # et rebuild. Rotation : remplacer la clé, puis `sudo tailscale logout` et
  # redémarrer tailscaled-autoconnect.service.
  tailscaleKeyFile = ../../secrets/tailscale.yaml;
in
{
  sops.secrets = lib.optionalAttrs (builtins.pathExists tailscaleKeyFile) {
    "tailscale-authkey" = {
      sopsFile = tailscaleKeyFile;
      key = "tailscale-authkey";
      mode = "0400";
    };
  };
}
