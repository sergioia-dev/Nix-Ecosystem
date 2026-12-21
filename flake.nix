{
  description = "One flake to rule them All";

  nixConfig = {
    substituters = [
      "https://aseipp-nix-cache.global.ssl.fastly.net"
      "https://cache.nixos.org" # Keep official as fallback
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    cosmic-manager = {
      url = "github:HeitorAugustoLN/cosmic-manager";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    overleaf = {
      url = "gitlab:sergioia-dev/overleaf-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia/legacy-v4";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    derivations = {
      url = "gitlab:sergioia-dev/nix-derivations";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };
  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      cosmic-manager,
      ...
    }@inputs:
    let
      lib = nixpkgs.lib;
      system = "x86_64-linux";
      pkgs-unstable = nixpkgs-unstable.legacyPackages.${system};
      pkgs = nixpkgs.legacyPackages.${system}.extend (
        final: prev: {
          # 1.5.18 uses PyInt_FromLong (removed in Python 3.13); fixed in 1.5.19
          python3 = prev.python3.override {
            packageOverrides = _: p: {
              pykcs11 = p.pykcs11.overrideAttrs (old: {
                version = "1.5.21";
                src = old.src.override {
                  inherit (old) pname;
                  version = "1.5.21";
                  hash = "sha256-WBpS7dKdMzpCC1tCLdoLiKFMXsf6iYtY62lpRFo+RVQ=";
                };
              });
            };
          };
          gnome-secrets = prev.gnome-secrets.override {
            python3Packages = final.python3.pkgs;
          };
        }
      );
    in
    {
      nixosConfigurations = {

        personal = lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs pkgs-unstable; };
          modules = [
            ./nixos/host/personal/configuration.nix
          ];
        };

        server = lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs pkgs-unstable; };
          modules = [
            ./nixos/host/server/configuration.nix
          ];
        };

      };

      homeConfigurations = {
        personal = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgs;
          modules = [
            ./home-manager/host/personal/home.nix
            cosmic-manager.homeManagerModules.cosmic-manager
          ];
          extraSpecialArgs = { inherit inputs pkgs-unstable; };
        };

        server = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgs;
          modules = [
            ./home-manager/host/server/home.nix
          ];
          extraSpecialArgs = { inherit inputs pkgs-unstable; };
        };

        work = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgs;
          modules = [
            ./home-manager/host/work/home.nix
          ];
          extraSpecialArgs = { inherit inputs pkgs-unstable; };
        };
      };
    };
}
