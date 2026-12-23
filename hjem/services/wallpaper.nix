{
  lib,
  pkgs,
  ...
}: {
  systemd.services.awww = {
    description = "awww-daemon";

    after = ["graphical-session.target"];
    partOf = ["graphical-session.target"];
    wantedBy = ["graphical-session.target"];

    unitConfig = {
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };

    serviceConfig = {
      ExecStart = lib.getExe' pkgs.awww "awww-daemon";
      Environment = ["PATH=$PATH:${lib.makeBinPath [pkgs.awww]}"];
      Restart = "always";
      RestartSec = 10;
    };
  };
}
