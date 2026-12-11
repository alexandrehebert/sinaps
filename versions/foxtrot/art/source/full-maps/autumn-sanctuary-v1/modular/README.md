# Autumn Sanctuary · modular Forest

Portal Crossing uses this artwork in Debug. First Bites now uses the [Maple Sanctuary components](../maple-kit/README.md). The [maximized launcher](../../../../../tools/Launch-first-bites-debug.command) reopens First Bites automatically. The Debug runtime copies live in [debug/sluice/autumn](../../../../../debug/sluice/autumn/). When revising the atlas, update its texture and catalog together. The paired comparison below remains a separate preview.

Both isolated Foxtrot scenes use the same [packed texture](kit/atlas.png) and [region catalog](kit/kit.json). Select **1** or **2** in the preview menu. **F2** returns. The checkbox loads the original game artwork and camera for comparison. The exported game is unchanged.

| First Bites · 28 trees | Portal Crossing · 29 trees |
| --- | --- |
| [![Clearing](review/fixed/first_bites_clean.png)](review/fixed/first_bites_clean.png) | [![River](review/portal_crossing_clean.png)](review/portal_crossing_clean.png) |
| [Earlier motion study before altar repaint](review/first_bites.mp4) · [Boundary](review/fixed/first_bites_boundary.png) · [Grid](review/fixed/first_bites_grid.png) | [Motion](review/portal_crossing.mp4) · [Boundary](review/portal_crossing_boundary.png) · [Grid](review/portal_crossing_grid.png) |
| [Wide](review/first_bites_1320.png) · [Tall](review/first_bites_650.png) · [Turn](review/first_turn.png) · [Growth](review/first_bites_long.png) · [Victory](review/first_bites_victory.png) | [Wide](review/portal_crossing_1320.png) · [Tall](review/portal_crossing_650.png) · [Crossing](review/portal_split.png) · [Opening](review/portal_opening.png) · [Victory](review/portal_crossing_victory.png) |

[Labelled pieces](review/atlas.png) · [Live actor comparison](review/comparison.png) · [Previous study](../README.md) · [Original references and prompts](../sources/prompts.md)

## Sandstone

The [populated painting and cut guide](sandstone/README.md) supply the honey sandstone ring, maple keystone and broken blocks on both maps. The upper arc crosses the roof cut, so rebuild all gate pieces together. Compare the [gate and altars](review/sandstone.png) at native size and check [panel clearance](review/portal_opening.png) during opening. The motion clips predate the sandstone pass.

## Fruit altars

The [registered composition](review/fixed/first_bites_clean.png) fixes the berries at (3, 2), the pear at (9, 2) and the crabapple at (6, 6) on every restart. See the [cell record](review/fixed/first_bites.json) and [previous spacing study](review/wider/first_bites_clean.png).

[Map painting and sprite sources](altars/prompts.md) · [Empty altars](review/first_bites_victory.png) · [Original moss bases](altars/before.png)

## Keyed gate

[Portal Crossing](review/portal_crossing_clean.png) uses a single 94 × 102 oak shutter. Five boards are joined by two continuous straps. The brass keyhole sits on the center plank at the existing key contact, one pixel left of center and 36 px above the sill. First Bites keeps its two ring-handled panels.

The previous renderer covered the handles with a darker rectangular strip and drew a lock across the split. The [compiler](bake.gd) now builds the complete keyed shutter as one atlas region. The [gate renderer](gate.gd.in) raises the entire shutter vertically and clips it inside the fixed arch. Verify [closed, key contact and half lift](review/portal-lock.png) together. The [render check](capture.gd.in) samples the keyhole and plate at rest and at half lift, checks key insertion, and completes the exit and restart. The earlier sandstone and motion studies predate this shutter.

## Open gate

The default 62 px gap let the dashed guide cross the 94 px entrance. Use both panel widths plus 6 px of clearance on each side and omit any whole dash that enters that space. The capture check verifies the guide resumes within one dash period on both sides. This affects only the Autumn guide, leaving the movement grid unchanged.

