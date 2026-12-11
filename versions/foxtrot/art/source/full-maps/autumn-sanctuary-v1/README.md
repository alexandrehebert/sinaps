# Autumn Sanctuary · live Forest preview

The [modular atlas preview](modular/README.md) supersedes this grouped-edge study. The earlier standalone assets, captures and build instructions below are retained for comparison.

The two scenes below use the existing Godot Web player actors. The earlier [First Bites painting](../first-bites-forest-directions-v1/autumn-sanctuary.png) defines the art direction. [Portal Crossing](sources/portal-crossing.png) extends it to a river. Both reconstructed scenes await visual approval.

| First Bites | Portal Crossing |
| --- | --- |
| [![First Bites](live-review/first_bites_clean.png)](live-review/first_bites_clean.png) | [![Portal Crossing](live-review/portal_crossing_clean.png)](live-review/portal_crossing_clean.png) |
| [Live boundary](live-review/first_bites_boundary.png) · [Grid](live-review/first_bites_grid.png) · [Session](live-review/first_bites.json) | [Live boundary](live-review/portal_crossing_boundary.png) · [Grid](live-review/portal_crossing_grid.png) · [Session](live-review/portal_crossing.json) |
| [Turn](live-review/first_turn.png) · [Long body](live-review/first_bites_long.png) · [Open](live-review/first_open.png) | [Intake](live-review/portal_intake.png) · [Split](live-review/portal_split.png) · [Long body](live-review/portal_crossing_long.png) · [Opening](live-review/portal_opening.png) · [Open](live-review/portal_open.png) |
| [1320 × 760](live-review/first_bites_1320.png) · [650 × 900](live-review/first_bites_650.png) | [1320 × 760](live-review/portal_crossing_1320.png) · [650 × 900](live-review/portal_crossing_650.png) |

[Native atlas](live-review/atlas.png) · [Live actor comparison](live-review/comparison.png) · [Source references and exact prompts](sources/prompts.md) · [All PNGs and pivots](live-kit/kit.json)

## How the kit works

The [44-piece kit](live-kit/kit.json) has no flattened map. The [compiler](bake.gd) derives layers from the populated masters, [soil](sources/soil.png) and [reconstructed plants](sources/botanicals.png). Hidden plant detail is inferred. The [placement file](placements.json) defines 19 crown cuts and the loose details. The compiler removes crown pixels from their backing and fills dense interiors with dark underpaint. Trunks, rocks and intertwined plants stay together in eight edge groups. The separate bank follows the river. The only full-size texture is bare earth.

The [runtime](forest.gd.in) places each sprite by subtracting its pivot and the map origin from its canvas position. Charlie, portals, key, fruit and altar stay in their usual game layers. The Portal Crossing painting supplies both gates. The original shutter, inserted-key effect and dust are hidden in this preview. Two 47 × 102 panels slide over the illuminated arch. Forage varies by session.

The old south edge blended the maple into soil across source rows 862–908. The transition now ends at row 844 around that crown. A separate mask excludes the painted snake. The bake checks source color and opacity at x 700 on rows 870, 885, 894 and 908. Keep these probes when adjusting the masks.

## Weather in motion

| First Bites | Portal Crossing |
| --- | --- |
| [Watch the clearing](live-review/first_bites.mp4) | [Watch the river](live-review/portal_crossing.mp4) |
| [Still](live-review/first_bites_calm.png) · [Gust](live-review/first_bites_gust.png) · [Recovery](live-review/first_bites_recovery.png) | [Still](live-review/portal_crossing_calm.png) · [Gust](live-review/portal_crossing_gust.png) · [Recovery](live-review/portal_crossing_recovery.png) |

[Wind](wind.gdshader.in) moves crown and plant tips in whole pixels. Each sprite takes its phase from its board position so camera movement cannot change the breeze. Shared materials set bend limits by plant type. [Clouds](clouds.gdshaderinc.in) shade soil before the floor cues and leave the sill clear. Six reusable leaves flutter, avoid the face and objectives, and fade near landing. Two paths join the current on Portal Crossing. Weather follows the session clock, freezes on pause and restarts at zero without consuming gameplay randomness. Low power keeps two leaf paths and disables wind displacement and cloud shading.

The [previous study](static-study.md), its kit and its captures are historical. The player rejects those flattened builds. The default Foxtrot maps remain unchanged.

| Registration | First Bites | Portal Crossing |
| --- | --- | --- |
| Native canvas | 1360 × 1078 | 1440 × 954 |
| Board origin | 277, 260 | 255, 260 |
| Sill center | 680, 260 | 968, 260 |
| Edge translation | −21, −22 | −58, −34 |
| Channel translation | — | −34, −34 |

