{ config, pkgs, lib, ... }:

let
  # On remplace le mot de passe par le placeholder sops ; le fichier TOML
  # final est rendu à l'activation dans /run/secrets/rendered/.
  rkvmSettings = config.services.rkvm.client.settings // {
    password = config.sops.placeholder."rkvm-password";
  };

  rkvmConfig = (pkgs.formats.toml { }).generate "rkvm-client.toml" rkvmSettings;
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
      # Valeur factice : remplacée à l'exécution par le secret sops.
      password = "placeholder";
    };
  };

  # Le mot de passe vient de secrets/rkvm.yaml (chiffré avec sops-nix).
  sops.secrets."rkvm-password" = { };

  sops.templates."rkvm-client.toml" = {
    content = builtins.readFile rkvmConfig;
    owner = "root";
    mode = "0400";
    restartUnits = [ "rkvm-client.service" ];
  };

  systemd.services.rkvm-client = {
    wantedBy = lib.mkForce [];
    restartIfChanged = false;
    stopIfChanged = false;

    serviceConfig = {
      Restart = lib.mkForce "no";
      ExecStart = lib.mkForce "${config.services.rkvm.package}/bin/rkvm-client ${config.sops.templates."rkvm-client.toml".path}";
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