> Archived flattened preview. See the [live player](README.md) for current code, builds and verification.

# Autumn Sanctuary · paired Forest review

The two scenes below use the existing Godot Web player actors. The earlier [First Bites painting](../first-bites-forest-directions-v1/autumn-sanctuary.png) defines the art direction. [Portal Crossing](sources/portal-crossing.png) extends it to a river. Both reconstructed scenes await visual approval.

| First Bites | Portal Crossing |
| --- | --- |
| [![First Bites](review/first_bites_clean.png)](review/first_bites_clean.png) | [![Portal Crossing](review/portal_crossing_clean.png)](review/portal_crossing_clean.png) |
| [Live boundary](review/first_bites_boundary.png) · [Grid](review/first_bites_grid.png) · [Session](review/first_bites.json) | [Live boundary](review/portal_crossing_boundary.png) · [Grid](review/portal_crossing_grid.png) · [Session](review/portal_crossing.json) |
| [Turn](review/first_turn.png) · [Long body](review/first_bites_long.png) · [Open](review/first_open.png) | [Intake](review/portal_intake.png) · [Split](review/portal_split.png) · [Long body](review/portal_crossing_long.png) · [Opening](review/portal_opening.png) · [Open](review/portal_open.png) |
| [1320 × 760](review/first_bites_1320.png) · [650 × 900](review/first_bites_650.png) | [1320 × 760](review/portal_crossing_1320.png) · [650 × 900](review/portal_crossing_650.png) |

[Native atlas](review/atlas.png) · [Live actor comparison](review/comparison.png) · [Source references and exact prompts](sources/prompts.md) · [All PNGs and pivots](kit/kit.json)

## How the kit works

The 23 pieces include 14 shared assets, four painted edge groups per map and one riverbank. Keep overlapping foliage, cast shadows, adjoining roots and stones together at each edge. Each group has a soft transition into the continuous umber floor. The loose trees, shrub, fern, grasses, masonry and two leaf colors come from a [reconstructed sheet](sources/botanicals.png). Their hidden portions were inferred. The [soil](sources/soil.png) was regenerated and scaled uniformly to cover both maps. No tile repeat is required at these sizes.

The Portal Crossing painting supplies the shared roof, arch, jambs and two door leaves. This substitutes a complete roof for the cropped original and moves the gate to the game sill. A dark passage fills the hidden area. Both 47 × 102 panels slide with the session opening fraction. The prototype hides the original shutter group including its inserted-key, glow and dust effects. The ground key, vortex effects, food, altar rendering, Charlie and scarf come from the original scenes. The live forage layout varies with the run. The master’s painted fruit positions and proportions differ from these captures.

The [compiler](bake.gd) extracts native edge groups and the river, hardens sprite alpha and applies a single scale to each botanical. The [placement file](placements.json) lists additional pieces at canvas contact points. The manifest records final order and pivots. Subtract each pivot from the placement, then subtract the map origin for board coordinates. Static elements bake into one terrain texture per map. Only the two leaves move in the preview. All vegetation sits behind Charlie. The long-body stress fixture adds one extra fern at the west edge and forces growth, then travels in adjacent lanes. This establishes back-layer readability. Wind, independent foreground clipping, individual trees within edge groups and arbitrary new map sizes remain future work.

| Registration | First Bites | Portal Crossing |
| --- | --- | --- |
| Native canvas | 1360 × 1078 | 1440 × 954 |
| Board origin | 277, 260 | 255, 260 |
| Sill center | 680, 260 | 968, 260 |
| Edge translation | −21, −22 | −58, −34 |
| Channel translation | — | −34, −34 |