Both boards use 62 px cells. The red grid overlay shows the two blocked columns on Portal Crossing. The river was shifted 24 px east independently of the outer forest to center it on those columns. The painted stone banks extend into adjacent walkable cells in places, especially near the south end. Low plants and fallen leaves also overlap sections of the dashed guide. Judge those edges in the boundary views. Collision follows the session cells. The hero's continuous dark outline, cream belly, scarf and tail remain readable in the comparison and turn frames. The near-black ink is roughly 2–3 px on the head, 2 px on the scarf and fruit and 1–2 px around the small key by visual inspection. The cooler green altar rims stand out against the warmer soil. The bright new fern tips are finer than the surrounding painted foliage.

## Passage lighting

The original preview exposed a dark cutout when victory cleared the floor arrow and its accompanying light. The [gate](gate.gd.in) now draws a warm arch behind the sliding panels whenever they part. The session opening fraction keeps it lit through the victory fade. The world still dims behind the result text. The [capture check](capture.gd.in) waits out the fade, checks the arrow is gone, samples the glow 24 px above the sill and verifies the closed panels cover it after restart. See [First Bites victory](live-review/first_bites_victory.png) and [Portal Crossing victory](live-review/portal_crossing_victory.png).

## Rebuild and review

Run from the repository root with the documented launcher outside the restricted sandbox for every Godot invocation. Use a fresh temporary directory. The player uses a disposable copy of the game plus the existing v3 menu and v2 camera helper. The old staging patch targets a pre-refactor game file, so [stage.py](stage.py) checks the current core anchors instead. The preview moves the Portal Crossing minimap to the left to clear the gate and suppresses the portrait joystick prompt that overlapped the objective. The player menu offers the baseline artwork, keys 1 and 2 select a level, and F2 returns.

```sh
study="$PWD/versions/foxtrot/art/source/full-maps/autumn-sanctuary-v1"
scratch=$(mktemp -d /private/tmp/autumn-review.XXXXXX)
launcher=versions/foxtrot/tools/Launch-foxtrot.command
interpreter=versions/foxtrot/.venv/bin/python
"$launcher" --headless --script "$study/bake.gd" -- "$study" "$scratch/kit"
diff -qr "$study/live-kit" "$scratch/kit"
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

To exercise low power, run the following after importing the isolated player.

```sh
"$launcher" --path "$scratch/player" --headless --script "$study/check_low_power.gd" -- --low-power
```

For motion, adapt the collector in scratch and use the capture export. Each clip contains 48 game frames sampled at 12 Hz from the ready state. The MP4 previews preserve native dimensions and contain no audio.

```sh
sed -e "s/index.html'}/index.html?review=motion'}/" -e "s/CLIP: 'jpg'/CLIP: 'webp'/" -e 's/attempt < 180/attempt < 360/' "$study/../forest-pilot-v2/viewport/capture-web.mjs" > "$scratch/motion.mjs"
node "$scratch/motion.mjs" "$scratch/capture-web" "$scratch/frames-motion" "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" "PASS: Autumn motion" "Review failed"
```

The atlas holds texture references through drawing to avoid white placeholders. The capture scene stays alive until the collector flushes the frames to avoid a Web audio shutdown race. Check the files as well as the pass marker. Compare both JSON records and current frames with the [reference layouts and renders](../forest-pilot-v3/references/). Rebuild both scenes when sources or placements change.

## Evidence and limits

The [render log](live-review/verification.log) records 5,981 and 12,624 moving pixels in the two crown samples. Translating the board by 51 pixels right and 33 up produced zero wind-mask mismatches. Compare wind on and off at each position because a raw frame comparison also picks up shading outside the foliage. Separate checks cover pinned bases, ground shade, drifting leaves, pause, resume, restart and downstream motion. The low-power script creates and frees four alternating scenes, checks the two-leaf limit and verifies that both shader clocks are disabled.

For one cell of identical movement over 12 rendered frames, windowless Web took 935/912 ms on First Bites and 781/766 ms on Portal Crossing with effects off/on. These short samples include browser scheduling and cannot establish a speedup or a device frame rate. Run the full portal traversal test from Foxtrot itself. The isolated player omits the historical forest-kit-v1 JSON fixtures that test reads, so a successful process exit alone can conceal script errors. Both the full test and a scratch rerun supplied with those JSON files passed cleanly. All 240 First Bites layouts passed the route check.

Godot 4.6.3 WebGL 2 in windowless Chrome, seed 42. Both current renders matched the archived 1× PNGs byte for byte and the recorded sessions matched their JSON values. Two fresh bakes matched byte for byte. Both isolated exports imported and built cleanly. Both routes won, with three fruit, a turn, portal landing, key pickup, tail clearance, partial and complete opening, and separate long-body runs of at least 14 cells. A 960 × 700 browser smoke opened each map with mouse clicks and advanced Charlie with keyboard input. Existing Foxtrot pixel and map registration checks passed for the established game assets. The new art has its own capture and registration evidence.

The camera crops the canopy and roof in smaller windows. Wide and tall samples show framing at spawn. Exhaustive moving camera limits, native rendering, physical touch, target-device frame rate, human readability and production approval remain open. Assess the complete paired maps before any player migration.
