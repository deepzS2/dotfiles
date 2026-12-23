{pkgs, ...}: {
  environment.systemPackages = [pkgs.qpwgraph];

  programs.obs-studio = {
    enable = true;

    plugins = with pkgs.obs-studio-plugins; [obs-pipewire-audio-capture obs-vaapi];
  };

  programs.gpu-screen-recorder = {
    enable = true;
    ui.enable = true;
  };
}
