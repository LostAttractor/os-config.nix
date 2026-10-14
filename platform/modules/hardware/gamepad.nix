{ pkgs, config, ... }:
let
  xpadneo-udev-rules = pkgs.stdenvNoCC.mkDerivation {
    name = "xpadneo-udev-rules";
    version = config.boot.kernelPackages.xpadneo.version;
    src = config.boot.kernelPackages.xpadneo.src;
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      install -d $out/lib/udev/rules.d
      install -D hid-xpadneo/etc-udev-rules.d/*.rules $out/lib/udev/rules.d
      runHook postInstall
    '';
  };
in 
{
  hardware = {
    # Temporarily disabled: xone blacklists the in-tree xpad driver, but
    # xpad-noone lacks Flydigi (37d7) matching, leaving the Apex 6 receiver
    # (37d7:2502) without an XInput driver. In-tree xpad works on Linux 7.2.7.
    # Re-enable once xpad-noone supports this receiver.
    # xone.enable = true;
    xpadneo.enable = true;
  };

  services.udev.packages = [ xpadneo-udev-rules ];
}
