{ lib, pkgs, ... }:
let
  codexbarGnomeExtension = pkgs.callPackage ../../packages/codexbar/gnome-extension.nix { };
in
{
  # Applications can fork before GNOME moves their launcher into an app scope,
  # leaving children in the shell or session manager's cgroup. An OOM kill of
  # such a child must not stop either service and shut down the whole session.
  xdg.configFile = lib.genAttrs [
    "systemd/user/org.gnome.Shell@.service.d/oom-policy.conf"
    "systemd/user/gnome-session-manager@.service.d/oom-policy.conf"
  ] (_: {
    force = true;
    text = ''
      [Service]
      OOMPolicy=continue
    '';
  });

  home.packages =
    (with pkgs; [
      gnome-tweaks
      dconf-editor
      gnome-sound-recorder
      gnome-power-manager
      waywallen
      waywallen-gnome
    ])
    ++ (with pkgs.gnomeExtensions; [
      appindicator
      gsconnect
      blur-my-shell
      dock-from-dash
      bottom-dash-panel
      caffeine
      astra-monitor
      # kimpanel
      ibus-tweaker
      compiz-alike-magic-lamp-effect
      fuzzy-app-search
      app-menu-is-back
      tailscale-status
      bluetooth-battery-meter
      codexbarGnomeExtension
      # Extensions that no longer in use
      # openweather
      # tiling-assistant
      # hanabi
      burn-my-windows
    ])
    ++ lib.optional (pkgs.gnomeExtensions ? open-desktop-file-location)
      pkgs.gnomeExtensions.open-desktop-file-location;

  imports = [
    ./dconf/gnome.nix
    ./dconf/fonts.nix
  ];
}
