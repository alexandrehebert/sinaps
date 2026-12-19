# First Bites · maple threshold slice

[Native comparison](review/comparison.png) · [Interactive asset gallery and blend](gallery.html) · [Isolated Godot slice](http://127.0.0.1:60720/) · [Move, duplicate and remove the fern](review/move-and-reuse.webp)

The review covers **782 × 266 native pixels** from x=54 to 835 and y=0 to 265 in the approved First Bites painting. That window includes the threshold, the southwest root flare, both foliage colors, one boulder, the fern and the upper diagonal light. It stops above the forage. The scenery is planted in full-map coordinates and the camera offset is applied once. Both comparison panels preserve one image pixel per gameplay pixel. [Exact comparison region](review/reference-region.png) · [Godot capture](review/godot.png)

## Artwork and iteration

The built-in image generator painted complete isolated objects against alpha using the approved painting as its reference. No scenery pixels from the approved map were used to make sprite textures. The art pass lowered the generated color count, adjusted color ramps and sampled the new art onto a two-game-pixel grid. The full-resolution results and prompts remain in [sources](sources/). The tall original fern was too finely divided. The selected fern uses five wider fronds. Separate red and copper front fans sit over darker rear sprays. The rear root carries moss and bark grain. A second, more restrained fork replaces an earlier twisted root whose right toe ended above the soil. Both toes now reach the ground line.

The gate is an independently generated fixture. Its arch and two fitted door leaves were separated from **that new fixture** in local asset coordinates. The brass rings belong to the door panels. The lintel is a separate sprite; the miter, peg and end grain move with it.

The native clay material is periodic on both axes. Warmth comes from a separately authored translucent wash with two brighter pools and softer secondary flecks. No underlying soil travels with the light. The rear canopy casts a separate scene shade. Object contacts are soft procedural children of their owners. [Clay and light separately](review/materials.png)

## Construction

| Prefab or material | Pivot, attachment and draw order |
|---|---|
| Rear canopy and front fans | Mount at a branch seat inside each silhouette. The red and copper front fans have independently painted contours. The small red growth uses the shaded red spray at a smaller native resolution. Rear sprays sit behind wood and the broad front fans draw above it. |
| Maple root section | A rear bough, broad mossy buttress and forward fork are separate sprites with separate local pivots. The toe of the forward fork registers at (622,185). The root prefab can be lifted while the bark, moss and soil behind it remain visible. [Lift comparison](review/root-lift.png) |
| Gate | Separate crossbars, arch and plank leaves. The masonry and both doors share the (730,179) threshold socket. A pivot outside the trimmed texture on one leaf is intentional. The door is closed for this visual review. |
| Stone and fern | Stone contact at (285,176) and fern contact at (339,169). The fern draws in front of the stone. Each prefab carries its own contact. |
| Terrain and light | Native 128 × 128 clay tile. The diagonal-light sprite is placed at (190,154), below the roots and props. |

[Native dimensions, pivots, tint, contact radii, z-order and placements](manifest.json) · [Editable Godot prefabs](prefabs/) · [Each asset on transparency](gallery.html)

## Verification and remaining differences

Press **Space** in the isolated scene to move the fern, show both instances, remove them and restore the original. Press **R** to lift or restore the forward fork. The test compares five actual Godot captures. The two copies have disjoint footprints; the vacated pixels return exactly to the fern-free image. Restoring the original reproduces the starting frame. The gallery also lets you drag each source sprite across transparency or a new tiled surface. [Captured checks](review/checks.json)

The reference’s canopy tips hang lower and are more irregular. The new foreground fan has a more pronounced red underside; the rear sprays contain more distinct small leaves. The new fork has a narrower upper neck and cleaner bark planes. Its left toe and the broad mossy root overlap differently. The stone has a wider, flatter lit face, and the fern’s outer fronds bend at different heights. The new gate has brighter, more uniform masonry and slightly different ring proportions. The principal light pools follow the same diagonal, but their spacing, intensity and transition into clay are still visibly different. The 50% blend and absolute RGB difference include the entire slice without exclusions. [Blend](review/overlay.png) · [Difference](review/difference.png)

Previous candidates, the approved painting and the production game remain unchanged. This is a native landscape art test, with no gameplay, portrait or sustained frame-time qualification.

## Reproduction

From the repo root, use the Foxtrot interpreter. The only runtime dependencies staged in the temporary project are new sprites, scene files, study controls, shader and standard launcher support.

```sh
R="$PWD/versions/foxtrot/art/source/full-maps/forest-maple-slice-01"
PY="$PWD/versions/foxtrot/.venv/bin/python"
"$PY" "$R/build.py"
"$PY" "$R/export_scenes.py"
"$PY" "$R/materials.py"
W=$(mktemp -d /private/tmp/fb-maple-slice.XXXXXX)
"$PY" "$R/stage.py" "$W/project"
export GODOT_BIN="$PWD/versions/epsilon/.tools/Godot.app/Contents/MacOS/Godot"
"$W/project/tools/Launch-foxtrot.command" --headless --editor --import --quit
mkdir "$W/web"
"$W/project/tools/Launch-foxtrot.command" --headless --export-release Review "$W/web/index.html"
"$PY" -u "$R/../first-bites-copper-maple-phase2-proof/review/revision-02/serve.py" "$W/web" > "$W/origin" &
while [ ! -s "$W/origin" ]; do sleep 0.1; done
export PLAYWRIGHT_MODULE=/Users/axoune/Projects/axoon/bookloop/node_modules/.pnpm/playwright@1.64.0/node_modules/playwright
node "$R/capture.cjs" "$(head -1 "$W/origin")" "$R/review"
"$PY" "$R/review.py"
```
