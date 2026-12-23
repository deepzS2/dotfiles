{
  lib,
  pkgs,
  ...
}: {
  systemd.services.wl-clip-persist = {
    description = "Wayland clipboard persistence daemon";

    after = ["graphical-session.target"];
    partOf = ["graphical-session.target"];
    wantedBy = ["graphical-session.target"];

    unitConfig = {
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };

    serviceConfig = {
      Type = "simple";
      ExecStart = "${lib.getExe pkgs.wl-clip-persist} --clipboard regular --reconnect-tries 0";
      Restart = "on-failure";
    };
  };
}
