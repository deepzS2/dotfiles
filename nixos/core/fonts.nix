{pkgs, ...}: {
  fonts = {
    packages = [
      (pkgs.iosevka-bin.override {variant = "Aile";})
      pkgs.atkinson-hyperlegible-next
      pkgs.nerd-fonts.iosevka
      pkgs.nerd-fonts.atkynson-mono
      pkgs.nerd-fonts.iosevka-term
      pkgs.roboto
      pkgs.icomoon-feather
      pkgs.noto-fonts-color-emoji
    ];

    fontconfig = {
      enable = true;
      hinting.autohint = true;
      defaultFonts = {
        emoji = ["Noto Color Emoji"];
        monospace = ["Iosevka Nerd Font Mono"];
        sansSerif = ["Iosevka Nerd Font Propo"];
      };
    };
  };
}
