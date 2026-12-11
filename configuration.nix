{ ... }:

{
  system.stateVersion = "26.05";

  # Moins d'écritures inutiles sur le NVMe (Samsung 980).
  fileSystems."/".options = [ "noatime" ];
}