Both boards use 62 px cells. The red grid overlay shows the two blocked columns on Portal Crossing. The river was shifted 24 px east independently of the outer forest to center it on those columns. The painted stone banks extend into adjacent walkable cells in places, especially near the south end. Low plants and fallen leaves also overlap sections of the dashed guide. Judge those edges in the boundary views. Collision follows the session cells. The hero's continuous dark outline, cream belly, scarf and tail remain readable in the comparison and turn frames. The near-black ink is roughly 2–3 px on the head, 2 px on the scarf and fruit and 1–2 px around the small key by visual inspection. The cooler green altar rims stand out against the warmer soil. The bright new fern tips are finer than the surrounding painted foliage.

## Passage lighting

The original preview exposed a dark cutout when victory cleared the floor arrow and its accompanying light. The [gate](gate.gd.in) now draws a warm arch behind the sliding panels whenever they part. The session opening fraction keeps it lit through the victory fade. The world still dims behind the result text. The [capture check](capture.gd.in) waits out the fade, checks the arrow is gone, samples the glow 24 px above the sill and verifies the closed panels cover it after restart. See [First Bites victory](review/first_bites_victory.png) and [Portal Crossing victory](review/portal_crossing_victory.png).

## Rebuild and review

Run from the repository root with the documented launcher outside the restricted sandbox for every Godot invocation. Use a fresh temporary directory. The player uses a disposable copy of the game plus the existing v3 menu and v2 camera helper. The old staging patch targets a pre-refactor game file, so [stage.py](stage.py) checks the current core anchors instead. The preview moves the Portal Crossing minimap to the left to clear the gate and suppresses the portrait joystick prompt that overlapped the objective. The player menu offers the baseline artwork, keys 1 and 2 select a level, and F2 returns.

```sh
study="$PWD/versions/foxtrot/art/source/full-maps/autumn-sanctuary-v1"
scratch=$(mktemp -d /private/tmp/autumn-review.XXXXXX)
launcher=versions/foxtrot/tools/Launch-foxtrot.command
interpreter=versions/foxtrot/.venv/bin/python
"$launcher" --headless --script "$study/bake.gd" -- "$study" "$scratch/kit"
diff -qr "$study/kit" "$scratch/kit"
"$interpreter" "$study/stage.py" "$scratch/kit" "$scratch/player"
mkdir "$scratch/web"
"$launcher" --path "$scratch/player" --headless --editor --import --quit
"$launcher" --path "$scratch/player" --headless --export-release "Foxtrot Web" "$scratch/web/index.html"
"$interpreter" -m http.server 8765 --bind 127.0.0.1 --directory "$scratch/web"
```

For evidence use a second scratch project with `--capture` appended to the stage command and repeat import and export to a separate Web folder. Use the existing windowless collector with that export.

```sh
node "$study/../forest-pilot-v2/viewport/capture-web.mjs" "$scratch/capture-web" "$scratch/frames" "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" "PASS: Forest proposal" "Review failed"
```

The atlas holds texture references through drawing to avoid white placeholders. The capture scene stays alive until the collector flushes the frames to avoid a Web audio shutdown race. Check the files as well as the pass marker. Compare both JSON records and current frames with the [reference layouts and renders](../forest-pilot-v3/references/). Rebuild both scenes when sources or placements change.

## Evidence and limits

Godot 4.6.3 WebGL 2 in windowless Chrome, seed 42. Both current renders matched the archived 1× PNGs byte for byte and the recorded sessions matched their JSON values. Two fresh bakes matched byte for byte. Both isolated exports imported and built cleanly. Both routes won, with three fruit, a turn, portal landing, key pickup, tail clearance, partial and complete opening, and separate long-body runs of at least 14 cells. A 960 × 700 browser smoke opened each map with mouse clicks and advanced Charlie with keyboard input. Existing Foxtrot pixel and map registration checks passed for the established game assets. The new art has its own capture and registration evidence.

The camera crops the canopy and roof in smaller windows. Wide and tall samples show framing at spawn. Exhaustive moving camera limits, native rendering, physical touch, target-device frame rate, human readability and production approval remain open. Assess the complete paired maps before any player migration.
