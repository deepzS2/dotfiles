{
  lib,
  pkgs,
  inputs,
  ...
}: let
  system = pkgs.stdenv.hostPlatform.system;
in {
  systemd.services.sheez = {
    description = "Sheez desktop shell";

    partOf = ["graphical-session.target"];
    wantedBy = ["graphical-session.target"];
    enableDefaultPath = false;

    serviceConfig = {
      Type = "exec";
      ExecStart = lib.getExe inputs.sheez.packages.${system}.default;

      Restart = "on-failure";
      RestartSec = 1;

      Slice = "session.slice";
    };
  };
}
