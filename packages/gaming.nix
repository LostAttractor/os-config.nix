{ pkgs, ... }:
{
  imports = [ 
    ./hoyo-games.nix
  ];

  programs.steam = {
    enable = true;
    package = pkgs.steam.override {
      extraEnv = {
        MANGOHUD = true;
        OBS_VKCAPTURE = true;
        PROTON_ENABLE_WAYLAND = true;
        PROTON_FSR4_UPGRADE = true;
        ENABLE_LAYER_MESA_ANTI_LAG = true;
        WAYLANDDRV_PRIMARY_MONITOR = "DP-2";
        # PROTON_ENABLE_HDR = true;
        # PROTON_USE_WOW64 = true;
      };
    };
    gamescopeSession.enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    extraCompatPackages = with pkgs; [ proton-ge-bin ] ;
  };

  programs.gamescope.enable = true;
  programs.gamescope.capSysNice = true;

  programs.gamemode = {
    enable = true;
    enableRenice = true;
    settings = {
      general.softrealtime = "auto";
      # cpu.pin_cores = "0-7,16-23";
    };
  };

  boot.kernelModules = [ "ntsync" ];
}
