{
  description = "ChaosAttractor's NixOS LiveCD Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable-small";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    musnix.url = "github:musnix/musnix";
    musnix.inputs.nixpkgs.follows = "nixpkgs";
    aagl.url = "github:ezKEa/aagl-gtk-on-nix";
    aagl.inputs.nixpkgs.follows = "nixpkgs";
    nixos-xivlauncher-rb.url = "github:drakon64/nixos-xivlauncher-rb";
    nixos-xivlauncher-rb.flake = false;
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      mkIso = modules: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./livecd.nix
          inputs.home-manager.nixosModules.home-manager
          inputs.musnix.nixosModules.musnix
          inputs.aagl.nixosModules.default
        ] ++ modules;
      };
    in
    rec {
      nixosConfigurations = {
        gnome = mkIso [
          "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-graphical-gnome.nix"
          ../platform/desktop/gnome/modules.nix
        ];
        plasma6 = mkIso [
          "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-graphical-calamares-plasma6.nix"
        ];
      };
      hydraJobs.iso = nixpkgs.lib.mapAttrs (_: host: host.config.system.build.isoImage) nixosConfigurations;
    };
}
