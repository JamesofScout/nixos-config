{
  inputs = {
    nixpkgs.url = "github:NixOs/nixpkgs";
    nix-easyroam.url = "github:einetuer/nix-easyroam";
    headplane.url = "github:tale/headplane";
    hyprland-contrib.url = "github:hyprwm/contrib";
    home-manager.url = "github:nix-community/home-manager";
    stylix.url = "github:danth/stylix";
    nix-topology.url = "github:oddlama/nix-topology";
    easyroam-nixpkgs.url = "github:NixOs/nixpkgs/f45b52f30f082f40bef75e18a9e17dec93657f47";
    nixvim = {
      url = "github:nix-community/nixvim";
    };
    nix-tun.url = "github:nix-tun/nixos-modules";
    sops-nix.url = "github:Mic92/sops-nix";
    flake-utils.url = "github:numtide/flake-utils";
    nix-index-database.url = "github:nix-community/nix-index-database";
    impermanence.url = "github:nix-community/impermanence";
    disko.url = "github:headblockhead/disko";
  };

  outputs =
    { self
    , nixpkgs
    , nix-topology
    , ...
    } @ inp:
    let
      inputs = inp // { flake-root = ./.; };
    in
    {
      nixosConfigurations.Kakariko = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          inputs.nix-tun.nixosModules.nix-tun
          inputs.nix-easyroam.nixosModules.nix-easyroam
          ./hosts/kakariko/configuration.nix
          ./hosts/kakariko/hardware-configuration.nix
          ./hosts/kakariko/boot.nix
          inputs.home-manager.nixosModules.home-manager
        ];
        specialArgs = { inherit inputs; };
      };

      nixosConfigurations.Hateno = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          inputs.home-manager.nixosModules.home-manager
          inputs.disko.nixosModules.disko
          inputs.nix-tun.nixosModules.nix-tun
          ./hosts/hateno/configuration.nix
          ./modules/modules.nix
          ./hosts/hateno/hardware-configuration.nix
        ];
        specialArgs = { inherit inputs; };
      };

      nixosConfigurations.HyruleCity = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          inputs.nix-tun.nixosModules.nix-tun
          ./hosts/hyrule-city/configuration.nix
          ./hosts/hyrule-city/hardware-configuration.nix
          ./hosts/hyrule-city/nvidia-config.nix
          ./hosts/hyrule-city/boot.nix
          ./hosts/hyrule-city/steam.nix
          inputs.home-manager.nixosModules.home-manager
        ];
        specialArgs = { inherit inputs; };
      };

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.alejandra;

      devShells."x86_64-linux".default = with import nixpkgs { system = "x86_64-linux"; };
        mkShell {
          sopsPGPKeyDirs = [
            "${toString ./.}/keys/hosts"
            "${toString ./.}/keys/users"
          ];
        };

    } // (
      let
        forAllSystems = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed;
      in
      {
        # This is the global topology module.
        topology = forAllSystems (
          system:
          let
            pkgs = import nixpkgs {
              inherit system;
              overlays = [ nix-topology.overlays.default ];
            };
          in
          import nix-topology {
            inherit pkgs; # Only this package set must include nix-topology.overlays.default
            modules = [
              # Your own file to define global topology. Works in principle like a nixos module but uses different options.
              #./topology.nix
              # Inline module to inform topology of your existing NixOS hosts.
              { nixosConfigurations = self.nixosConfigurations; }
            ];
          }
        );
      }
    );
}
