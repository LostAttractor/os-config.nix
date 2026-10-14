{
  config,
  pkgs,
  ...
}:
let
  firefoxMcp = pkgs.callPackage ../packages/firefox-devtools-mcp {
    firefox = config.programs.firefox.package;
  };
  # Follow the active user profile across NixOS rebuilds.
  command = "${config.home.profileDirectory}/bin/firefox-devtools-mcp";
in
{
  home.packages = [ firefoxMcp ];

  programs.codex = {
    enable = true;
    # The client packages are already installed by packages/apps.nix.
    package = null;
    # Preserve settings written by Codex, including trusted projects and plugins.
    mutableSettings = true;
    settings.mcp_servers.firefox-devtools = {
      inherit command;
      enabled = true;
      startup_timeout_sec = 120;
      tool_timeout_sec = 120;
    };
  };
}
