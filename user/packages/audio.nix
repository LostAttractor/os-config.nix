{ pkgs, lib, ... }:
{
  home.packages = with pkgs; lib.filter (lib.meta.availableOn stdenv.hostPlatform) [
    carla
    reaper ardour bitwig-studio6
    lsp-plugins
    rnnoise-plugin noise-repellent
    wolf-shaper
    guitarix
    yabridge yabridgectl
  ];

  home.sessionVariables = let
    makePluginPath = format:
      (lib.makeSearchPath format [
        "$HOME/.nix-profile/lib"
        "/run/current-system/sw/lib"
        "/etc/profiles/per-user/$USER/lib"
      ])
      + ":$HOME/.${format}";
  in {
    DSSI_PATH   = makePluginPath "dssi";
    LADSPA_PATH = makePluginPath "ladspa";
    LV2_PATH    = makePluginPath "lv2";
    LXVST_PATH  = makePluginPath "lxvst";
    VST_PATH    = makePluginPath "vst";
    VST3_PATH   = makePluginPath "vst3";
  };
}
