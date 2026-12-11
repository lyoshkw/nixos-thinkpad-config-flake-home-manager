{ lib, ... }:

let
  monitorType = lib.types.submodule {
    options = {
      name = lib.mkOption {
        type = lib.types.str;
        description = "Nom Wayland de la sortie (ex. eDP-1, DP-2, HDMI-A-1).";
      };

      width = lib.mkOption {
        type = lib.types.int;
        default = 1920;
        description = "Largeur en pixels.";
      };

      height = lib.mkOption {
        type = lib.types.int;
        default = 1080;
        description = "Hauteur en pixels.";
      };

      refresh = lib.mkOption {
        type = lib.types.str;
        default = "60";
        description = "Fréquence de rafraîchissement (chaîne, pour supporter « 59,96 »).";
      };

      x = lib.mkOption {
        type = lib.types.int;
        default = 0;
        description = "Position horizontale dans le layout.";
      };

      y = lib.mkOption {
        type = lib.types.int;
        default = 0;
        description = "Position verticale dans le layout.";
      };

      scale = lib.mkOption {
        type = lib.types.str;
        default = "1";
        description = "Facteur d'échelle (chaîne, ex. « 1 » ou « 1.25 »).";
      };

      primary = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Marque cette sortie comme primaire.";
      };
    };
  };
in
{
  options.my.monitors = {
    primary = lib.mkOption {
      type = monitorType;
      default = {
        name = "DP-2";
        primary = true;
      };
      description = ''
        Sortie principale : pilote le thème Matugen/Waypaper et la règle
        Mango « primary ». Les valeurs par défaut correspondent au desktop.
      '';
    };

    secondary = lib.mkOption {
      type = monitorType;
      default = {
        name = "HDMI-A-1";
        x = 1920;
      };
      description = "Sortie secondaire (règle Mango).";
    };
  };
}
