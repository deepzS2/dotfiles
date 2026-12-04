{
  inputs,
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.bootloader;
in {
  imports = [
    inputs.lanzaboote.nixosModules.lanzaboote
  ];

  options.bootloader.secure.enable = lib.mkEnableOption "Enable Secure Boot with Lanzaboote";

  config = {
    nixpkgs.overlays = [inputs.nix-cachyos-kernel.overlays.pinned];

    environment.systemPackages = with pkgs; [
      sbctl
      efibootmgr
    ];

    boot = {
      kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;

      loader = {
        timeout = 5;
        efi.canTouchEfiVariables = true;

        systemd-boot = {
          enable = !cfg.secure.enable;
          configurationLimit = 3;
          editor = false;
        };
      };

      lanzaboote = {
        enable = cfg.secure.enable;
        pkiBundle = "/var/lib/sbctl";
        configurationLimit = 3;

        settings = {
          default = "nixos-*";
          editor = false;
          console-mode = "auto";
        };
      };
    };
  };
}
