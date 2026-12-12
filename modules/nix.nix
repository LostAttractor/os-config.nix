{ pkgs, ... }:
{
  nix.package = pkgs.nixVersions.latest;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
      "pipe-operators"
      "ca-derivations"
      "cgroups"
    ];
    # Give each build its own cgroup so oomd can kill individual builds.
    use-cgroups = true;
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

  # A top-level slice makes builds yield to both system.slice and user.slice.
  systemd.slices.nix.sliceConfig = {
    CPUWeight = "idle";
    IOWeight = 1;
    CPUQuota = "3000%"; # Shared by the daemon and all local builds.
    ManagedOOMSwap = "kill";
    ManagedOOMMemoryPressure = "kill";
    # PSI stall time, not RAM usage; react earlier than the default 60% / 30s.
    ManagedOOMMemoryPressureLimit = "40%";
    ManagedOOMMemoryPressureDurationSec = "10s";
  };

  systemd.services.nix-daemon.serviceConfig = {
    Slice = "nix.slice";
    Delegate = true; # Make resource controllers available to build cgroups.
    OOMScoreAdjust = 1000; # Kernel OOM killer; independent of oomd.
  };
}
