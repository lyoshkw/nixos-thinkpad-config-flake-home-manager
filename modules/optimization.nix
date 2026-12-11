{ ... }:

{
  # --- Nix store & build ---
  nix.settings = {
    auto-optimise-store = true;
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  nixpkgs.config.allowUnfree = true;

  services = {
    # --- SSD ---
    fstrim.enable = true;

    # --- Logs ---
    journald.settings.Journal = {
      SystemMaxUse = "200M";
      SystemMaxFileSize = "50M";
    };

    # --- Firmware ---
    fwupd.enable = true;
  };

  # --- Swap compressé ---
  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
  };

  # --- Stabilité mémoire ---
  boot.kernel.sysctl = {
    "vm.swappiness" = 10;
    "vm.vfs_cache_pressure" = 50;
  };

  systemd.oomd = {
    enable = true;
    enableRootSlice = true;
  };

  # --- Documentation ---
  documentation.nixos.enable = false;
  documentation.man.enable = true;

  # --- Réseau ---
  networking.nftables.enable = true;
}
