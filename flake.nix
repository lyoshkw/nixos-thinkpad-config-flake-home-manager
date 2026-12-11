{
  description = "NixOS configuration - Lain ThinkPad";

  inputs = {
    luciole.url = "github:noctalia-dev/luciole";
    # Éviter deux nixpkgs divergents dans le lock : Luciole suit le même pin.
    luciole.inputs.nixpkgs.follows = "nixpkgs";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mangobar = {
      url = "github:mangowm/mangobar";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      mangowm,
      ...
    }@inputs:

    let
      hostPlatform = "x86_64-linux";
    in

    {
      # ========================================
      # THINKPAD
      # ========================================

      nixosConfigurations.thinkpad = nixpkgs.lib.nixosSystem {
        system = hostPlatform;

        modules = [
          # Compatibilité Firefox 158 + xdg-desktop-portal-wlr 0.9.0
          ({ ... }: {
            nixpkgs.overlays = [
              (final: prev: {
                xdg-desktop-portal-wlr = prev.xdg-desktop-portal-wlr.overrideAttrs (_old: {
                  version = "0.9.0";

                  src = final.fetchFromGitHub {
                    owner = "emersion";
                    repo = "xdg-desktop-portal-wlr";
                    tag = "v0.9.0";
                    hash = "sha256-ZfqItKmh/z1LK8XdfdQxxV4FsKdyGGFZb33iuCLogPE=";
                  };
                });

                firefoxpwa-unwrapped = prev.firefoxpwa-unwrapped.overrideAttrs (old: {
                  version = "2.20.1";

                  src = final.fetchFromGitHub {
                    owner = "filips123";
                    repo = "PWAsForFirefox";
                    tag = "v2.20.1";
                    hash = "sha256-kOtdGRW2DN0qQLrtvbsywBdGlM/1cboQGu2NM7cO8E8=";
                  };

                  cargoHash = "sha256-Uxi/ujhtRK8TbRZTj7cQB9P7hD5Qao7K2rqeNXWLhXQ=";

                  preConfigure = ''
                    sed -i 's;version = "0.0.0";version = "2.20.1";' Cargo.toml
                    sed -zi 's;name = "firefoxpwa"\nversion = "0.0.0";name = "firefoxpwa"\nversion = "2.20.1";' Cargo.lock
                    sed -i $'s;DISTRIBUTION_VERSION = \'0.0.0\';DISTRIBUTION_VERSION = \'2.20.1\';' userchrome/profile/chrome/pwa/chrome.sys.mjs
                  '';
                });
              })
            ];
          })

          # ========================================
          # CONFIGURATION COMMUNE
          # ========================================

          inputs.nixos-hardware.nixosModules.lenovo-thinkpad-t490
          mangowm.nixosModules.mango

          ./configuration.nix

          # ========================================
          # CONFIGURATION MATÉRIELLE THINKPAD
          # ========================================

          ./hosts/thinkpad/hardware-configuration.nix

          # ========================================
          # MODULES SPÉCIFIQUES THINKPAD
          # ========================================

          ./hosts/thinkpad/boot.nix
          ./hosts/thinkpad/desktop.nix
          ./hosts/thinkpad/hardware.nix
          ./hosts/thinkpad/networking.nix
          ./hosts/thinkpad/packages.nix
          ./hosts/thinkpad/power.nix
          ./hosts/thinkpad/remote-access.nix
          ./hosts/thinkpad/services.nix
          ./hosts/thinkpad/sops.nix
          ./hosts/thinkpad/users.nix
          ./hosts/thinkpad/gaming.nix
          ./hosts/thinkpad/gamemode.nix

          # ========================================
          # MODULES COMMUNS
          # ========================================

          ./modules/appimage.nix
          ./modules/audio.nix
          ./modules/bluetooth.nix
          ./modules/fonts.nix
          ./modules/firefoxpwa.nix
          ./modules/locale.nix
          ./modules/monitors.nix
          ./modules/optimization.nix
          ./modules/sops.nix
          ./modules/tailscale.nix

          inputs.sops-nix.nixosModules.sops

          # ========================================
          # HOME MANAGER
          # ========================================

          home-manager.nixosModules.home-manager

          (
            {
              config,
              ...
            }: {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;

                sharedModules = [
                  inputs.spicetify.homeManagerModules.spicetify
                ];

                extraSpecialArgs = {
                  inherit inputs;
                  monitors = config.my.monitors;
                };

                users.lain = import ./home/lain.nix;
              };
            }
          )
        ];
      };

      # Alias de compatibilité : le dépôt ne contient qu'un seul hôte
      # (hosts/thinkpad/), mais le nom attendu côté laptop est thinkpad-t490.
      nixosConfigurations.thinkpad-t490 = self.nixosConfigurations.thinkpad;
    };
}
