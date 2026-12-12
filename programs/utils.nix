{ pkgs, ... }:
{
  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  programs.iftop.enable = true;
  programs.btop.enable = true;
  programs.bandwhich.enable = true;
  programs.mtr.enable = true;
  programs.nexttrace.enable = true;
  programs.trippy.enable = true;
  programs.wireshark.enable = true;
  # libpcap with remote capture enabled (rpcap://) for capturing on the router
  programs.wireshark.package = pkgs.wireshark.override {
    libpcap = pkgs.libpcap.override { withRemote = true; };
  };
  programs.wireshark.usbmon.enable = true;

  # System tracing and probing tool
  programs.systemtap.enable = true;
}
