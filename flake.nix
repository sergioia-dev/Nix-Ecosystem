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

    deploy-rs = {
      url = "github:serokell/deploy-rs";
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
      deploy-rs,
      ...
    }@inputs:
    let
      lib = nixpkgs.lib;
      system = "x86_64-linux";
      pkgs-unstable = nixpkgs-unstable.legacyPackages.${system};
      pkgs = nixpkgs.legacyPackages.${system};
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

        M170s = lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs pkgs-unstable; };
          modules = [
            ./nixos/host/M170s/configuration.nix
          ];
        };

      };

      deploy.nodes.M170s = {
        hostname = "192.168.40.6";
        profiles.system = {
          user = "root";
          sshUser = "sia";
          path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.M170s;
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
      };
    };

}
