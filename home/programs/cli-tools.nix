{ pkgs, ... }:

{
  home.packages = with pkgs; [
    bat
    fff
    ripgrep
    tldr
    fzf
    fd
    nix-output-monitor
    nixfmt
    wlr-randr
    statix
    deadnix
    restic
    nix-tree
    iperf3
    smartmontools
    pciutils
    lm_sensors
  ];
}