[First Bites](review/first_bites_victory.png) and [Portal Crossing](review/portal_crossing_victory.png) share the [passage lighting](gate.gd.in). The closed panels used to leave a contact shadow across the open threshold. That shadow darkened the soil before the passage did, leaving a lighter strip between the two. Fade the contact shadow with the panels. Center the floor light on the arrow’s cell and let one continuous shadow darken the same textured soil into the arch. Crop the opaque arch backing 36 px above ground so it cannot cover the transition.

Compare the [initial approach](review/first_turn.png), [fully lit approach](review/first_lit.png) and [partial opening](review/portal_opening.png) at 1×. Check luminance in consecutive 4 px strips from the arrow into the passage, averaging across 50 px of soil to distinguish a light band from individual flecks. The capture also checks the soil grain, the dark recess and panel closure on restart.

## Editing the forest

[Placements](placements.json) are the working compositions. Coordinates use native canvas pixels and the session uses 62 px cells. Edit a tree as one entry with species, ground x and y, uniform scale and color multiplier. The compiler generates a shadow and two sprites with the same transform. Crown and trunk share the root pivot, so the wind stops before their join. A prop entry has an asset name, x, y and uniform scale. Larger ground y values draw closer to the camera. Placement order breaks ties. The current variant selection uses the x coordinate for mirroring and plant tint.

The [compiler](bake.gd) reuses individual botanical, door, shadow and soil studies from the preceding kit. It reads the populated Portal Crossing painting for river details. The old perimeter groups, regional crowns and full-length river never enter the new player. New source paintings are unnecessary for rearranging the existing pieces. Preserve both populated references when introducing new art.

The single 2048 × 565 texture contains 39 regions with transparent gutters. [AtlasTexture resources](atlas.gd.in) are cached by ID. Each region records its upper left, dimensions and contact pivot. The isolated Web player stages only one scenery PNG for Autumn. Original game assets remain available for the baseline toggle.

| Family | Regions | Use |
| --- | ---: | --- |
| Trees | 6 | Scarlet maple, copper maple and spruce, each with a trunk and crown |
| Understory and details | 9 | Grass, fern, sumac, masonry, contact shade, two leaf scatters and two airborne leaves |
| Soil | 4 | Four 256 px quadrants form one repeatable 512 px material with blended edges |
| River | 10 | Two water tiles, five mossy outcrops and three separate stones. The wet margin tapers under the banks |
| Gate | 7 | Roof, two posts, arch, two sliding panels and one keyed shutter. The dark passage stays behind the panels through victory |
| Fruit altars | 3 | First Bites only. Octagonal, clipped rectangular and stepped sandstone bases with copper clasps and maple leaves |

First Bites places 142 scenery sprites and Portal Crossing places 194, excluding pooled leaves, gate panels and floor shader. Small details such as the masonry cluster, branches within a crown and moss on a bank remain part of their respective sprites. The river is a straight vertical channel. Curves and junctions would need more modules. Some stone banks overlap the dashed guide. Collision still follows the two blocked columns.

## Scenery depth

The earlier compiler appended every prop after all the trees. This put the southern ferns over the nearer orange maple crowns and the northwest masonry over the red maple. Both maps now draw water and contact shadows first, then sort scenery by its ground y coordinate at bake time. Equal-depth pieces retain their order so trunks and crowns stay paired even in a gust. The staging check rejects reversed depth and ground layers above scenery.

For First Bites, check the stones at (194, 205) against the maple rooted at (30, 416), and the ferns at (225, 887) and (412, 921) against the nearest copper crowns. Compare [calm](review/first_bites_calm.png) and [gust](review/first_bites_gust.png). On [Portal Crossing](review/portal_crossing_boundary.png), check both ends of the river and the gate. Keep the Debug catalog and packed manifest in sync.

## Motion and verification

