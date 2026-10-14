{ pkgs, ... }:
let
  codexbarGnomeExtension = pkgs.callPackage ../../packages/codexbar/gnome-extension.nix { };
in
{
  # Keep the shell running when an application in its cgroup is OOM-killed.
  xdg.configFile."systemd/user/org.gnome.Shell@.service.d/oom-policy.conf" = {
    force = true;
    text = ''
      [Service]
      OOMPolicy=continue
    '';
  };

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
      open-desktop-file-location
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
    ]);

  imports = [
    ./dconf/gnome.nix
    ./dconf/fonts.nix
  ];
}
