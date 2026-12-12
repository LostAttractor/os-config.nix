{ inputs, ... }:
{
  imports = [
    ./modules/features/binfmt.nix
    ../../user-specific/modules/features/looking-glass/kvmfr.nix
    ../../../packages/gaming.nix
    inputs.impermanence.nixosModules.impermanence
    inputs.lanzaboote.nixosModules.lanzaboote
    inputs.aagl.nixosModules.default
  ];
}
