{
  lib,
  pkgs,
  ...
}:
let
  rea = pkgs.callPackage ../packages/rea-agents { };
  ghidra = pkgs.ghidra;
  jdk = pkgs.jdk21;
  command = lib.getExe rea;
  environment = {
    GHIDRA_INSTALL_DIR = "${ghidra}/lib/ghidra";
    JAVA_HOME = jdk.home;
    REA_ANALYSIS_PROVIDER = "ghidra";
  };
in
{
  assertions = [
    {
      assertion = lib.versions.majorMinor ghidra.version == "12.1";
      message = "REA 6.4.0 requires Ghidra 12.1.x; verify REA compatibility before upgrading Ghidra.";
    }
  ];

  home.packages = [
    rea
    ghidra
  ];
  programs.java.package = jdk;
  home.sessionVariables = {
    inherit (environment) GHIDRA_INSTALL_DIR REA_ANALYSIS_PROVIDER;
  };

  programs.codex.settings.mcp_servers.rea = {
    inherit command;
    args = [ "mcp" ];
    env = environment;
    enabled = true;
    startup_timeout_sec = 30;
    # Ghidra's first import can take longer than the client's default timeout.
    tool_timeout_sec = 360;
  };
}
