{ config, pkgs, ... }:

{
  # TLP gère déjà les profils et les seuils de charge du ThinkPad ;
  # power-profiles-daemon entre en conflit avec lui, donc il reste désactivé
  # sur ce laptop (contrairement au desktop).
  services.power-profiles-daemon.enable = false;
  services.auto-cpufreq.enable = false;

  # Gestion de l'énergie et batterie
  services.upower.enable = true;

  # Fermeture du capot : suspension, sauf en station d'accueil.
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
  };

  services.tlp = {
    enable = true;
    pd.enable = true;

    settings = {
      # Processeur : secteur
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 100;
      CPU_BOOST_ON_AC = 1;
      CPU_HWP_DYN_BOOST_ON_AC = 1;

      # Processeur : batterie
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 20;
      CPU_BOOST_ON_BAT = 0;
      CPU_HWP_DYN_BOOST_ON_BAT = 0;

      # Profil matériel Lenovo
      PLATFORM_PROFILE_ON_AC = "performance";
      PLATFORM_PROFILE_ON_BAT = "low-power";

      # Gestion de l'énergie PCIe
      RUNTIME_PM_ON_AC = "auto";
      RUNTIME_PM_ON_BAT = "auto";

      # Wi-Fi
      WIFI_PWR_ON_AC = "off";
      WIFI_PWR_ON_BAT = "on";

      # Préserver la batterie
      START_CHARGE_THRESH_BAT0 = 80;
      STOP_CHARGE_THRESH_BAT0 = 85;
    };
  };
}
