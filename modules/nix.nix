{ pkgs, ... }:
{
  nix.package = pkgs.nixVersions.latest;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
      "ca-derivations"
    ];
    trusted-users = [
      "root"
      "@wheel"
    ];
    # Substituters
    substituters = [
      "https://attic.home.lostattractor.net/hydra"
      # "https://binarycache.home.lostattractor.net"
      "https://mirrors.ustc.edu.cn/nix-channels/store"
      "https://ghostty.cachix.org"
    ];
    trusted-public-keys = [
      "hydra:bCXoAKNbKou4hrnzaH2YB0nvbBPj81PmTklSUSQr5I8="
      # "binarycache.home.lostattractor.net:nB258qoytYrdCe2pcI6qJ/M9R0l7Q5l9Bu5ryCbzItc="
      "ghostty.cachix.org-1:QB389yTa6gTyneehvqG58y0WnHjQOqgnA+wBnpWWxns="
    ];
  };

  # Optimize nix store by using hard-link
  nix.settings.auto-optimise-store = true;

  nix.extraOptions = ''
    min-free = ${toString (40 * 1024 * 1024 * 1024)}
    max-free = ${toString (50 * 1024 * 1024 * 1024)}
  '';

  systemd.services.nix-daemon.serviceConfig = {
    CPUWeight = 1;
    OOMScoreAdjust = 1000;
  };
}
