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
    inputs.nix-cachyos-kernel.nixosModules.cachyos-eac
    inputs.nix-cachyos-kernel.nixosModules.epic-eac
  ];

  options.bootloader = {
    secure.enable = lib.mkEnableOption "Enable Secure Boot with Lanzaboote";
    eac.enable = lib.mkEnableOption "Enable Epic's Easy Anti-Cheat modules";
  };

  config = {
    nixpkgs.overlays = [inputs.nix-cachyos-kernel.overlays.pinned];

    environment.systemPackages = with pkgs; [
      sbctl
      efibootmgr
    ];

    cachyos-eac.enable = cfg.eac.enable;
    services.epic-eac.enable = cfg.eac.enable;

    boot = {
      kernelPackages = lib.mkDefault pkgs.cachyosKernels.linuxPackages-cachyos-latest;

      loader = {
        timeout = 5;
        efi.canTouchEfiVariables = true;

        systemd-boot = {
          enable = lib.mkDefault (!cfg.secure.enable);
          configurationLimit = 3;
          editor = false;
        };
      };

      lanzaboote = lib.mkIf (!cfg.eac.enable) {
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
