WALLPAPER_SOURCE="$HOME/.theme/wallpapers"
CACHE_DIR="$HOME/.cache/gowall"
LAST_SELECTION_FILE="$CACHE_DIR/last-selection.json"
PALETTE_FILE="$HOME/.config/matugen/palette.json"
MATUGEN_CONFIG="$HOME/.config/matugen/config.toml"
WALLPAPER_MENU="$HOME/.config/rofi/wallpaper-switcher.rasi"
DEFAULT_THEME="suedez"

get_wallpapers() {
  local -n arr="$1"
  local w
  for w in "$WALLPAPER_SOURCE"/*.{png,jpg,jpeg,webp}; do
    [[ -f "$w" ]] || continue
    arr+=("$w")
  done
}

is_theme_cached() {
  local theme="$1"
  local theme_cache_dir="$CACHE_DIR/$theme"
  [[ -d "$theme_cache_dir" ]] || return 1

  local -a wallpapers=()
  get_wallpapers wallpapers

  local w basename
  for w in "${wallpapers[@]}"; do
    basename=$(basename "$w")
    [[ -f "$theme_cache_dir/$basename" ]] || return 1
  done
}

convert_wallpapers() {
  local theme="$1"
  local theme_cache_dir="$CACHE_DIR/$theme"

  mkdir -p "$theme_cache_dir"

  local -a wallpapers=()
  get_wallpapers wallpapers

  local -a to_convert=()
  local w basename
  for w in "${wallpapers[@]}"; do
    basename=$(basename "$w")
    [[ -f "$theme_cache_dir/$basename" ]] || to_convert+=("$w")
  done

  [[ ${#to_convert[@]} -eq 0 ]] && return 0

  gowall convert --theme "$theme" --batch "$(
    IFS=,
    echo "${to_convert[*]}"
  )" --output "$theme_cache_dir" --yes
}

apply_colors() {
  local current_image=""

  if [[ -f "$HOME/.config/sheez/colors.json" ]]; then
    current_image=$(jq -r '.image // empty' "$HOME/.config/sheez/colors.json")
  fi

  if ! matugen json "$PALETTE_FILE" --config "$MATUGEN_CONFIG" --mode dark; then
    return 1
  fi

  if [[ -n "$current_image" ]]; then
    update_sheez_image "$current_image"
  fi

  if command -v systemctl >/dev/null 2>&1; then
    systemctl --user kill --kill-whom=main --signal=SIGUSR1 foot.service 2>/dev/null || true
  fi

  if command -v send_notification >/dev/null 2>&1; then
    send_notification notify "Colors applied"
  fi
}

update_sheez_image() {
  local image="$1"
  local colors_file="$HOME/.config/sheez/colors.json"
  [[ -f "$colors_file" ]] || return 0

  local tmp
  tmp=$(mktemp)
  jq --arg image "$image" '.image = $image' "$colors_file" >"$tmp"
  mv "$tmp" "$colors_file"
}

apply_wallpaper() {
  local theme="$1"
  local wallpaper="$2"
  local wallpaper_path="$CACHE_DIR/$theme/$wallpaper"

  awww img --transition-type center "$wallpaper_path"

  mkdir -p "$CACHE_DIR"
  printf '%s\n' "$theme" "$wallpaper" >"$LAST_SELECTION_FILE"
  update_sheez_image "$wallpaper_path"
  send_notification notify "Wallpaper applied" "$wallpaper"
}

ensure_default_theme() {
  local theme="$DEFAULT_THEME"

  if ! is_theme_cached "$theme"; then
    convert_wallpapers "$theme" >&2 || return 1
  fi

  local img
  for img in "$CACHE_DIR/$theme"/*.{png,jpg,jpeg,webp}; do
    [[ -f "$img" ]] || continue
    echo "$theme"
    basename "$img"
    return 0
  done

  return 1
}

restore_last_wallpaper() {
  apply_colors || return 1

  local theme="$DEFAULT_THEME"
  local wallpaper=""

  if [[ -f "$LAST_SELECTION_FILE" ]]; then
    wallpaper=$(sed -n '2p' "$LAST_SELECTION_FILE")
  fi

  if ! is_theme_cached "$theme"; then
    convert_wallpapers "$theme" || return 1
  fi

  local wallpaper_path="$CACHE_DIR/$theme/$wallpaper"

  if [[ -n "$wallpaper" && -f "$wallpaper_path" ]]; then
    awww img --transition-type center "$wallpaper_path"
    update_sheez_image "$wallpaper_path"
    return 0
  fi

  local default_theme default_wallpaper
  { IFS= read -r default_theme && IFS= read -r default_wallpaper; } < <(ensure_default_theme) || return 1

  apply_wallpaper "$default_theme" "$default_wallpaper"
}

main() {
  case "${1:-}" in
  --apply-colors)
    apply_colors
    return
    ;;
  --restore)
    restore_last_wallpaper
    return
    ;;
  "")
    ;;
  *)
    echo "Usage: wallpaper-switcher [--apply-colors|--restore]" >&2
    return 2
    ;;
  esac

  if [[ ! -d "$WALLPAPER_SOURCE" ]]; then
    echo "Wallpaper directory not found: $WALLPAPER_SOURCE" >&2
    return 1
  fi

  [[ -f "$HOME/.config/sheez/colors.json" ]] || apply_colors

  local theme="$DEFAULT_THEME"

  if ! is_theme_cached "$theme"; then
    send_notification notify "Converting wallpapers" "$theme"
    convert_wallpapers "$theme" || return 1
  fi

  local theme_cache_dir="$CACHE_DIR/$theme"
  local wallpaper
  wallpaper=$(
    for img in "$theme_cache_dir"/*.{png,jpg,jpeg,webp}; do
      [[ -f "$img" ]] || continue
      local basename
      basename=$(basename "$img")
      echo -en "${basename}\0icon\x1f${img}\n"
    done | rofi -dmenu -i -p "󰸉 Wallpaper" -theme "$WALLPAPER_MENU"
  )
  [[ -z "$wallpaper" ]] && return 0

  apply_wallpaper "$theme" "$wallpaper"
}

main "$@"
