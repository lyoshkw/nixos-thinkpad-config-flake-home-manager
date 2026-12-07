{ config, pkgs, ... }:

{
  # --- Nix store & build ---
  nix.settings.auto-optimise-store = true;
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.problems.handlers."gtk+".broken = "warn";

  # --- SSD ---
  services.fstrim.enable = true;

  # --- Swap compressé ---
  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
  };

  # --- Gestion mémoire ---
  boot.kernel.sysctl = {
    "vm.swappiness" = 15;
    "vm.vfs_cache_pressure" = 50;
  };

  systemd.oomd.enable = true;

  # --- Logs ---
  services.journald.settings.Journal = {
    SystemMaxUse = "200M";
    SystemMaxFileSize = "50M";
  };

  # --- Documentation ---
  documentation.nixos.enable = false;
  documentation.man.enable = true;

  # --- Réseau ---
  networking.nftables.enable = true;

  # --- Firmware ThinkPad ---
  services.fwupd.enable = true;

  # --- Nix moderne ---
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
}
