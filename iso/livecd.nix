{ config, inputs, lib, pkgs, ... }:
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

  nixpkgs.config.allowUnfree = true;
  environment.systemPackages = [ pkgs.btop ];

  # The installed user's profile requires host secrets and personal services.
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.nixos = {
      home.stateVersion = "26.05";
      imports = [
        ../user/desktop
        ../user/settings/flatpak.nix
        ../user/programs/shell.nix
        ../user/programs/kitty.nix
        ../user/programs/mangohud.nix
      ] ++ lib.optionals config.services.desktopManager.gnome.enable [
        ../user/settings/gtk.nix
        ../user/desktop/gnome/dconf/fonts.nix
        ../user/desktop/gnome/dconf/gnome.nix
      ];
      home.packages = [ pkgs.ghostty ] ++ (import ../user/packages/games.nix { inherit inputs pkgs; });
    };
  };

  isoImage.squashfsCompression = "zstd";
}
