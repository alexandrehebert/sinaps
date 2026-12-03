#!/bin/sh
set -eu
if [ -n "${GODOT_BIN:-}" ]; then
  engine="$GODOT_BIN"
elif command -v godot >/dev/null 2>&1; then
  engine="$(command -v godot)"
elif [ -x "$(dirname "$0")/../.tools/Godot.app/Contents/MacOS/Godot" ]; then
  engine="$(dirname "$0")/../.tools/Godot.app/Contents/MacOS/Godot"
elif [ -x /Applications/Godot.app/Contents/MacOS/Godot ]; then
  engine=/Applications/Godot.app/Contents/MacOS/Godot
else
  echo "Godot not found. Install Godot 4.6.3 or set GODOT_BIN to its executable." >&2
  echo "Download: https://godotengine.org/download/archive/4.6.3-stable/" >&2
  exit 127
fi

# Codex's sandbox may deny the default user:// log directory on macOS.
# Use a writable, unique log for each launch (also avoids concurrent rotation).
# Keep an explicit engine --log-file, ignoring arguments meant for the game.
for argument in "$@"; do
  case "$argument" in
    --log-file) exec "$engine" "$@" ;;
    --|++) break ;;
  esac
done
project_dir="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
log_dir="$project_dir/.godot/launcher-logs"
mkdir -p "$log_dir"
log_file="$(mktemp "$log_dir/godot.XXXXXX")"
echo "Godot log: $log_file" >&2
exec "$engine" --log-file "$log_file" "$@"
