# Forest paired pilot v3

**First Bites and Portal Crossing** are proposed for visual approval. The
default game remains the baseline.

## Visual direction

Charlie sets the scale and contrast. Rose-brown clay gives his olive body
and dark ink a clear edge. Warm limestone echoes the cream scutes with
broader, quieter highlights, while slate-blue water and blue-sage foliage
cool the shaded outskirts. On scenery, near-black plum is concentrated in
crevices, undersides and contacts. A few stepped planes and short
down-right shadows give objects volume without spreading detail across
the routes. The [Sea of Stars press kit](https://sabotagestudio.com/presskits/sea-of-stars/)
was a reference for deliberate pixel clusters, warm light against cool
shade, and legible architecture.

First Bites is a dry clearing with a high limestone gate caught in a maple
root system, an open clay interior, and a trail extending into the foreground.
Portal Crossing has lower limestone terraces, a continuous slate-blue
channel and a split rock shelf at the southeast corner. Each painting
designs the woodland outside the playable cells at the same pitch.

## Review

| Evidence | Views |
| --- | --- |
| Full-size paintings with the actual game actors | [Clean pair at 1×](plates/clean-proposals-at-1x.webp) · [Registered grids and engine-rendered dashed guides](plates/grid-and-boundary-at-1x.webp) |
| How the artwork fits Charlie | [Same actors on v3 and the live ground](plates/charlie-materials-at-1x.webp) · [Shadow contribution](plates/actors-and-shadows-at-1x.webp) |
| Camera and viewport | [1320 × 760 landscape](plates/wide.webp) · [360 × 800 current fit and follow, west and east](plates/portrait-camera.webp) · [Portrait portal sequence and resize](plates/portrait-portal.webp) · [Camera checkpoint data](plates/camera-checkpoints.json) |
| Long snake and reusable parts | [Whole-sprite vs. per-section occlusion](plates/depth/depth-ab.webp) · [Motion samples](plates/depth/moving-pair.webp) · [Source layer ownership](plates/depth/source-layers.webp) · [Riverbank during intake, emergence and tail clear](plates/depth/portal-bank-motion.webp) |

The current Web actor board and separately labeled animation atlas are
the reference for Charlie, scarf, forage, key and portal states. They
document the supported poses and gaps. The matching v3 native Web renders
show the full tapered tail, continuous head join and scarf. Soft gameplay
ground shadows remain visible on the clay. The dark head and scarf
contours are stronger than the thinner outline around the small key, as
in the current game. Painted substitutes are illustrative.
[1× style board](references/actor-style-board.webp) ·
[Asset atlas and coverage](../forest-pilot-v2/production/references/README.md)

## Sources and registration

| Map | Populated source | Cleanup and native reference |
| --- | --- | --- |
| First Bites | [New populated painting](first-bites-populated.png) | [Actor-free derivative](first-bites-cleanup.png) · [Live view](references/first-bites-live.png) |
| Portal Crossing | [New populated painting](portal-crossing-populated.png) | [Actor-free derivative](portal-crossing-cleanup.png) · [Live view](references/portal-crossing-live.png) |

[Exact ImageGen prompts and inputs](prompts.md) · [Clean-alpha fern source](sage-fern-source.png) ·
[Uniform registration transforms](registration.json)

Both native views use 62 px cells and seed 42. First Bites is captured
at 1360 × 1078 with board origin (277, 260) and the north exit at (6, −1).
Portal Crossing is 1440 × 954 with origin (255, 260) and exit (11, −1).
Its blue and amber centers are at (4, 3) and (9, 3), 310 px apart.
The key remains at (11, 3). The river separates two blocked columns
124 px wide, and the extra woodland has no gameplay cells. First Bites
food remains randomized in play. The review uses berries (3, 5),
crabapple (7, 2), and pear (9, 5). The approach, dashes and actor anchors
come from the running scene. The artwork uses uniform nearest registration.

## Layer build and limits

- The matte clay, limestone, sage foliage, fern and short contact shadows
  are candidates for shared material rules. The current v3 whole paintings
  hold map-specific canopy silhouettes, the gate surrounds, the clearing
  trail, both banks and the unique southeast shelf.
- The authored sage fern is registered at 206 × 141 px with root
  pivot (68, 121). It has separate contact, rear and low projecting
  foliage layers. The proof places its root just west of the lane
  at board-space (−12, 275) and (−12, 337). Those positions exercise the
  existing legal U-turns. The populations in the preserved paintings
  show the fern family in other landscape placements.
- The river and the whole limestone transition own one strip cut from the
  registered Portal Crossing plate. Its boundary lies in the clay or outer
  woodland. The clay and transition recompose exactly before import.
  Water replacement or animation would need authored banks and water masks.
- The build requires both dependent maps, validates both plates and the
  fern pivot, and stages everything in a temporary directory before
  publishing a new disposable copy. A stage failure leaves existing art
  and review copies intact.
- The rendered comparison exercises a 29-cell and a 14-cell snake, with
  both near and far reaches visible in each. The plant-only section mask
  produced zero disagreements on the straight-reach comparisons and zero
  changes outside plant alpha. The bend remains a visual review area.
  The tested layer implementation is in the **depth fixture**. The
  free-play modes use the full terrain paintings.
  [Measured contacts, including the bend](plates/depth/layer-measurements.json)

## Play and reproduce

The separate Web export opens a two-map menu. Select the map, then use the
ordinary game controls. **Maps** or **F2** returns to the menu. The checkbox
selects the current game art and camera for the next run. The pilot follows
Charlie at 1× in the narrower play view. A 360 px wide fit of the current
1106 px campaign view shows an 85 px native head at about 28 display pixels.
The follow view keeps about 85 pixels for the same pose. This is a logical
readability target awaiting a physical-device check.

From the repository root, stage into a new temporary path:

```sh
pilot_path=$(mktemp -d /tmp/foxtrot-forest-v3.XXXXXX)
pilot_art=versions/foxtrot/art/source/full-maps/forest-pilot-v3
versions/foxtrot/.venv/bin/python "$pilot_art/review/stage.py" "$pilot_path/staged"
mkdir "$pilot_path/web"
versions/foxtrot/tools/Launch-foxtrot.command --path "$pilot_path/staged" --headless --editor --import --quit
versions/foxtrot/tools/Launch-foxtrot.command --path "$pilot_path/staged" --headless --export-release "Foxtrot Web" "$pilot_path/web/index.html"
python3 -m http.server 8765 --bind 127.0.0.1 --directory "$pilot_path/web"
```

Open the local server in a browser. The staging script reuses the prior
review fixtures and adds the v3 sources, registration and playable menu.
The staged `capture-web.mjs` accepts `FOXTROT_CAPTURE_MODE=native`,
`viewport`, or `depth`. Pass the export folder, output folder of the same
name as the mode, Chrome binary, corresponding pass prefix from the fixture,
and failure prefix. [Plate builder](review/build.py) assembles those frames
and rejects a layout mismatch. The compare plates use the existing Godot
Web fixture for unscaled scene rendering and the existing camera experiment
only inside the disposable project.

## Verification and open checks

- Headless checks passed for authored layout and campaign export roots,
  portal traversal, snake motion and all 240 First Bites food layouts.
  The native-pixel check passed for the existing live assets.
- The review menu opened both levels in the isolated Web export. Browser
  pointer clicks selected maps and keyboard input advanced Charlie in both,
  including into Portal Crossing's intake. The baseline remains selectable
  from the menu.
- Windowless Chrome WebGL 2 rendered both v3 maps. The native layouts
  matched the live seed. The camera fixture completed resize, synthetic
  touch/steering, portal intake through tail clearance, key and both
  exits, HUD and minimap checks. Vortex Riff was exercised with its
  current artwork for the camera comparison. Supported **evidence sizes**
  include 360 × 800, 430 × 932, 650 × 900 and 1320 × 760. The separate
  review player frames larger windows outside its supported art panel.
- A few side roots, foliage silhouettes and bank caps approach or cross the dashed
  guide. The render shows navigable lane centers. Complete scenery depth,
  portal-bank clearance for every pose and user interpretation of the
  boundaries remain open. The new painted gates are closed in the art
  plate. Door motion, readable open-state art and layered gate fitting
  remain to be authored. Game exit logic still runs. The live-play minimap
  can partly overlay the Portal Crossing gate at 960 × 700.
- Native rendering, the normal player exports with v3 assets, physical
  touch and sustained device FPS remain unverified. No runtime migration
  or visual approval has taken place.
