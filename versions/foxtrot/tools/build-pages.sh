#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
    printf 'Usage: %s OUTPUT_DIRECTORY\n' "$0" >&2
    exit 2
fi

tool_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
mkdir -p -- "$1"
site_dir=$(CDPATH= cd -- "$1" && pwd)
mkdir -p -- "$site_dir/foxtrot"
release=$(python3 -c 'from uuid import uuid4; print(uuid4().hex)')
executable="game-$release"

"$tool_dir/Launch-foxtrot.command" --headless --editor --import --quit
"$tool_dir/Launch-foxtrot.command" --headless --export-release "Foxtrot Web" "$site_dir/foxtrot/$executable.html"

for extension in html js pck wasm; do
    if [ ! -s "$site_dir/foxtrot/$executable.$extension" ]; then
        printf 'Missing Foxtrot Web export file: %s.%s\n' "$executable" "$extension" >&2
        exit 1
    fi
done

mv -- "$site_dir/foxtrot/$executable.html" "$site_dir/foxtrot/index.html"
printf '%s\n' "$release" > "$site_dir/foxtrot/release.txt"
cp -- "$tool_dir/pages/social-preview.png" "$site_dir/foxtrot/social-preview.png"
cp -- "$tool_dir/pages/index.html" "$site_dir/index.html"
