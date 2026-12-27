{
  description = "ChaosAttractor's NixOS LiveCD Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable-small";
    # Keep desktop apps and plugins on the installer's package set.
    nixpkgs-stable.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    musnix.url = "github:musnix/musnix";
    musnix.inputs.nixpkgs.follows = "nixpkgs";
    aagl.url = "github:ezKEa/aagl-gtk-on-nix";
    aagl.inputs.nixpkgs.follows = "nixpkgs";
    nixos-xivlauncher-rb.url = "github:drakon64/nixos-xivlauncher-rb";
    nixos-xivlauncher-rb.flake = false;
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    spicetify-nix.inputs.nixpkgs.follows = "nixpkgs";
    nur.url = "github:nix-community/NUR";
    nur.inputs.nixpkgs.follows = "nixpkgs";
    ghostty.url = "github:ghostty-org/ghostty";
    ghostty.inputs.nixpkgs.follows = "nixpkgs";
    llm-agents.url = "github:numtide/llm-agents.nix";
    llm-agents.inputs.nixpkgs.follows = "nixpkgs";
    nix-waywallen.url = "github:LostAttractor/nix-waywallen";
    nix-waywallen.inputs.nixpkgs.follows = "nixpkgs";
    nix-vscode-extensions.url = "github:nix-community/nix-vscode-extensions";
    nix-vscode-extensions.inputs.nixpkgs.follows = "nixpkgs";
    paseo.url = "github:getpaseo/paseo/v0.13.0";
    paseo.inputs.nixpkgs.follows = "nixpkgs";
    tether.url = "github:zackb/tether/v0.2.41";
    tether.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      mkIso = modules: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
          user = "nixos";
        };
        modules = [
          ./livecd.nix
          ../home-manager.nix
          ../nixpkgs.nix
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
          { home-manager.users.nixos = import ../user/desktop/gnome; }
        ];
        plasma6 = mkIso [
          "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-graphical-calamares-plasma6.nix"
        ];
      };
      hydraJobs.iso = nixpkgs.lib.mapAttrs (_: host: host.config.system.build.isoImage) nixosConfigurations;
    };
}
