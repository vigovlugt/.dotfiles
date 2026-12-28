{
  description = "Vigo's NixOS installations";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    galactus = {
      url = "git+ssh://git@github.com/vigovlugt/galactus.git"; # nix flake update galactus
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      home-manager,
      galactus,
      agenix,
      ...
    }:
    {
      nixosConfigurations = {
        cassian = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./common/configuration.nix
            ./cassian/hardware-configuration.nix
            ./cassian/configuration.nix
            agenix.nixosModules.default
            { environment.systemPackages = [ agenix.packages.x86_64-linux.default ]; }
            home-manager.nixosModules.home-manager
            galactus.nixosModules.default
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.vigovlugt = inputs.nixpkgs.lib.mkMerge [
                  (import ./common/home.nix)
                  (import ./cassian/home.nix)
                ];
              };
            }
          ];
        };

        vigo-laptop-nixos = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./common/configuration.nix
            ./laptop/hardware-configuration.nix
            ./laptop/configuration.nix
            { environment.systemPackages = [ agenix.packages.x86_64-linux.default ]; }
            galactus.nixosModules.default
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.vigovlugt = inputs.nixpkgs.lib.mkMerge [
                  (import ./common/home.nix)
                  (import ./laptop/home.nix)
                ];
              };
            }
          ];
        };

        anakin = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./anakin/configuration.nix
            ./anakin/hardware-configuration.nix
            galactus.nixosModules.default
            agenix.nixosModules.default
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.vigovlugt = inputs.nixpkgs.lib.mkMerge [
                  (import ./anakin/home.nix)
                ];
              };
            }
          ];
        };
      };
    };
}
