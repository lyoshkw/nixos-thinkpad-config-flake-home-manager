{ config, pkgs, ... }:

{
  # GSettings persistant pour les applications GTK (session MangoWC).
  programs.dconf.enable = true;

  environment.systemPackages = with pkgs; [
    glib # fournit la commande gsettings
    gsettings-desktop-schemas # schémas org.gnome.desktop.interface
    spotify # music
    thunderbird # email
    unzip # zip
    unrar-free # for .rar
    sshfs # ssh
    rkvm # virtual kvm
    proton-vpn # vpn
    bitwarden-desktop # password manager
    nomacs # images
    mpv # media player
    libva-utils # vainfo : vérifier le décodage VAAPI
    matugen # color
    volantes-cursors # cursors
    pkgs.fetch # 3D fastfetch
    adwsteamgtk # steam theme
    nvtop # for gpu
    config.boot.kernelPackages.cpupower # for cpu
    localsend # send files to nearby devices
    appimage-run # for appimage
    python3 # python3
    gcc # GNU compiler
    nextcloud-client # server cloud drive
    scrcpy # android cast
    gimp
    krita
    opencode
    # --- KDE ---
    kdePackages.kdeconnect-kde # for phone
    kdePackages.kdenlive # video editor
  ];
}
