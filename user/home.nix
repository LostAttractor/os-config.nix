{ lib, osConfig, pkgs, ... }:
{
  programs.home-manager.enable = true;

  # Read credentials at login so plaintext never enters the Nix store.
  home.sessionVariablesExtra = lib.optionalString (osConfig ? sops) ''
    if [ -r "${osConfig.sops.secrets."chromium/api-key".path}" ] \
      && [ -r "${osConfig.sops.secrets."chromium/client-id".path}" ] \
      && [ -r "${osConfig.sops.secrets."chromium/client-secret".path}" ]; then
      export GOOGLE_API_KEY="$( ${pkgs.coreutils}/bin/cat "${osConfig.sops.secrets."chromium/api-key".path}" )"
      export GOOGLE_DEFAULT_CLIENT_ID="$( ${pkgs.coreutils}/bin/cat "${osConfig.sops.secrets."chromium/client-id".path}" )"
      export GOOGLE_DEFAULT_CLIENT_SECRET="$( ${pkgs.coreutils}/bin/cat "${osConfig.sops.secrets."chromium/client-secret".path}" )"
    fi

    if [ -r "${osConfig.sops.secrets."llm/api-base".path}" ] \
      && [ -r "${osConfig.sops.secrets."llm/api-key".path}" ]; then
      export LLM_API_BASE="$( ${pkgs.coreutils}/bin/cat "${osConfig.sops.secrets."llm/api-base".path}" )"
      export LLM_API_KEY="$( ${pkgs.coreutils}/bin/cat "${osConfig.sops.secrets."llm/api-key".path}" )"
    fi
  '';

  imports = [
    ./desktop
    ./settings/flatpak.nix
    ./settings/gtk.nix
    ./settings/dconf/blackbox.nix
    ./packages/apps.nix
    ./packages/utils.nix
    ./packages/audio.nix
    ./programs/firefox.nix
    ./programs/firefox-devtools-mcp.nix
    ./programs/rea.nix
    ./programs/shell.nix
    ./programs/vscode.nix
    ./programs/jetbrains.nix
    ./programs/npm.nix
    ./programs/obs-studio.nix
    ./programs/spicetify.nix
    ./programs/kitty.nix
    ./programs/glow.nix
    ./programs/git.nix
    ./programs/lazygit.nix
    ./programs/mangohud.nix
    ./programs/java.nix
    ./programs/dotnet.nix
    ./programs/gpg.nix
    ./services/codex.nix
    ./services/syncthing.nix
    ./services/lorri.nix
  ];

  home.stateVersion = "26.05";
}
