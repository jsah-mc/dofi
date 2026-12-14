{
  description = "My NixOS system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprland.url = "github:hyprwm/Hyprland";
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs"; # this line is optional, prevents downloading two versions of nixpkgs but disables cache
    };
    catppuccin.url = "github:catppuccin/nix";
    lazyvim.url = "github:pfassina/lazyvim-nix";
    hermes-agent.url = "github:NousResearch/hermes-agent";
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
  };

  outputs = { self, nixpkgs, home-manager, hyprland, noctalia, catppuccin, lazyvim, hermes-agent, chaotic, ... }:
    let
      system = "x86_64-linux";
      user = "joseph";
      host = "nixos";
    in{
      nixosConfigurations.${host} = nixpkgs.lib.nixosSystem {
        system = system;
        modules = [
          ./hosts/nixos/hardware-configuration.nix
          ./modules/nixos/default.nix
          home-manager.nixosModules.home-manager
          chaotic.nixosModules.default
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "dofi_bak";
            home-manager.extraSpecialArgs = { inputs = { inherit hermes-agent; }; };
            home-manager.users.${user} = {
              imports =[
                catppuccin.homeModules.catppuccin
                noctalia.homeModules.default
                lazyvim.homeManagerModules.default
                hermes-agent.homeManagerModules.default
               ./modules/hm/default.nix
              ];
            };
          }
        ];
      };
    };
}
