{
  lib,
  pkgs,
  inputs,
  ...
}: let
  inherit (pkgs) writeShellApplication;
  system = pkgs.stdenv.hostPlatform.system;
in {
  packages = [
    inputs.sheez.packages.${system}.default
    pkgs.wl-clipboard
    pkgs.wl-clip-persist
    pkgs.cliphist
    pkgs.gnupg
    pkgs.pinentry-qt
    pkgs.networkmanager

    # Clipboard manager
    (writeShellApplication {
      name = "cliphistory";
      runtimeInputs = [pkgs.rofi pkgs.wl-clipboard pkgs.cliphist];
      text = builtins.readFile ./cliphistory.sh;
    })

    # Notification helper
    (writeShellApplication {
      name = "send_notification";
      runtimeInputs = [pkgs.pulseaudio pkgs.libnotify];
      text = builtins.readFile ./send_notification.sh;
    })

    # Password menu
    (writeShellApplication {
      name = "passmenu";
      runtimeInputs = [pkgs.rofi pkgs.passage pkgs.rage pkgs.pinentry-qt];
      text = builtins.readFile ./passmenu.sh;
    })

    # Screenshot
    (writeShellApplication {
      name = "screenshot";
      runtimeInputs = [pkgs.grim pkgs.slurp pkgs.satty pkgs.wl-clipboard pkgs.wayfreeze];
      text = builtins.readFile ./screenshot.sh;
    })

    # WiFi menu
    (writeShellApplication {
      name = "wifimenu";
      runtimeInputs = [pkgs.networkmanager pkgs.rofi];
      text = builtins.readFile ./wifimenu.sh;
    })

    # Wallpaper switcher
    (writeShellApplication {
      name = "wallpaper-switcher";
      runtimeInputs = [
        pkgs.gowall
        pkgs.rofi
        pkgs.coreutils
        pkgs.jq
        inputs.matugen.packages.${system}.default
      ];
      text = builtins.readFile ./wallpaper-switcher.sh;
    })

    # GSR organizer
    (writeShellApplication {
      name = "gsr-organizer";
      text = builtins.readFile ./gsr-organizer.sh;
    })

    # Setup initialization
    (writeShellApplication {
      name = "initialize_setup";
      text = builtins.readFile ./initialize_setup.sh;
    })
  ];

  xdg.config.files.".gnupg/gpg-agent.conf".text = ''
    pinentry-program ${lib.getExe pkgs.pinentry-qt}
  '';
}
