{pkgs, lib, ...}: {
  environment.systemPackages = [pkgs.qpwgraph];

  programs.obs-studio = {
    enable = true;

    plugins = with pkgs.obs-studio-plugins; [obs-pipewire-audio-capture obs-vaapi];
  };

  programs.gpu-screen-recorder = {
    enable = true;
    ui.enable = true;
  };

  systemd.services.gpu-screen-recorder-ui = {
    description = "GPU Screen Recorder UI";

    after = ["graphical-session-pre.target"];
    partOf = ["graphical-session.target"];
    wantedBy = ["graphical-session.target"];

    serviceConfig = {
      ExecStart = lib.getExe pkgs.gpu-screen-recorder-ui;
      Restart = "on-failure";
      RestartSec = 3;
    };
  };
}
