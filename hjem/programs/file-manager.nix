{
  pkgs,
  self,
  ...
}: {
  packages = [pkgs.superfile];

  programs.luciole = {
    enable = true;
    settings.browser.view_mode = "grid";
  };

  xdg.config.files."superfile/config.toml".source = "${self}/config/superfile.toml";
}
