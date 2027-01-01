{
  lib,
  pkgs,
  inputs,
  config,
  ...
}: let
  cacheDirectory = "${config.xdg.cache.directory}/rmpc";
  socket = "mpd/socket";
  address = "/run/user/1000/${socket}";
  rmpcPackages = inputs.rmpc.packages.${pkgs.stdenv.hostPlatform.system};
in {
  assertions = [
    {
      assertion = config.systemd.services ? mpd;
      message = "rmpc requires mpd";
    }
  ];

  packages = [rmpcPackages.rmpc rmpcPackages.rmpcd pkgs.beets pkgs.yt-dlp pkgs.ffmpeg];

  xdg.config.files = {
    "rmpc/config.ron".text = ''
      (
        address: "${address}",
        cache_dir: Some("${cacheDirectory}"),
      )
    '';

    "rmpcd/init.lua".text = ''
      local notify = rmpcd.install({ url = "https://github.com/rmpc-org/rmpcd-notify.git" })

      notify:setup({
        enabled = true,
      })

      return {
        address = "${address}",
        mpris = true,
      }
    '';

    "yt-dlp/config".text = ''
      --embed-metadata
    '';

    "beets/config.yaml" = {
      generator = lib.generators.toYAML {};
      value = {
        directory = "${config.directory}/Music";
        library = "${config.xdg.data.directory}/beets.db";

        plugins = [
          "musicbrainz"
          "deezer"
          "chroma"
          "fromfilename"
          "fetchart"
          "embedart"
        ];

        import = {
          move = true;
          write = true;
          quiet_fallback = "skip";
        };

        match = {
          preferred.original_year = true;

          distance_weights = {
            missing_tracks = 0.0;
          };

          max_rec = {
            missing_tracks = "strong";
          };
        };

        fetchart = {
          auto = true;
          fetch_for_asis = true;
        };

        embedart.auto = true;

        paths = {
          default = "$albumartist/$album/$track - $title";
          singleton = "$artist/Singles/$title";
        };
      };
    };
  };

  systemd.services.rmpcd = {
    description = "RMPC Companion Daemon";

    path = [pkgs.git];

    requires = ["mpd.socket"];
    after = ["mpd.socket"];

    wantedBy = ["default.target"];

    serviceConfig = {
      Type = "simple";
      ExecStart = lib.getExe rmpcPackages.rmpcd;
      Restart = "on-failure";
      RestartSec = 3;
    };
  };
}
