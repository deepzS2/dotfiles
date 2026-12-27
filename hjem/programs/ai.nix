{
  inputs,
  pkgs,
  ...
}: let
  system = pkgs.stdenv.hostPlatform.system;
in {
  packages = [inputs.mini-pi.packages.${system}.default];
}
