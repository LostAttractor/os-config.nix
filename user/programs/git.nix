{ lib, pkgs, ... }:
let
  diffmantic = pkgs.callPackage ../packages/diffmantic { };
in
{
  home.packages = [ diffmantic ];
  programs.git.enable = true;
  programs.git.lfs.enable = true;
  programs.git.settings.pager.diff = lib.getExe diffmantic;
}
