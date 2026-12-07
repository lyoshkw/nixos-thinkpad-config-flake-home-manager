
{ inputs, ... }:
{
  programs.luciole = {
    enable = true;

    settings.browser = {
      color_scheme = "auto";
      view_mode = "grid";

      # Optimisations des performances
      show_drives = false;
      show_network = false;
      show_recent = false;
      calculate_folder_sizes = false;
    };
  };

  xdg.mimeApps.defaultApplications = {
    "inode/directory" = "luciole-file-manager.desktop";
  };

  home.file.".local/share/applications/luciole-file-manager.desktop".text = ''
    [Desktop Entry]
    Name=Luciole
    Comment=File Manager
    Exec=luciole %U
    Icon=luciole
    Type=Application
    Terminal=false
    Categories=System;FileTools;
    MimeType=inode/directory;
  '';
}
