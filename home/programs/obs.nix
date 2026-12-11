{ pkgs, ... }:

{
  # Pas de CUDA sur le ThinkPad (Intel UHD 620) : obs-studio standard.
  programs.obs-studio = {
    enable = true;

    package = pkgs.obs-studio;

    plugins = with pkgs.obs-studio-plugins; [
      obs-pipewire-audio-capture
      obs-vkcapture
    ];
  };
}
