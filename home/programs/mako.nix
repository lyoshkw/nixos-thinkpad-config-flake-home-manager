{ ... }:

{
  services.mako = {
    enable = true;

    settings = {
      font = "Libertinus Mono 11";
      padding = "14,20";
      width = 350;
      height = 120;
      default-timeout = 5000;
      layer = "overlay";
      anchor = "top-right";
      border-size = 2;
      border-radius = 4;
      include = "~/.config/mako/themes/matugen";
    };
  };
}
