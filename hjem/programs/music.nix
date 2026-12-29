{inputs, pkgs, ...}: {
  packages = [inputs.aeri.packages.${pkgs.stdenv.hostPlatform.system}.default];
}
