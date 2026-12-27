{ pkgs, ... }:
{
  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    epiphany
  ];

  # Open Firewall for gsconnect
  programs.kdeconnect = {
    enable = true;
    package = pkgs.gnomeExtensions.gsconnect;
  };
}
