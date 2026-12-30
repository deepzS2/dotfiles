{
  lib,
  pkgs,
  ...
}: let
  pcloud = pkgs.pcloud.overrideAttrs (old: {
    postFixup =
      (old.postFixup or "")
      + ''
        substituteInPlace "$out/bin/pcloud" \
          --replace-fail \
            "exec \"$out/app/pcloud\"" \
            "exec \"$out/app/pcloud\" --ozone-platform=wayland \"\$@\""
      '';
  });
in {
  packages = [pcloud];

  systemd.services.pcloud = {
    description = "pCloud desktop client";

    after = ["graphical-session.target"];
    partOf = ["graphical-session.target"];
    wantedBy = ["graphical-session.target"];

    unitConfig = {
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };

    path = lib.mkBefore ["/run/wrappers"];

    serviceConfig = {
      Type = "simple";
      ExecStart = lib.getExe pcloud;
      Restart = "on-failure";
      RestartSec = 5;
    };
  };
}
