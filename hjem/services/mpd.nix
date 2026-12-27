{
  lib,
  pkgs,
  config,
  ...
}: let
  dataDirectory = "${config.xdg.data.directory}/mpd";
  socket = "mpd/socket";
in {
  packages = [pkgs.mpd];

  xdg.config.files."mpd/mpd.conf".text = ''
    music_directory "${config.directory}/Music"
    playlist_directory "${config.directory}/Music/Playlists"

    db_file "${dataDirectory}/database"
    state_file "${dataDirectory}/state"
    sticker_file "${dataDirectory}/sticker.sql"

    audio_output {
      type "pipewire"
      name "MPD"
    }
  '';

  systemd = {
    services.mpd = {
      description = "Music Player Daemon";

      requires = ["mpd.socket"];
      after = ["mpd.socket" "network.target" "sound.target"];

      preStart = ''
        mkdir -p "${dataDirectory}/playlists"
      '';

      serviceConfig = {
        Type = "notify";
        ExecStart = "${lib.getExe pkgs.mpd} --no-daemon \"${config.xdg.config.directory}/mpd/mpd.conf\"";
      };
    };

    sockets.mpd = {
      description = "Music Player Daemon socket";

      listenStreams = ["%t/${socket}"];

      wantedBy = ["sockets.target"];

      socketConfig = {
        Backlog = 5;
        KeepAlive = true;
        SocketMode = "0600";
      };
    };
  };
}
