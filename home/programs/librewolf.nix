{ pkgs, ... }:

{
  programs.librewolf = {
    enable = true;

    # Connecteur natif FirefoxPWA
    nativeMessagingHosts = [ pkgs.firefoxpwa ];

    languagePacks = [ "fr" ];

    profiles.default = {
      isDefault = true;

      settings = {
        "intl.locale.requested" = "fr,en-US";
        "intl.accept_languages" = "fr-fr, fr, en-us, en";
        "spellchecker.dictionary" = "fr-moderne";
      };
    };
  };
}
