exec_bg() {
  "$@" >/dev/null 2>&1 &
}

send_notification sys

exec_bg wl-paste -t image --watch cliphist store
exec_bg wl-paste -t text --watch cliphist store

# programs
exec_bg discord-phoenix
exec_bg keepassxc --minimized
exec_bg gsr-ui launch-daemon

sleep 1

if wallpaper-switcher --restore; then
  send_notification notify "Theme restored"
fi
