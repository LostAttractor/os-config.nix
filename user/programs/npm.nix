{ config, ... }:
{
  programs.npm = {
    enable = true;
    package = null;
    settings.prefix = "${config.home.homeDirectory}/.npm";
  };

  home.sessionPath = [
    "${config.home.homeDirectory}/.npm/bin"
  ];
}
