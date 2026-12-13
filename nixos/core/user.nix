{
  lib,
  pkgs,
  config,
  self,
  inputs,
  ...
}: let
  hjemCore = import "${self}/lib/import-tree.nix" lib "${self}/hjem/core";
in {
  users.users.deepz = {
    isNormalUser = true;
    description = "Alan";
    extraGroups = ["networkmanager" "wheel" "audio" "docker"];
    shell = pkgs.nushell;
  };

  environment.shells = [pkgs.nushell];
  services.gvfs.enable = true; # luciole requirements

  # make polkit work with keepassxc
  security.polkit.enable = true;
  environment.systemPackages = [
    (pkgs.runCommand "keepassxc-polkit-policy" {} ''
      mkdir -p $out/share/polkit-1/actions

      cp ${pkgs.keepassxc}/share/polkit-1/actions/*.policy \
      $out/share/polkit-1/actions/
    '')
  ];

  hjem = {
    clobberByDefault = true;
    specialArgs = {inherit inputs self;};
    extraModules = hjemCore ++ [inputs.luciole.hjemModules.default];

    users.deepz = {
      directory = "/home/deepz";
      window-manager = lib.mkDefault config.window-manager;
    };
  };
}
