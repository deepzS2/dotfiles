set -eu

file="$1"

[ "${2:-}" = "replay" ] || exit 0
[ -f "$file" ] || exit 0

game_dir="$(dirname "$file")"
filename="$(basename "$file")"

month="$(date -r "$file" +%Y-%m)"

destination="$game_dir/$month"
mkdir -p "$destination"

mv -n -- "$file" "$destination/$filename"
