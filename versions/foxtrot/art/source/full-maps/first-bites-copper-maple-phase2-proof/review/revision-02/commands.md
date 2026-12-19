# Reproduce the First Bites review

Commands run from the SINAPS repository root on macOS 26.7.3 arm64. The reviewed disposable directory was /private/tmp/first-bites-r2.sGEHSo. Use a fresh directory for a repeat. The version launcher was used for all Godot operations. It imports and exports outside the restricted sandbox, headlessly.

```sh
R=versions/foxtrot/art/source/full-maps/first-bites-copper-maple-phase2-proof/review/revision-02
PY=versions/foxtrot/.venv/bin/python
W=$(mktemp -d /private/tmp/first-bites-r2.XXXXXX)
mkdir "$W/web" "$W/captures"
"$PY" "$R/stage_revision.py" "$W/project"
export GODOT_BIN="$PWD/versions/epsilon/.tools/Godot.app/Contents/MacOS/Godot"
"$W/project/tools/Launch-foxtrot.command" --headless --editor --import --quit
"$W/project/tools/Launch-foxtrot.command" --headless --export-release 'Foxtrot Web' "$W/web/index.html"
"$PY" versions/foxtrot/tools/art_pipeline/check_sluice_pixel_art.py
```

The source sheets and reviewed textures are included. To regenerate the kit from the same sources, run `"$PY" "$R/prepare.py"` in a disposable copy before staging. During iteration, the prepared revision script and updated textures were copied into the disposable project and reimported and exported after each correction.

For this session the package was served on loopback at port 59234 with COOP same-origin and COEP require-corp. For a repeat, run the saved server in a separate terminal and use the URL it prints.

```sh
python3 "$R/serve.py" "$W/web"
```

The recording harness used Playwright 1.64.0 with its installed Chromium at device scale factor 1. The capture and live passes are separate from the performance samples. This is the sequence of final measurements and evidence calls, grouped by purpose. Set URL to the new local address on a repeat.

```sh
URL=http://127.0.0.1:59234/
export PLAYWRIGHT_MODULE=/Users/axoune/Projects/axoon/bookloop/node_modules/.pnpm/playwright@1.64.0/node_modules/playwright
node "$R/capture.cjs" "$URL" "$W/captures" capture metal
node "$R/capture.cjs" "$URL" "$W/captures" live metal
node "$R/capture.cjs" "$URL" "$W/captures" gate metal
node "$R/capture.cjs" "$URL" "$W/captures" resize metal
node "$R/capture.cjs" "$URL" "$W/captures" bench metal
node "$R/capture.cjs" "$URL" "$W/captures" bench swiftshader
node "$R/capture.cjs" "$URL" "$W/captures" bench-no-scenery swiftshader
node "$R/capture.cjs" "$URL" "$W/captures" visibility metal
node "$R/capture.cjs" "$URL" "$W/captures" confirm metal
"$PY" "$R/measure.py" "$W/captures"
```

The supplied measurement program defaults to this review’s `reviewed` directory. Pass a new capture directory as the first argument to analyze a repeat. Chromium launch flags and viewport sizes are in [capture.cjs](capture.cjs). The normal motion clip uses engine-clock timestamps. The separate controlled visual replay advances game logic at 1/60 s per step to reproduce matching poses. The FPS benchmark measures actual post-draw timestamps with normal physics.