The [weather controller](forest.gd.in) drives tip movement, gusts, six pooled leaves and downstream drift from the game clock. Ground shadows stay beneath actors and cues. Low power disables displacement and shadows and limits leaves to two. The Web test caught invisible crowns when per-instance atlas coordinates reached the shader as zero. The [wind shader](wind.gdshader.in) now uses ordinary uniforms per moving sprite. Verify rendered movement even when imports and exports log no errors. A shared texture does not imply a single draw call.

The first pass moved many tips by just one or two pixels and reduced red on the dark soil by at most 11.2%. A simple changed-pixel test passed even when movement was hard to see. Maple tips now have a 5.3 px wind setting, with 3.1 for spruce and 6.5 for fern and grass. The shader has 11 px of sampling room for peak gusts. Pairs of gold trails start every 1.1 seconds along six staggered paths, behind the scenery. Cloud coverage is weighted at 85% to soften the darkest patches without slowing the shadows. Broken cloud edges travel at 86 px/s horizontally and 16 px/s vertically, with brighter gaps and deeper shade. The sill stays clear. Check the first two seconds without steering. The rendered test requires at least 700 sampled pixels to brighten and 700 to darken by at least 12 red-channel levels, plus visible crown motion, fixed roots and pause/resume.

The [windowless WebGL run](review/render.txt) checked every tree pair, soil shading, fixed roots, falling leaves, downstream drift, pause and restart, growth, both wins, portal traversal, key pickup and passage glow. At identical times, translating the board produced zero motion-mask mismatches in samples of 27,443 and 18,765 moving pixels. Both seed-42 baseline PNGs and session records matched the reference scenes. The menu build separately accepted mouse and keyboard input on both maps. The low-power test alternated scenes four times. Two bakes matched byte for byte. The established pixel-art and map-registration checks, all 8 First Bites layouts and portal traversal tests passed.

The clips show four seconds at 12 samples per second, independent of browser performance. Short Web timings include software rendering and scheduling. They cannot establish sustained frame rate. Native rendering, physical touch, device performance and artistic approval remain open. The packaged player still uses the earlier Forest artwork.

## Reproduce from the repository root

Use the launcher outside the restricted sandbox for every Godot invocation. Review the logs for script and shader errors even after a successful exit.

```sh
study="$PWD/versions/foxtrot/art/source/full-maps/autumn-sanctuary-v1/modular"
scratch=$(mktemp -d /private/tmp/autumn-atlas.XXXXXX)
launcher=versions/foxtrot/tools/Launch-foxtrot.command
python=versions/foxtrot/.venv/bin/python
"$launcher" --headless --script "$study/bake.gd" -- "$study" "$scratch/kit"
diff -qr "$study/kit" "$scratch/kit"
"$python" "$study/stage.py" "$scratch/kit" "$scratch/player"
"$python" "$study/stage.py" "$scratch/kit" "$scratch/capture" --capture
for scene in player capture; do
    mkdir "$scratch/$scene-web"
    "$launcher" --path "$scratch/$scene" --headless --editor --import --quit
    "$launcher" --path "$scratch/$scene" --headless --export-release "Foxtrot Web" "$scratch/$scene-web/index.html"
done
"$launcher" --path "$scratch/player" --headless --script "$study/check_low_power.gd" -- --low-power
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
collector="$study/../../forest-pilot-v2/viewport/capture-web.mjs"
node "$collector" "$scratch/capture-web" "$scratch/frames" "$chrome" "PASS: Forest proposal" "Review failed"
sed -e "s/index.html'}/index.html?review=motion'}/" -e "s/CLIP: 'jpg'/CLIP: 'webp'/" -e 's/attempt < 180/attempt < 360/' "$collector" > "$scratch/motion.mjs"
node "$scratch/motion.mjs" "$scratch/capture-web" "$scratch/frames-motion" "$chrome" "PASS: Autumn motion" "Review failed"
"$python" -m http.server 8877 --bind 127.0.0.1 --directory "$scratch/player-web"
```
