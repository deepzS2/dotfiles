{pkgs, ...}: {
  environment.systemPackages = [pkgs.qpwgraph pkgs.obs-studio-plugins.obs-vkcapture pkgs.obs-cmd];

  programs.obs-studio = {
    enable = true;

    plugins = builtins.attrValues {
      inherit (pkgs.obs-studio-plugins) obs-pipewire-audio-capture obs-vkcapture obs-vaapi;
    };
  };
}
