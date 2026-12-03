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

"$tool_dir/Launch-foxtrot.command" --headless --editor --import --quit
"$tool_dir/Launch-foxtrot.command" --headless --export-release "Foxtrot Web" "$site_dir/foxtrot/index.html"

for asset in index.html index.js index.pck index.wasm; do
    if [ ! -s "$site_dir/foxtrot/$asset" ]; then
        printf 'Missing Foxtrot Web export file: %s\n' "$asset" >&2
        exit 1
    fi
done

cp -- "$tool_dir/pages/index.html" "$site_dir/index.html"
