# Menu de déconnexion wlogout — layout et icônes.
# Les couleurs et le style sont générés par Matugen dans style.css.
{ config, ... }:
{
  xdg.configFile."wlogout/layout" = {
    force = true;
    text = ''
      {
          "label" : "lock",
          "action" : "${config.home.homeDirectory}/.local/bin/swaylock-matugen",
          "text" : "Verrouiller",
          "keybind" : "l"
      }
      {
          "label" : "logout",
          "action" : "loginctl terminate-user $USER",
          "text" : "Quitter",
          "keybind" : "q"
      }
      {
          "label" : "suspend",
          "action" : "systemctl suspend",
          "text" : "Veille",
          "keybind" : "v"
      }
      {
          "label" : "reboot",
          "action" : "systemctl reboot",
          "text" : "Redémarrer",
          "keybind" : "r"
      }
      {
          "label" : "shutdown",
          "action" : "systemctl poweroff",
          "text" : "Éteindre",
          "keybind" : "e"
      }
    '';
  };
}
