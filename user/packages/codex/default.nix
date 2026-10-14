{
  lib,
  bubblewrap,
  codex,
  gnome-session,
  makeWrapper,
  symlinkJoin,
  systemd,
  writeShellApplication,
}:
let
  # Let GNOME defer auto-suspend before it requests sleep from logind. A logind
  # sleep lock rejects that request, but GNOME does not retry after it is released.
  sleepInhibit = writeShellApplication {
    name = "systemd-inhibit";
    text = ''
      # Match Codex's active-turn helper; forward all other invocations unchanged.
      if [[ "$#" -ge 8 && "''${1-}" == --what=idle &&
            "''${2-}" == --mode=block && "''${3-}" == --who &&
            "''${4-}" == codex && "''${5-}" == --why &&
            "''${6-}" == "Codex is running an active turn" && "''${7-}" == -- ]]; then
        if [[ "$(${lib.getExe' systemd "busctl"} --user --timeout=2 call \
              org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus \
              NameHasOwner s org.gnome.SessionManager 2>/dev/null)" == "b true" ]]; then
          # Each helper holds its lock only for this turn. Both native tools
          # terminate their child when killed, releasing both locks on cancellation.
          exec ${lib.getExe' gnome-session "gnome-session-inhibit"} \
            --app-id codex --reason "$6" --inhibit suspend \
            ${lib.getExe' systemd "systemd-inhibit"} "$@"
        fi
      fi
      exec ${lib.getExe' systemd "systemd-inhibit"} "$@"
    '';
  };
in
symlinkJoin {
  name = "codex-${codex.version}-sleep-inhibit";
  inherit (codex) version meta;
  paths = [ codex ];
  nativeBuildInputs = [ makeWrapper ];
  postBuild = ''
    wrapProgram "$out/bin/codex" --prefix PATH : ${lib.makeBinPath [
      sleepInhibit
      bubblewrap
    ]}
  '';
  passthru = {
    unwrapped = codex;
    inherit sleepInhibit;
  };
}
