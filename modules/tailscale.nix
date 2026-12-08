{ config, lib, ... }:

# Module réutilisable Tailscale.
# - Host laptop : useRoutingFeatures = "client" (accepter les routes/exit nodes).
# - Host routeur/exit node : "server" (active l'IP forwarding) ou "both".
let
  cfg = config.my.tailscale;
in
{
  options.my.tailscale = {
    enable = lib.mkEnableOption "Tailscale";

    operator = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "lain";
      description = ''
        Utilisateur local autorisé à piloter Tailscale sans sudo
        (tailscale set --operator=...).
      '';
    };

    useRoutingFeatures = lib.mkOption {
      type = lib.types.enum [ "none" "client" "server" "both" ];
      default = "none";
      description = ''
        Fonctionnalités de routage Tailscale. "client" accepte les routes et
        exit nodes et assouplit le reverse path filtering ; "server" active
        l'IP forwarding pour annoncer des routes ; "both" cumule les deux.
      '';
    };

    acceptRoutes = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Accepter les routes et exit nodes annoncés par le tailnet.";
    };

    acceptDns = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Utiliser MagicDNS (résolution des noms du tailnet).";
    };

    authKeyFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      example = "/run/secrets/tailscale-authkey";
      description = ''
        Fichier contenant une auth key Tailscale. Si défini, Tailscale se
        connecte automatiquement au démarrage (tailscaled-autoconnect).
        À fournir via sops-nix plutôt qu'en clair.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    services.tailscale = {
      enable = true;
      openFirewall = true;

      inherit (cfg) useRoutingFeatures authKeyFile;

      # --operator rend le CLI utilisable sans sudo.
      extraSetFlags = lib.optional (cfg.operator != null) "--operator=${cfg.operator}";

      # Appliqués par tailscaled-autoconnect quand une auth key est fournie.
      extraUpFlags =
        lib.optional cfg.acceptRoutes "--accept-routes"
        ++ lib.optional cfg.acceptDns "--accept-dns"
        ++ lib.optional (cfg.operator != null) "--operator=${cfg.operator}";
    };

    # Le trafic de l'interface Tailscale est de confiance (SSH, RDP, etc.).
    networking.firewall.trustedInterfaces = [ "tailscale0" ];
  };
}
