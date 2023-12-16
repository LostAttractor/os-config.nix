# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  lib,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    ./nixpkgs.nix
    ./platform/desktop
    ./specific/user-specific
    ./home-manager.nix
    inputs.home-manager.nixosModules.home-manager
    inputs.sops-nix.nixosModules.sops
    inputs.musnix.nixosModules.musnix
    # modules/basic
    ./modules/time.nix
    ./modules/i18n.nix
    ./modules/shell.nix
    ./modules/nix.nix
    ./modules/registy.nix
    ./modules/ssh.nix
    ./modules/sudo.nix
    # modules/network
    ./modules/network
    ./modules/network/firewall.nix
    ./modules/network/featrues/proxy.nix
    ./modules/network/featrues/tailscale.nix
    # modules/features
    ./modules/features/virtualisation.nix
    ./modules/features/docker.nix
    ./modules/features/filesystems.nix
    ./modules/features/fwupd.nix
    ./modules/features/pcscd.nix
    ./modules/features/appimage.nix
    ./modules/features/nix-ld.nix
    ./specific/general/patch
    # secrets
    ./secrets
    # package
    ./packages
    # programs
    ./programs/utils.nix
    ./programs/mosh.nix
    ./programs/localsend.nix
    ./programs/waydroid.nix
    ./programs/k3b.nix
    # user config
    ./user
  ];

  # The testing fork provides the btop module.
  programs.btop.enable = true;

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  # boot.loader.systemd-boot.consoleMode = lib.mkDefault "max";
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.memtest86.enable = pkgs.stdenv.hostPlatform.isx86;
  boot.loader.timeout = 60;
  # boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_xanmod_latest;
  # boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;

  # Using Tmpfs for /tmp to speed up the system
  # If you have less memory, this can cause Nix builds to fail
  # boot.tmp.useTmpfs = true;
  # boot.tmp.tmpfsHugeMemoryPages = "within_size";
  # You can choose whether to clean /tmp on boot, but this is not necessary for Tmpfs

  boot.kernel.sysctl = {
    "net.ipv4.tcp_fastopen" = 3;
    "net.ipv4.tcp_congestion_control" = "bbr";
  };

  nixpkgs.config.contentAddressedByDefault = true;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}
