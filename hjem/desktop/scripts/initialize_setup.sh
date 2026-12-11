exec_bg() {
  "$@" >/dev/null 2>&1 &
}

send_notification sys

exec_bg wl-clip-persist --clipboard regular --reconnect-tries 0
exec_bg wl-paste -t image --watch cliphist store
exec_bg wl-paste -t text --watch cliphist store
exec_bg hypridle
exec_bg awww-daemon
exec_bg sheez

# programs
exec_bg obs --minimize-to-tray --startreplaybuffer
exec_bg pcloud
exec_bg vesktop --ozone-platform=wayland
exec_bg keepassxc --minimized

sleep 1

if theme-switcher --restore 2>/dev/null; then
  send_notification notify "Theme restored"
fi
