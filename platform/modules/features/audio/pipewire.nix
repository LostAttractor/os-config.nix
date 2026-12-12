{ config, lib, pkgs, ... }:
let
  alsaUcmConf = pkgs.alsa-ucm-conf.overrideAttrs (_: {
    src = pkgs.fetchFromGitHub {
      owner = "LostAttractor";
      repo = "alsa-ucm-conf";
      rev = "1f3571b705f65a9c596243a15f37471c8ee8c0bd";
      hash = "sha256-ng8tZxu4akoAeNuMwFQYNImDkEs9+zrZ4Tl3szjgsA0=";
    };
    patches = [ ];
  });
  wireplumberPackage = pkgs.wireplumber.overrideAttrs (oldAttrs: {
    patches = (oldAttrs.patches or [ ]) ++ [ ./wireplumber.patch ];
  });
  ucmEnvironment = {
    ALSA_CONFIG_UCM = "${alsaUcmConf}/share/alsa/ucm";
    # Asahi's audio stack requires its own UCM2 profiles.
    ALSA_CONFIG_UCM2 = "${
      if config.hardware.asahi.setupAsahiSound or false then
        pkgs.alsa-ucm-conf-asahi
      else
        alsaUcmConf
    }/share/alsa/ucm2";
  };
in
{
  # Grant realtime scheduling through RTKit, below the audio IRQ threads.
  security.rtkit = {
    enable = true;
    # Keep RTKit's default CPU-time limit and canary watchdog timings.
    args = [
      "--scheduling-policy=FIFO"
      "--our-realtime-priority=89"
      "--max-realtime-priority=88"
      "--min-nice-level=-19"
      "--users-max=100"
      "--processes-per-user-max=1000"
      "--threads-per-user-max=10000"
      "--actions-burst-sec=10"
      "--actions-per-burst-max=1000"
    ];
  };
  # pam_limits uses the last matching group entry. Override musnix's rtprio=99
  # while retaining its memlock and file limits; clients can still use RTKit.
  security.pam.loginLimits = lib.mkAfter [
    {
      domain = "@audio";
      item = "rtprio";
      type = "-";
      value = "0";
    }
  ];
  musnix = {
    enable = true;
    rtcqs.enable = true;
    rtirq = {
      enable = true;
      prioHigh = 95;
      prioDecr = 1;
    };
  };

  services.pipewire = {
    enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber = {
      enable = true;
      package = wireplumberPackage;
    };
    extraConfig = {
      client."99-resample"."stream.properties"."resample.quality" = 10;
      pipewire-pulse."99-resample"."stream.properties"."resample.quality" = 10;
      pipewire."99-basic" = {
        "context.properties" = {
          "default.clock.rate" = 96000;
          "mem.allow-mlock" = true;
          # Avoid x11-bell's crashing cleanup when the X11 connection closes.
          "module.x11.bell" = false;
        };
        "module.rt.args" = {
          "nice.level" = -19;
          "rt.prio" = 88;
        };
      };
    };
  };

  environment.variables = ucmEnvironment;
  environment.sessionVariables = ucmEnvironment;
  systemd.user.services = {
    pipewire.environment = ucmEnvironment;
    wireplumber.environment = ucmEnvironment;
  };
  environment.systemPackages = with pkgs; [
    alsaUcmConf
    pipewire.jack
    pwvucontrol
    coppwr
    crosspipe
    qjackctl
    qpwgraph
    jack-example-tools
  ];
}
