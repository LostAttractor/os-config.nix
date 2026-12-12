{ lib, ... }:
let
  node = "usb-Yamaha_Corporation_Yamaha_URX44-00";
  splitNode = "hw_URX44";
  nodePatterns = [
    "~alsa_input.${node}*"
    "~alsa_output.${node}*"
    "~alsa_input.${splitNode}*"
    "~alsa_output.${splitNode}*"
  ];

  hardwareStreamProps = name: target: {
    "node.name" = name;
    "target.object" = target;
    # Keep internal signals at unity gain instead of restoring saved volume.
    "state.restore-props" = false;
    # Keep each pair bound to its hardware, including across unplug/reconnect.
    "node.dont-move" = true;
    "node.dont-fallback" = true;
    "node.linger" = true;
  };
  makeEchoCancel =
    channel: inputLine: outputLine:
    let
      name = "urx44_ec_${lib.toLower channel}";
    in
    {
      name = "libpipewire-module-echo-cancel";
      args = {
        # OBS's PipeWire input plugin requires the advertised channel count.
        "audio.channels" = 2;
        "audio.position" = [
          "FL"
          "FR"
        ];
        # Use the normal output's monitor as the echo reference.
        "monitor.mode" = true;
        "capture.props" =
          hardwareStreamProps "${name}_capture" "alsa_input.${node}.HiFi__Line${toString inputLine}__source";
        "sink.props" =
          hardwareStreamProps "${name}_reference" "alsa_output.${node}.HiFi__Line${toString outputLine}__sink";
        "source.props" = {
          "node.name" = "${name}_source";
          # Give each source its own WirePlumber volume history.
          "media.name" = "${name}_source";
          "node.description" = "Yamaha URX44 USB MAIN ${channel} (Echo Cancelled)";
          # Allow selecting the source as the desktop's default input.
          "node.virtual" = false;
        };
      };
    };
in
{
  boot.kernelModulesPatch.usb_audio = {
    path = "sound/usb";
    patches = [ ./urx44.patch ];
  };

  services.pipewire = {
    # Channel, input and output endpoints in the Default (HiFi) UCM profile.
    extraConfig.pipewire."10-yamaha-urx44"."context.modules" = [
      (makeEchoCancel "A" 4 1)
      (makeEchoCancel "B" 5 2)
      (makeEchoCancel "C" 6 3)
    ];
    wireplumber.extraScripts."urx44/echo-on-demand.lua" = builtins.readFile ./echo-on-demand.lua;
    wireplumber.extraConfig."10-yamaha-urx44" = {
      "wireplumber.components" = [
        {
          name = "urx44/echo-on-demand.lua";
          type = "script/lua";
          provides = "custom.urx44-echo-on-demand";
        }
      ];
      "wireplumber.profiles".main."custom.urx44-echo-on-demand" = "required";
      "monitor.alsa.rules" = [
        {
          matches = map (name: { "node.name" = name; }) nodePatterns;
          actions.update-props = {
            # Keep capture probes from coupling playback through ALSA PCM linking.
            "api.alsa.auto-link" = false;
            # Use 256-frame periods for IRQ-based scheduling.
            "api.alsa.disable-tsched" = true;
            "api.alsa.period-size" = 256;
            # Both directions share a hardware clock independent of ALSA card numbering.
            "clock.name" = "api.alsa.urx44";
          };
        }
      ];
    };
  };
}
