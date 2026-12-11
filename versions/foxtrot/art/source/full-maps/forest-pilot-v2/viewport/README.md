# Forest pilot viewport proposal

The proposed policy holds the scene at 1× and follows Charlie on axes that
need room. It applies only in a disposable review project. First Bites and
Portal Crossing retain their v2 playable paintings at their existing board
anchors. The surrounding canopy, roots, soil and river extend to the viewport
edges. Vortex Riff uses its existing scenery as a larger-map comparison.

| Full-viewport plate | Review |
| --- | --- |
| [Portrait pair](plates/phone-pair.webp) | Both pilot maps at 360 × 800 with the HUD and minimap. |
| [Landscape pair](plates/wide-pair.webp) | Both pilot maps at 1440 × 900. Portal Crossing shows the running emergence effect. |
| [Sizing comparison](plates/size-and-camera.webp) | Current Window expand fit versus 1× follow on current terrain at the same 360 × 800 display size. First Bites, Portal Crossing and Vortex Riff. |
| [Camera limits](plates/map-limits.webp) | West and east banks at 360 or 430 px wide, plus 640 × 360 views at the playable north and south edges. |
| [Portal checkpoints](plates/portal-motion.webp) | Intake, midpoint and emergence in Portal Crossing and Vortex Riff. |
| [Tall view, exits and results](plates/tall-and-exits.webp) | Portal Crossing at 650 × 1100, gate approaches and all three successful results. |

## Proposed supported sizes

These are logical canvas sizes at a 1× display scale in the review. The
baselines use the current campaign's 1106 × 876 nominal Window expand fit.
The portrait comparison simulates that uniform display fit from a matching
Godot render. The following views use the full-size Godot render directly.

| Orientation | Size | Review case |
| --- | --- | --- |
| Portrait | 360 × 800 | Minimum proposed phone target. Camera follows horizontally. |
| Portrait | 430 × 932 | Larger phone target. Portal Crossing east limit and exit, and First Bites gate and results. |
| Portrait | 650 × 1100 | Tall target. Portal Crossing shows both river continuations. Vortex Riff also resized here during emergence. |
| Landscape | 640 × 360 | Compact target. Follow vertically where needed. First Bites and Portal Crossing edge captures. |
| Landscape | 1440 × 900 | Large target. The two pilot boards fit by centering, while Vortex Riff still scrolls. |

The proposed target is at least **72 displayed pixels across Charlie's
right-facing head** at rest, with the existing silhouette about 85 px in
these 1× views. A gameplay cell remains 62 × 62 px. At 360 px wide, the
current campaign fit reduces the 85 px reference to about 28 px.
Fitting Vortex Riff's entire 36-cell board to that width would leave about
14 px for the head even before adding margins.

First Bites is 13 × 9 cells, Portal Crossing is 15 × 7 and Vortex Riff is
36 × 7. On each axis the proposal centers a board that fits with its
framing margin. When an axis needs scrolling, it follows the session's
camera focus and clamps at 104 px beyond either side, up to 160 px north
for the gate and 96 px south. The vertical target sits 55% down a
scrolling view to leave room for the top HUD. Board positions are rounded
to whole logical pixels.

The minimap keeps the full board and objectives, with its highlight clipped
to the viewed part of the board. Compact portrait puts Levels under the
title and gives the start and objective messages separate lines. Short
landscape reduces the minimap height so it clears the north route. The
compact view gives the existing drag-to-steer instruction without the
decorative stick hint. The original keyboard mapping and drag input stay
in use.

## Scenery and registration

The [First Bites populated expansion](first-bites-expanded-source.png)
continues the side and foreground woodland, with a deeper canopy behind the
gate. The [Portal Crossing populated expansion](portal-crossing-expanded-source.png)
continues the same teal channel and banks into the north and south forest.
The populated source actors are illustrative. The review captures use
Godot's existing actors, outlines, shadows, boundary and portal effects.

Each expanded source uses the same uniform scale on both axes into
1600 × 1200. The preview retains the original registered cleanup center
and blends the new perimeter through 72 native pixels of outer woodland and
river. The board-space origin is (−397, −321) for First Bites and (−335, −383)
for Portal Crossing. The old join is absent from the tall Portal Crossing
frame, with water visible from the top edge to the bottom edge. The palette
and tree density continue around the old rectangle. This is flattened
review art. The gates remain the painted concept leaves in these two
previews and separate scenery depth still needs an integration check.
[Exact prompts and reference framing](prompts.md)

## Verification

Godot 4.6.3 Compatibility rendered the sample sizes in windowless Chrome
via WebGL 2. The fixture completed all three routes with live session
state. It exercised keyboard events, a synthetic drag on each pilot map,
forage, key pickup, portal entry and tail clearance, exit and victory.
It checked that a viewport resize signal preserves cells and movement
progress, that the minimap's highlight matches the visible board, that the
HUD fits at the sampled poses, and that each captured pilot viewport lies
inside the expanded painting. The outside scenery remains non-playable.
The existing Foxtrot pixel-art check passed and the original paintings and
prompts matched their pre-review hashes. [Frame dimensions and board-space camera positions](plates/frames.json)

The 360 px Vortex Riff midpoint shows neither mouth in the main view while
the camera traverses the wider ravine. The minimap preserves the route
context, and the next illustrated checkpoint shows Charlie emerging.
Portal Crossing can show the two effects near opposite edges during the
same pan, with the head briefly inside the portal. These held captures
verify the sequence of framing, while continuous playback and the perceived
pan speed remain open.

Native desktop and mobile renderers, physical display readability and
touch reach, browser layout at arbitrary sizes and device scale factors,
safe-area insets, and real-device frame pacing remain unverified. The
review exercised Godot viewport resizing inside the Web runner. The
review did not resize a physical phone or the browser canvas through
orientation changes. Stock level-selection UI and animated pilot gate
layers also await verification in a candidate player build.

## Reproduce locally

Use a disposable Foxtrot project with a local `Foxtrot Web` preset that
exports all resources. Run the Godot commands via the documented launcher
outside the restricted sandbox. Stage refuses the real Foxtrot path.

```sh
review=versions/foxtrot/art/source/full-maps/forest-pilot-v2/viewport
python=versions/foxtrot/.venv/bin/python
launcher=versions/foxtrot/tools/Launch-foxtrot.command

"$python" "$review/stage.py" "$scratch/project"
"$python" "$review/bake-surroundings.py" "$scratch/project/review"
"$launcher" --path "$scratch/project" --headless --editor --import --quit
"$launcher" --path "$scratch/project" --headless --export-release "Foxtrot Web" "$scratch/web/index.html"
node "$review/capture-web.mjs" "$scratch/web" "$scratch/frames" "$chrome"
"$python" "$review/build-review.py" "$scratch/frames" "$review/plates"
"$python" versions/foxtrot/tools/art_pipeline/check_sluice_pixel_art.py
```

`$scratch` is the disposable directory and `$chrome` points to the local
Chrome executable. The review scene, camera hook, shaders, temporary
textures and Web package belong only to the scratch project. Both maps
and the camera policy await visual approval before integration.
