{
  lib,
  pkgs,
  self,
  inputs,
  ...
}: let
  emacsPkg = inputs.demacz.packages.${pkgs.stdenv.hostPlatform.system}.default;

  davmailPkg = pkgs.davmail.overrideAttrs (old: {
    postInstall =
      (old.postInstall or "")
      + ''
        wrapProgram $out/bin/davmail \
          --set SWT_GTK3 1 \
          --set SWT_GTK4 0 \
          --prefix LD_LIBRARY_PATH : ${
          lib.makeLibraryPath [
            pkgs.webkitgtk_4_1
          ]
        }
      '';
  });
in {
  packages = [
    emacsPkg
    davmailPkg
    pkgs.hledger
  ];

  systemd.services = {
    emacs = {
      enableDefaultPath = false;

      wantedBy = ["graphical-session.target"];
      partOf = ["graphical-session.target"];

      after = ["network.target"];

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
        ExecStart = "${lib.getExe davmailPkg} ${self}/config/davmail.properties";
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
        StateDirectory = "davmail";
        StateDirectoryMode = "0700";
        WorkingDirectory = "%S/davmail";
        StandardOutput = "journal";
        StandardError = "journal";
        SyslogIdentifier = "davmail";
      };
    };
  };
}
