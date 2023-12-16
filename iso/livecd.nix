{ inputs, pkgs, ... }:
{
  imports = [
    # desktop platform modules
    ../platform/desktop/modules.nix
    # modules/basic
    ../modules/time.nix
    ../modules/i18n.nix
    ../modules/shell.nix
    ../modules/nix.nix
    ../modules/registy.nix
    ../modules/ssh.nix
    # modules/network
    ../modules/network
    ../modules/network/firewall.nix
    ../modules/network/featrues/proxy.nix
    # modules/features
    ../modules/features/virtualisation.nix
    ../modules/features/docker.nix
    ../modules/features/filesystems.nix
    ../modules/features/fwupd.nix
    ../modules/features/pcscd.nix
    ../modules/features/appimage.nix
    ../modules/features/nix-ld.nix
    # package
    ../packages
    ../packages/gaming.nix
    # programs
    ../programs/utils.nix
    ../programs/mosh.nix
    ../programs/localsend.nix
    ../programs/waydroid.nix
  ];

  nixpkgs.config.contentAddressedByDefault = true;

  isoImage.squashfsCompression = "zstd";

  environment.systemPackages = [ pkgs.btop ];

  home-manager.users.nixos = {
    disabledModules = [
      # REA 6.4 requires Ghidra 12.1, while the installer ships 12.2.
      ../user/programs/rea.nix
      # Leave device pairing and synchronization opt-in on temporary sessions.
      ../user/services/tether.nix
      ../user/services/syncthing.nix
    ];
    home.packages = [
      pkgs.ghidra
      pkgs.syncthing
      inputs.tether.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
