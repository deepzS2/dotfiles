{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (config) window-manager;

  cfg = config.idle;

  niriCmds = {
    on = "niri msg action power-on-monitors";
    off = "niri msg action power-off-monitors";
  };

  mangoCmds = {
    on = "mmsg dispatch enable_monitor";
    off = "mmsg dispatch disable_monitor";
  };

  commands =
    if window-manager == "mango"
    then mangoCmds
    else niriCmds;
in {
  options.idle = {
    lock = lib.mkOption {
      type = lib.types.int;
      description = "Time in seconds to lock screen.";
      example = 300;
    };

    dpms = lib.mkOption {
      type = lib.types.int;
      description = "Time in seconds to turn off monitors.";
      example = 330;
    };

    suspend = lib.mkOption {
      type = lib.types.nullOr lib.types.int;
      description = "Time in seconds to suspend.";
      example = 1800;
    };
  };

  config = {
    packages = [
      pkgs.swayidle
      pkgs.brightnessctl
    ];

    xdg.config.files."swayidle/config".text = ''
      timeout 150 'brightnessctl -s set 10'
        resume 'brightnessctl -r'

      timeout 150 'brightnessctl -sd rgb:kbd_backlight set 0'
        resume 'brightnessctl -rd rgb:kbd_backlight'

      timeout ${toString cfg.lock} 'loginctl lock-session'

      timeout ${toString cfg.dpms} '${commands.off}'
        resume '${commands.on} && brightnessctl -r'

      ${lib.optionalString (cfg.suspend != null) ''
        timeout ${toString cfg.suspend} 'systemctl suspend'
      ''}

      lock 'sheez ipc call lockScreen toggle'
      before-sleep 'loginctl lock-session'
      after-resume '${commands.on}'
    '';

    systemd.services.swayidle = {
      wantedBy = ["graphical-session.target"];

      unitConfig = {
        Description = "Swayidle";
        ConditionEnvironment = "WAYLAND_DISPLAY";
        After = ["graphical-session.target"];
        PartOf = ["graphical-session.target"];
      };

      serviceConfig = {
        ExecStart = "${lib.getExe pkgs.swayidle} -w";
        Restart = "on-failure";
        RestartSec = "5";
      };

      restartTriggers = [
        config.xdg.config.files."swayidle/config".source
      ];
    };
  };
}
