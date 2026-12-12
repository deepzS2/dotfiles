{
  pkgs,
  inputs,
  ...
}: {
  systemd.user.services.xdg-desktop-portal-wlr = {
    environment.XDPW_PERSIST_MODE = "permanent";
  };

  xdg.portal = {
    enable = true;

    wlr = {
      enable = true;

      settings.screencast = {
        chooser_type = "simple";
        chooser_cmd = "${pkgs.slurp}/bin/slurp -f %o -or";
        max_fps = 60;
      };
    };

    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-wlr
      pkgs.xdg-desktop-portal-gnome
      inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    config.mango = {
      default = ["gtk"];

      "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
      "org.freedesktop.impl.portal.ScreenCast" = ["wlr"];
      "org.freedesktop.impl.portal.Screenshot" = ["wlr"];
    };
  };
}
