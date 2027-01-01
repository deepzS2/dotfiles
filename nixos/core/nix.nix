{
  inputs,
  pkgs,
  ...
}: {
  imports = [inputs.ncro.nixosModules.ncro];

  nixpkgs.config.allowUnfree = true;

  nix = {
    nixPath = ["nixpkgs=${inputs.nixpkgs}"];

    gc.automatic = false;

    optimise = {
      automatic = true;
      dates = ["daily"];
    };

    settings = {
      experimental-features = ["nix-command" "flakes"];
      substituters = ["http://localhost:9999"];
      trusted-users = ["@wheel"];
    };
  };

  environment.systemPackages = [pkgs.libnotify pkgs.vim pkgs.wget pkgs.sbctl pkgs.firefox];
  services = {
    printing.enable = true;
    flatpak.enable = true;

    # Nix Cache Router Optimizer
    ncro = {
      enable = true;
      port = 9999;
      openFirewall = true;
      settings.upstreams = [
        {
          url = "https://cache.nixos.org";
          priority = 10;
          public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
        }
        {
          url = "https://nix-community.cachix.org";
          priority = 20;
          public_key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
        }
        {
          url = "https://niri.cachix.org";
          priority = 30;
          public_key = "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z6oezYhGhR+3W2964=";
        }
        {
          url = "https://cache.numtide.com";
          priority = 40;
          public_key = "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=";
        }
        {
          url = "https://cache.manic.systems";
          priority = 50;
          public_key = "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s=";
        }
        {
          url = "https://cache.lantian.pub/lantian";
          priority = 60;
          public_key = "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=";
        }
        {
          url = "https://noctalia.cachix.org";
          priority = 70;
          public_key = "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=";
        }
        {
          url = "https://deepzs2.cachix.org";
          priority = 80;
          public_key = "deepzs2.cachix.org-1:NaYP6Hr80zyEq00x+pm9W4KvdCr6IAy9W/3SGrvQQGg=";
        }
      ];
    };
  };

  # Tack pinning system
  programs.tack.enable = true;
}
