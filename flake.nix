{
  description = "ChaosAttractor's NixOS Flake";

  inputs = {
    # Nix Packages
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable-small";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.11";
    # Nix Hardware
    nixos-hardware.url = "github:nixos/nixos-hardware";
    # Disko
    disko.url = "github:nix-community/disko";
    # Impermanence
    impermanence.url = "github:nix-community/impermanence";
    # lanzaboote (Secure boot)
    lanzaboote.url = "github:nix-community/lanzaboote";
    lanzaboote.inputs.nixpkgs.follows = "nixpkgs";
    # User Packages
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    # NUR Packages
    nur.url = "github:nix-community/NUR";
    nur.inputs.nixpkgs.follows = "nixpkgs";
    # Apple Silicon Support
    apple-silicon-support.url = "github:tpwrules/nixos-apple-silicon";
    apple-silicon-support.inputs.nixpkgs.follows = "nixpkgs";
    # sops-nix
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
    # AAGL
    aagl.url = "github:ezKEa/aagl-gtk-on-nix";
    aagl.inputs.nixpkgs.follows = "nixpkgs";
    # Spicetify
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    spicetify-nix.inputs.nixpkgs.follows = "nixpkgs";
    # xivlauncher-rb
    nixos-xivlauncher-rb.url = "github:drakon64/nixos-xivlauncher-rb";
    nixos-xivlauncher-rb.inputs.nixpkgs.follows = "nixpkgs";
    # vscode-extensions
    nix-vscode-extensions.url = "github:nix-community/nix-vscode-extensions";
    nix-vscode-extensions.inputs.nixpkgs.follows = "nixpkgs";
    # musnix
    musnix.url = "github:musnix/musnix";
    musnix.inputs.nixpkgs.follows = "nixpkgs";
    # LLM agents
    llm-agents.url = "github:numtide/llm-agents.nix";
    llm-agents.inputs.nixpkgs.follows = "nixpkgs";
    # Waywallen
    nix-waywallen.url = "github:lostattractor/nix-waywallen";
    nix-waywallen.inputs.nixpkgs.follows = "nixpkgs";
    # TEMP: use fork with fix until upstream merges it
    nix-waywallen.inputs.waywallen-src.url = "github:LostAttractor/waywallen";
    nix-waywallen.inputs.waywallen-display-src.url = "github:LostAttractor/waywallen-display";
    nix-waywallen.inputs.open-wallpaper-engine-src.url = "github:LostAttractor/open-wallpaper-engine";
    # Ghostty nightly (tip) builds
    # NOTE: intentionally NOT following our nixpkgs — ghostty pins its own
    # nixpkgs-unstable (Zig 0.16 / GTK 4.22 requirements) and its Cachix
    # binaries are built against that pin.
    ghostty.url = "github:ghostty-org/ghostty";
    ghostty.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      user = "lostattractor";
    in
    rec {
      packages = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          rea-agents = pkgs.callPackage ./user/packages/rea-agents { };
        }
        // nixpkgs.lib.optionalAttrs (system == "x86_64-linux") {
          obelisk-desktop = pkgs.callPackage ./user/packages/obelisk-desktop { };
        }
      );

      nixosConfigurations = {
        # Desktop PC
        CADesktop = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs user;
          };
          modules = with inputs; [
            ./configuration.nix
            ./specific/system-specific/CADesktop
            ./specific/hardware-specific/ca-desktop
            ./specific/architecture-specific/x86-64
            # ./lanzaboote.nix
            disko.nixosModules.disko
          ];
        };
        # Zephyrus G14
        CALaptopG14 = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs user;
          };
          modules = with inputs; [
            ./configuration.nix
            ./specific/system-specific/CALaptopG14
            ./specific/hardware-specific/asus-zephyrus-ga401
            ./specific/architecture-specific/x86-64
            ./lanzaboote.nix
            nixos-hardware.nixosModules.asus-zephyrus-ga401
          ];
        };
        CALaptopR9000P = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs user;
          };
          modules = with inputs; [
            ./configuration.nix
            ./specific/system-specific/CALaptopR9000P
            ./specific/hardware-specific/lenovo-legion-16ach6h
            ./specific/architecture-specific/x86-64
            ./lanzaboote.nix
            disko.nixosModules.disko
            nixos-hardware.nixosModules.lenovo-legion-16ach6h  # hardware.nvidia.prime.offload.enable may cause xorg crash
          ];
        };
        # CAAppleSilicon
        CAAppleSilicon = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          specialArgs = {
            inherit inputs user;
          };
          modules = with inputs; [
            ./configuration.nix
            ./specific/system-specific/CAAppleSilicon
            ./specific/hardware-specific/apple-silicon
            apple-silicon-support.nixosModules.apple-silicon-support
          ];
        };
      };
      hydraJobs.nixosConfigurations = nixpkgs.lib.mapAttrs' (
        name: config: nixpkgs.lib.nameValuePair name config.config.system.build.toplevel
      ) nixosConfigurations;
    };
}
