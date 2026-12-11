{ ... }:

{
  programs.gamemode = {
    enable = true;

    settings = {
      custom = {
        start = "/etc/gamemode-performance";
        end = "/etc/gamemode-balance";
      };
    };
  };

  systemd.tmpfiles.rules = [
    "z /sys/devices/system/cpu/cpufreq/policy*/energy_performance_preference 0660 root gamemode -"
  ];

  environment.etc."gamemode-performance" = {
    mode = "0755";
    text = ''
      #!/bin/sh
      for policy in /sys/devices/system/cpu/cpufreq/policy*; do
        echo performance > "$policy/energy_performance_preference"
      done
    '';
  };

  environment.etc."gamemode-balance" = {
    mode = "0755";
    text = ''
      #!/bin/sh
      for policy in /sys/devices/system/cpu/cpufreq/policy*; do
        echo balance_performance > "$policy/energy_performance_preference"
      done
    '';
  };
}
