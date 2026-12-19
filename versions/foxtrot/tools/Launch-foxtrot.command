#!/bin/sh
set -eu
project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
if [ -n "${GODOT_BIN:-}" ]; then
    engine=$GODOT_BIN
elif [ -x "$project_dir/../epsilon/.tools/Godot.app/Contents/MacOS/Godot" ]; then
    engine="$project_dir/../epsilon/.tools/Godot.app/Contents/MacOS/Godot"
elif command -v godot >/dev/null 2>&1; then
    engine=$(command -v godot)
else
    printf '%s\n' 'Godot 4.6 is required. Set GODOT_BIN or put godot on PATH.' >&2
    exit 1
fi
# The running First Bites supervisor calls this entry point on every restart.
kit="$project_dir/art/source/full-maps/first-bites-copper-maple-study/sprite-kit"
case " $* " in
    *" --debug "*"res://game/sluice/play/sluice_first_bites.tscn "*)
        if [ -f "$kit/debug_build.py" ]; then
            target=$(PYTHONDONTWRITEBYTECODE=1 "$project_dir/.venv/bin/python" "$kit/debug_build.py")
            GODOT_BIN="$engine" exec "$target/tools/Launch-foxtrot.command" "$@"
        fi ;;
esac
if [ "${FOXTROT_EXPORTED_APP:-0}" = 1 ] && [ -z "${GODOT_BIN:-}" ]; then
    printf '%s\n' 'Set GODOT_BIN to the exported application executable.' >&2
    exit 1
fi
if [ "$(uname -s)" = Darwin ] && [ "${FOXTROT_EXPORTED_APP:-0}" != 1 ]; then
    engine=$(command -v "$engine")
    mode=player
    if [ "$#" -eq 0 ]; then
        mode=debug
    fi
    for arg in "$@"; do
        case "$arg" in
            --|++) break ;;
            --editor|-e|--debug|-d|res://debug/*) mode=debug ;;
        esac
    done
    engine=$(python3 "$project_dir/tools/prepare-macos-app.py" "$engine" "$mode")
fi
mkdir -p "$project_dir/.godot/logs"
autumn_textures_current() {
    for asset in "$@"; do
        atlas="$project_dir/debug/sluice/autumn/$asset.png"
        digest=$(md5 -q "$atlas") || return 1
        autumn_texture_current || return 1
    done
}

autumn_texture_current() {
    [ -f "$atlas.import" ] || return 1
    texture=$(sed -n 's|^path="res://\(.*\)"$|\1|p' "$atlas.import")
    [ -f "$project_dir/$texture" ] &&
        grep -Fqx "source_md5=\"$digest\"" "$project_dir/${texture%.ctex}.md5"
}

if [ "${mode:-}" = debug ]; then
    # Direct scene launches bypass the editor's import scan. A repacked
    # sheet must be imported before the new catalog can address its sprites.
    for arg in "$@"; do
        case "$arg" in
            --|++|--editor|-e|--import) break ;;
            res://game/sluice/play/sluice_first_bites.tscn|res://game/sluice/play/sluice_key_level.tscn|res://game/sluice/play/sluice_portal_crossing.tscn)
                assets=atlas
                case "$arg" in
                    */sluice_first_bites.tscn|*/sluice_key_level.tscn|*/sluice_portal_crossing.tscn)
                        for file in "$project_dir"/debug/sluice/autumn/maple/sprites/*.png; do
                            assets="$assets maple/sprites/$(basename "$file" .png)"
                        done
                        for file in "$project_dir"/debug/sluice/autumn/maple/key_garden/sprites/*.png; do
                            assets="$assets maple/key_garden/sprites/$(basename "$file" .png)"
                        done ;;
                esac
                if ! autumn_textures_current $assets; then
                    "$engine" --path "$project_dir" --log-file "$project_dir/.godot/logs/autumn-import.log" --headless --editor --import --quit
                    if ! autumn_textures_current $assets; then
                        echo "Autumn texture import failed. Check .godot/logs/autumn-import.log" >&2
                        exit 1
                    fi
                fi
                break ;;
        esac
    done
fi
if [ "${FOXTROT_EXPORTED_APP:-0}" = 1 ]; then
    exec "$engine" --log-file "$project_dir/.godot/logs/foxtrot.log" "$@"
fi
exec "$engine" --path "$project_dir" --log-file "$project_dir/.godot/logs/foxtrot.log" "$@"
