{pkgs, ...}: let
  mkSink = name: description: {
    name = "libpipewire-module-loopback";
    args = {
      "node.description" = description;
      "audio.position" = ["FL" "FR"];

      "capture.props" = {
        "node.name" = name;
        "media.class" = "Audio/Sink";
        "node.virtual" = true;
        "priority.session" = 0;
      };

      "playback.props" = {
        "node.name" = "playback.${name}";
        "node.passive" = true;
      };
    };
  };
in {
  programs.gamemode.enable = true;

  programs.steam = {
    enable = true;
    package = pkgs.steam.override {
      extraEnv = {
        OBS_VKCAPTURE = true;
        PULSE_SINK = "gaming";
      };
    };
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    gamescopeSession.enable = true; # Microcompositor for performance and improve visuals (HDR, Stretched Res, Upscaling, etc.)
  };

  services.pipewire.extraConfig.pipewire."91-obs-routing" = {
    "context.modules" = [
      (mkSink "gaming" "Gaming")
    ];
  };

  environment.systemPackages = builtins.attrValues {
    inherit (pkgs) mangohud protonup-qt lutris bottles heroic prismlauncher epic-games-launcher;
  };
}
