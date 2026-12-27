{ inputs, pkgs }:
with pkgs;
lib.optionals stdenv.hostPlatform.isx86_64 [
  umu-launcher
  protonplus
  osu-lazer-bin
  lunar-client
  (callPackage "${inputs.nixos-xivlauncher-rb}/xivlauncher-rb" { useGameMode = true; })
  lutris
  bottles
]
