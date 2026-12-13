{
  pkgs,
  self,
  ...
}: {
  packages = [pkgs.age pkgs.passage pkgs.keepassxc];

  # copying so you can change keepassxc settings in
  # the GUI
  xdg.config.files."keepassxc/keepassxc.ini" = {
    type = "copy";
    source = "${self}/config/keepassxc.ini";
    permissions = "644";
  };

  systemd.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = ["graphical-session.target"];
    after = ["graphical-session.target"];
    wants = ["graphical-session.target"];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };
}
