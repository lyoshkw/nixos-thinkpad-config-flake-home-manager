{ config, pkgs, lib, ... }:

let
  # Le secret RKVM n'est plus stocké dans le store : il est lu depuis une
  # credential systemd (root:root 0600) puis injecté dans une config TOML
  # éphémère sous /run au démarrage du service.
  rkvmClient = pkgs.writeShellScript "rkvm-client-with-secret" ''
    set -euo pipefail
    cfg="$(mktemp /run/rkvm-client.XXXXXX)"
    chmod 600 "$cfg"
    trap 'rm -f "$cfg"' EXIT
    printf 'server = "%s"\ncertificate = "%s"\npassword = "%s"\n' \
      "192.168.0.47:5258" \
      "/etc/rkvm/certificate.pem" \
      "$(cat "$CREDENTIALS_DIRECTORY/rkvm-password")" > "$cfg"
    exec ${pkgs.rkvm}/bin/rkvm-client "$cfg"
  '';
in
{
  # ============================================================
  # RKVM
  # ThinkPad = client
  # Desktop = serveur
  # ============================================================

  services.rkvm.client = {
    enable = true;

    settings = {
      server = "192.168.0.47:5258";
      certificate = "/etc/rkvm/certificate.pem";
      # Valeur factice : le vrai secret est injecté au runtime par rkvmClient.
      password = "provided-by-systemd-credential";
    };
  };

  systemd.services.rkvm-client = {
    wantedBy = lib.mkForce [];
    restartIfChanged = false;
    stopIfChanged = false;

    serviceConfig = {
      Restart = lib.mkForce "no";
      LoadCredential = "rkvm-password:/etc/secrets/rkvm-password";
      ExecStart = lib.mkForce "${rkvmClient}";
    };
  };


  # ============================================================
  # SSHFS
  # Montage du /home du Desktop
  # ============================================================

  programs.fuse.userAllowOther = true;

  fileSystems."/mnt/desktop" = {
    device = "lain@192.168.0.47:/home/lain";
    fsType = "fuse.sshfs";

    options = [
      "_netdev"
      "noauto"
      "x-systemd.automount"
      "x-systemd.idle-timeout=600"

      "IdentityFile=${config.users.users.lain.home}/.ssh/id_mount_desktop"
      "StrictHostKeyChecking=accept-new"

      "allow_other"
      "reconnect"
    ];
  };
}