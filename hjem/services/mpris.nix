{
  lib,
  pkgs,
  ...
}: {
  packages = [pkgs.playerctl];

  systemd.services.playerctld = {
    description = "MPRIS media player daemon";

    wantedBy = ["default.target"];

    serviceConfig = {
      Type = "dbus";
      ExecStart = "${lib.getExe' pkgs.playerctl "playerctld"}";
      BusName = "org.mpris.MediaPlayer2.playerctld";
    };
  };
}
