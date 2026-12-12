{ lib, pkgs, ... }:
let
  # Keep the daemon on the same wrapped package as the CLI in packages/apps.nix.
  codex = pkgs.callPackage ../packages/codex { };
in
{
  systemd.user.services.codex-daemon = {
    Unit.Description = "Codex app-server";

    Service = {
      # The store path changes on upgrades, triggering a Home Manager restart.
      ExecStart = "${lib.getExe codex} app-server --listen unix://";
      Restart = "on-failure";
      RestartSec = 5;
      # Sessions share this cgroup with MCP servers and tool subprocesses.
      # Losing one child to OOM must not terminate every active conversation.
      OOMPolicy = "continue";
      # Let Codex drain active turns before terminating its remaining subprocesses.
      KillMode = "mixed";
    };

    Install.WantedBy = [ "default.target" ];
  };
}
