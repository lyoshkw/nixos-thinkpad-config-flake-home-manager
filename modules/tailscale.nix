{ config, lib, ... }:

let
  cfg = config.my.tailscale;
in
{
  options.my.tailscale = {
    enable = lib.mkEnableOption "Tailscale profile (reusable across hosts)";

    operator = lib.mkOption {
      type = lib.types.str;
      default = "lain";
      description = "User allowed to control tailscale without sudo.";
    };

    # Optional: path to a secret containing a Tailscale auth key (recommended via sops-nix).
    # When set, NixOS's built-in tailscaled-autoconnect service will log in automatically.
    authKeyFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Optional auth key file for automatic login (use a sops secret path).";
    };

    useRoutingFeatures = lib.mkOption {
      type = lib.types.enum [ "none" "client" "server" "both" ];
      default = "client";
      description = "Routing features: client is the safe desktop/laptop default.";
    };

    acceptRoutes = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Accept subnet routes/exit-node routes advertised by other nodes.";
    };

    acceptDns = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Accept MagicDNS from the tailnet.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.tailscale = {
      enable = true;
      openFirewall = true;
      useRoutingFeatures = cfg.useRoutingFeatures;
      authKeyFile = cfg.authKeyFile;
      extraSetFlags = [ "--operator=${cfg.operator}" ];
      # extraUpFlags are used by the built-in tailscaled-autoconnect when authKeyFile is set.
      extraUpFlags =
        [ "--accept-routes=${lib.boolToString cfg.acceptRoutes}" "--accept-dns=${lib.boolToString cfg.acceptDns}" ]
        ++ lib.optionals (cfg.operator != "") [ "--operator=${cfg.operator}" ];
    };

    # Trust the tailnet interface (traffic is already authenticated by Tailscale).
    networking.firewall.trustedInterfaces = [ "tailscale0" ];
  };
}
