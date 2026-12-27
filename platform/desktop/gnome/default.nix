{ pkgs, lib, user, ... }:
let
  power-profiles-daemon-balanced-power = pkgs.power-profiles-daemon.overrideAttrs (oldAttrs: {
    patches = (oldAttrs.patches or [ ]) ++ [ ./power-profiles-daemon-balanced-power.patch ];
  });
in
{
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "ghostty";
  };
  services.power-profiles-daemon.package = power-profiles-daemon-balanced-power;
  # Let power-profiles-daemon manage the governor instead of musnix's cpufreq service.
  powerManagement.cpuFreqGovernor = lib.mkForce null;

  # Disable gcr-ssh-agent
  services.gnome.gcr-ssh-agent.enable = false;

  environment.systemPackages = with pkgs; [
    file-roller
  ];

  imports = [ ./modules.nix ];
  home-manager.users.${user} = import ../../../user/desktop/gnome;
}
