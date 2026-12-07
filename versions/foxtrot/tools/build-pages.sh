#!/bin/sh
set -eu

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ] || { [ "$#" -eq 2 ] && [ "$2" != "--desktop-only" ]; }; then
    printf 'Usage: %s OUTPUT_DIRECTORY [--desktop-only]\n' "$0" >&2
    exit 2
fi

tool_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
mkdir -p -- "$1"
site_dir=$(CDPATH= cd -- "$1" && pwd)
release=$(python3 -c 'from uuid import uuid4; print(uuid4().hex)')
executable="game-$release"

export_web() {
    preset=$1
    destination=$2
    mkdir -p -- "$destination"
    "$tool_dir/Launch-foxtrot.command" --headless --export-release "$preset" "$destination/$executable.html"
    for extension in html js pck wasm; do
        if [ ! -s "$destination/$executable.$extension" ]; then
            printf 'Missing %s export file: %s.%s\n' "$preset" "$executable" "$extension" >&2
            exit 1
        fi
    done
    cp -- "$destination/$executable.html" "$destination/index.html"
    printf '%s\n' "$release" > "$destination/release.txt"
}

"$tool_dir/Launch-foxtrot.command" --headless --editor --import --quit
export_web "Foxtrot Web" "$site_dir/foxtrot"
rm -- "$site_dir/foxtrot/$executable.html"
cp -- "$tool_dir/pages/social-preview.png" "$site_dir/foxtrot/social-preview.png"
cp -- "$tool_dir/pages/index.html" "$site_dir/index.html"

if [ "${2:-}" != "--desktop-only" ]; then
    mobile_dir="$site_dir/foxtrot/mobile"
    export_web "Foxtrot Mobile Web" "$mobile_dir"
    cp -- "$tool_dir/pages/manifest.webmanifest" "$tool_dir/pages/icon-192.png" \
        "$tool_dir/pages/icon-512.png" "$mobile_dir"
    sed "s/__FOXTROT_RELEASE__/$release/g" "$tool_dir/pages/mobile-worker.js" > "$mobile_dir/worker.js"
fi
