{ ... }:

{
  # Intel AX210 : Bluetooth classique + Bluetooth Low Energy
  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;

      settings = {
        General = {
          # https://www.reddit.com/r/NixOS/comments/1ch5d2p/comment/lkbabax/
          # for pairing bluetooth controller
          JustWorksRepairing = "always";
          Class = "0x000100";

          # Préserve la compatibilité avec les appareils classiques et BLE
          ControllerMode = "dual";

          # Confidentialité Bluetooth
          Privacy = "device";

          # Connexions entrantes plus rapides
          FastConnectable = true;

          # Fonctions supplémentaires, notamment la batterie
          Experimental = true;
        };

        Policy = {
          # Active automatiquement les contrôleurs Bluetooth détectés
          AutoEnable = true;
        };
      };
    };

    # Prise en charge de certains périphériques d'entrée
    uinput.enable = true;

    # Pilote pour les manettes Xbox Bluetooth compatibles
    xpadneo.enable = true;
  };

  boot.extraModprobeConfig = ''
    options bluetooth disable_ertm=1
  '';
}
