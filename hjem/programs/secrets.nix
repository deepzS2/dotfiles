{
  pkgs,
  lib,
  ...
}: {
  packages = [pkgs.age pkgs.passage pkgs.keepassxc];

  xdg.config.files."keepassxc/keepassxc.ini" = {
    generator = lib.generators.toINI {};
    value = {
      Browser.Enabled = true;
      FdoSecrets.Enabled = true;
      Security.IconDownloadFallback = true;

      GUI = {
        ApplicationTheme = "dark";
        Language = "pt_BR";
        MinimizeOnClose = true;
        MinimizeOnStartup = true;
        ShowTrayIcon = true;
        TrayIconAppearence = "monochrome-dark";
      };
    };
  };
}
