# First Bites · revision 04 visual review

[Native comparison](review/comparison.png) · [Component and assembly gallery](gallery.html) · [Play the isolated scene](http://127.0.0.1:59947/) · [Design and reuse boundaries](design.md) · [Revision 03 and production kit audit](audit.md)

The left panel is the approved painting. The right panel is Chromium’s capture of the isolated Godot game at the same 1460 × 888 resolution. The live game retains Charlie, his eyes and bandana, dynamic shadows, input and HUD. Berries are the forage sample. The pear and crabapple are placeholders. The gate maple, bank silhouettes, altar surfaces and floor lighting come from registered components. Press F6 in the game to view the socket swap and F7 to toggle foliage wind.

## Native landscape comparison

| Comparison | Identical RGB pixels | Interpretation |
|---|---:|---|
| Approved painting → live game | 1,209,660 / 1,296,480 (93.30341%) | Includes every pixel in the frame. |
| Approved painting → static environment | 1,261,383 / 1,296,480 (97.29290%) | The painted Charlie and fruit have been removed and their underlying soil or altar restored. |
| Static environment outside those source changes | 1,261,383 / 1,261,383 (100%) | Exact across terrain, gate maple, banks and altars. |
| Static environment → reconstructed revision 03 empty reference | 1,296,480 / 1,296,480 (100%) | Independent comparison target assembled from the preserved earlier source layers. Maximum channel error zero. |

The 35,097-pixel exclusion in row three is calculated by comparing the approved painting with the prior empty reference before inspecting the candidate. No pixel is excluded in the first, second or fourth row. The 50% blend superimposes both entire images. White in the binary difference means at least one RGB channel changed. [Transparent overlay](review/transparent-game.png) · [50% blend](review/blend-50.png) · [RGB differences](review/difference-rgb.png) · [Binary differences](review/difference-binary.png) · [Source exclusion mask](review/intent-mask.png) · [Regional counts](review/coverage.json)

**Intentional live differences.** Foxtrot draws Charlie’s current profile, eyes, scarf, body and cast shadow over the restored earth. The berry sample and the two placeholder fruits use the runtime placement and shadow treatment above the restored slabs. The live frame adds the dashed boundary, player and profile labels, gate title, score, FPS, minimap, joystick and bottom HUD. During play the fruit disappear, Charlie moves and the door panels slide with their hardware. Optional wind changes foliage at the tips. The illustrative source is a single frame.

**Registration.** The debug overlay uses the live dashed path and reports the rendered food origins against cell centers. The board is 13 × 9 cells at 62 px, rooted at (327,165). Berries (3,2), pear (9,2) and crabapple (6,6) have centers (544,320), (916,320) and (730,568). Each sprite origin is eight pixels above its cell center. The route collected all three, opened the gate and reached the exit at (6,−1). [Registered landscape](review/registered.png) · [Layout readback](review/landscape.json) · [Route trace](review/route.json)

**Portrait.** The 480 × 800 capture fits a roughly 1106 × 1843 logical view, or 0.434×. The stands and dark matte beyond the approved landscape show an exploratory extension. Only the landscape is native 1× evidence. [Portrait fitted capture](review/portrait-fitted.png)

**Performance.** The capture used Godot 4.6.3, the web release export, headless Chromium, ANGLE Metal on M1 Pro and device scale factor one. The scripted route advanced simulation to reproducible states. It did not measure sustained rendered FPS. The prior 13 FPS capture and failed frame-time check remain unresolved. Revision 02 recorded 90 of 1,920 intervals over 18 ms. [Prior timing evidence](../revision-02/performance.md)

## Reproduce in a fresh temporary directory

Run from the repository root. The stager copies Foxtrot to the temporary project. The component source, native reference and existing game stay in their existing locations.

```sh
R="$PWD/versions/foxtrot/art/source/full-maps/first-bites-copper-maple-phase2-proof/review/revision-04"
PY="$PWD/versions/foxtrot/.venv/bin/python"
W=$(mktemp -d /private/tmp/first-bites-r4.XXXXXX)
"$PY" "$R/stage.py" "$W/project"
export GODOT_BIN="$PWD/versions/epsilon/.tools/Godot.app/Contents/MacOS/Godot"
"$W/project/tools/Launch-foxtrot.command" --headless --editor --import --quit
mkdir -p "$W/web" "$W/captures"
"$W/project/tools/Launch-foxtrot.command" --headless --export-release 'Foxtrot Web' "$W/web/index.html"
```

Serve the exported directory with the revision 02 COOP/COEP server. Point capture.cjs at that origin and a fresh output directory. The delivered comparison and gallery were produced from the captures in this revision’s review directory.

```sh
"$PY" -u "$R/../revision-02/serve.py" "$W/web" > "$W/origin" &
# Wait for the local server to write its origin.
while [ ! -s "$W/origin" ]; do sleep 0.1; done
export PLAYWRIGHT_MODULE=/Users/axoune/Projects/axoon/bookloop/node_modules/.pnpm/playwright@1.64.0/node_modules/playwright
node "$R/capture.cjs" "$(cat "$W/origin")" "$W/captures"
```

[Geometry](shapes.py) · [Texture derivation](build.py) · [Component placement and wind](forest.gd) · [Game harness](scene.gd) · [Fresh project staging](stage.py) · [Capture](capture.cjs) · [Comparison](compare.py) · [Gallery generator](gallery.py)
