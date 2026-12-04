{
  lib,
  pkgs,
  self,
  inputs,
  ...
}: let
  emacsPkg = inputs.demacz.packages.${pkgs.stdenv.hostPlatform.system}.default;
in {
  packages = [
    emacsPkg
    pkgs.hledger
    pkgs.davmail
  ];

  systemd.services = {
    emacs = {
      wantedBy = ["graphical-session.target"];
      after = [
        "graphical-session.target"
        "network.target"
      ];
      description = "Emacs: the extensible, self-documenting text editor";
      serviceConfig = {
        Type = "notify";
        ExecStart = "${emacsPkg}/bin/emacs --fg-daemon";
        ExecStop = "${emacsPkg}/bin/emacsclient --eval (kill-emacs)";
        Restart = "on-failure";
      };
    };

    davmail = {
      wantedBy = ["graphical-session.target"];
      unitConfig = {
        Description = "DavMail POP/IMAP/SMTP Exchange Gateway";
        After = [
          "graphical-session.target"
          "network.target"
        ];
      };
      serviceConfig = {
        Type = "exec";
        ExecStart = "${lib.getExe pkgs.davmail} ${self}/config/davmail.properties";
        Restart = "on-failure";

        CapabilityBoundingSet = [""];
        DeviceAllow = [""];
        LockPersonality = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateTmp = true;
        PrivateUsers = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectSystem = "strict";
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        RemoveIPC = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = "@system-service";
        SystemCallErrorNumber = "EPERM";
        UMask = "0077";
      };
    };
  };
}
