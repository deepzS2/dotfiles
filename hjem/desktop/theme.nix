{
  pkgs,
  inputs,
  self,
  lib,
  ...
}: let
  system = pkgs.stdenv.hostPlatform.system;

  gtkSettingsIni = {
    generator = lib.generators.toINI {};
    value = {
      Settings = {
        gtk-theme-name = "Kanagawa-Dark";
        gtk-icon-theme-name = "Kanagawa";
        gtk-application-prefer-dark-theme = 1;
        gtk-cursor-theme-name = "Bibata-Modern-Classic";
        gtk-cursor-theme-size = 24;
      };
    };
  };
in {
  packages = [
    inputs.matugen.packages.${system}.default
    self.packages.${system}.kanagawa-gtk-theme
    pkgs.gowall
    pkgs.awww
    pkgs.bibata-cursors
    pkgs.kanagawa-icon-theme
  ];

  xdg.config.files = {
    "matugen".source = "${self}/config/matugen";
    "gowall/config.yml".source = "${self}/config/gowall.yml";

    "gtk-3.0/settings.ini" = gtkSettingsIni;
    "gtk-4.0/settings.ini" = gtkSettingsIni;

    "icons/default/index.theme".text = ''
      [Icon Theme]
      Name = Default
      Comment = Default Cursor Theme
      Inherits = Bibata-Modern-Classic
    '';
  };

  environment.sessionVariables = {
    XCURSOR_THEME = "Bibata-Modern-Classic";
    XCURSOR_SIZE = "24";
  };
}
