# Forest style and motion review

The compact [1× style board](plates/style-board.webp) uses actual Foxtrot
renders of Charlie, the Gold bandana, forage, the key, the floor vortexes,
soil, moss, roots and the gate threshold. Open the boards at actual size.
The campaign cells and sprite pitch are 62 native pixels. The olive and gold
swatches are the character palette anchors. The four material swatches
sample rendered soil, foliage, shaded wood and water.

## Rendered atlas

| Sheet | Covered states |
| --- | --- |
| [Charlie and forage](plates/atlas-charlie-and-forage.webp) | Gold, Coral, Azure and Ivory at rest, the Gold turn at entry, mid-bend and northbound, three First Bites forage species and berry bite approach. |
| [Floor vortexes](plates/atlas-portal-states.webp) | Blue idle, amber sealed, approach, intake, emergence and both mouths after tail clearance. |
| [Key and timber shutter](plates/atlas-key-and-shutter.webp) | Key on the soil, approach, pickup, carry, insertion and the Portal Crossing shutters closed, lifting and open. |
| [Forest materials](plates/atlas-materials.webp) | West understory, open soil and moss in First Bites, and the slate, river, canopy and roots in Portal Crossing. |

These sheets use native crops of Godot 4.6.3 Compatibility rendering in
windowless Chrome WebGL 2, from the Foxtrot worktree at `5989c73d` with
its existing changes. The atlas loads the real campaign scenes and uses
First Bites seed 42. A separate fresh stock Web export opened both maps
through the bandana and level selectors.

The atlas omits every facing for each personality, full blink and unpaused
forage-entrance cycles, the other food habitats and every carry and shutter
cel. The animated gate in the atlas is the existing game gate. The pilot's
painted root gates still need registered moving shutters and open interiors.

## Material and actor comparison

The [current game and rendered pilot crops](plates/map-style-comparison.webp)
use the same native framing within each row. Both full populated paintings
remain the source. The snake and pickups painted into those originals are
illustrative. Their shadows, strokes and poses differ from the actual
Godot assets in places, including the tail and key. The new comparison
uses the real actor, food, portals and key on both terrains.

- **Pixel clusters and color.** The existing Forest floor uses broad,
  flat olive and brown shapes, while the proposals have subtler palettes and
  denser marks. First Bites has warmer soil and isolated gold leaf accents,
  some almost as bright as Charlie's scarf. Portal Crossing's finer soil
  grain and wet cool slate help distinguish its bank, though the playable
  soil still reads busier than First Bites. The shoreline, river current and
  gate contacts belong to each map. The soil and substrate palette and the
  plant families can inform both paintings without tiling the ground.
- **Lighting and shadows.** Across both proposed maps the upper-left
  highlights and olive canopy shadows carry through to bark and moss.
  The original fern had yellow accents close in value to the bandana and
  scales. The revised native palette retains dark stem cores, tints the
  upper clusters toward olive and quieter honey, and keeps the small warm
  contact shadow at the root. The snake shadow and actor animation still
  come from Godot. [Matched fern before and after](plates/fern-palette-comparison.webp)
- **Outlines.** In the fresh native frame the sampled crown, body side and
  crabapple edge each have two near-black pixels and two inner dark-green
  pixels. The small gold key's shaft has two charcoal edge pixels with
  a gold bevel. The diagonal scarf edge reads heavier at the tip, and
  apparent thickness varies along curves. The atlas preserves that visual
  weight. Scenery uses softer colored boundaries so it sits behind the
  character ink. [Native pixel traces and measurements](plates/measurements.json)

The fern adjustment recolors the already registered 188 × 123 canvas.
The 90th-percentile opaque-leaf luma is **165 → 140** on the script's 8-bit
RGB-weighted scale. The build checks byte-identical alpha, dimensions,
contact shadow, both terrain composites and the riverbank. It preserves
the (83, 109) contact pivot and board anchors. The matched First Bites
frame includes a spontaneous tongue flick on the restrained take.
Charlie retains the same gameplay station, route, pose, and renderer
animation code.

## Layer prototype with the new palette

[Full maps](revised/map-pair.webp) · [Registered maps with actual dashes](revised/registered-pair.webp) ·
[Long-body motion](revised/moving-pair.webp) · [Depth A/B](revised/depth-ab.webp) ·
[Terrain and fern layers](revised/source-layers.webp) ·
[Portal intake through tail clearance](revised/portal-bank-motion.webp) · [Wide and tall views](revised/wide-and-tall.webp)

The rendered depth check passed on both maps with 29 and 14 body cells.
The restricted scenery clip matched **829 straight-reach contact pixels** and
changed zero pixels outside the fern alpha. Two pixels at each inside
bend differ from the row-only depth estimate. The test records them
separately because a screen row cannot establish which curved section owns
those pixels. The wet-slate transition on Portal Crossing still recomposes
pixel-for-pixel and the clean ground under the live actors remains the
same. Shared and unique ownership, pivots, stock depth artifacts and
remaining layering work are in the [feasibility contract](../README.md).
[Revised depth metrics](revised/layer-measurements.json)

## Continuous camera review

Each replay shows every consecutive submitted frame at one twenty-fourth
of a gameplay second. The full viewport is retained. Compression is used
for playback; native texture measurements use lossless PNG stills.

| Replay | Viewport | Frames and result |
| --- | --- | --- |
| [Vortex Riff, stock camera](plates/riff_stock.webp) | 720 × 560 | 122 frames, 5.083 s. At least one portal center stays in-frame during the rail crossing. |
| [Vortex Riff, narrow follow](plates/riff_follow.webp) | 430 × 800 | 122 frames, 5.083 s. Neither center is in-frame from frame 37 through 41, about 0.21 s, while the camera passes over the ravine. The minimap remains visible. |
| [Portal Crossing, narrow follow](plates/portal_follow.webp) | 430 × 800 | 111 frames, 4.625 s. At least one portal center is visible during crossing. The replay shows the turn toward the gate and the dormant amber after the tail clears. |

Vortex Riff follows the same sampled cells, rail stations and phase in
the stock and proposed camera views, from the western approach through the
blue mouth, the amber emergence, and the turn south at column 27. Both
Riff clips scroll 1,023 px with a largest adjacent-frame shift of 27 px.
Portal Crossing scrolls 589 px with a largest shift of 16 px. All three
reach tail clearance and record ten recovery frames. The existing rift
and floor boundary is still prominent in the wider stock artwork. The
narrow Riff gap and handoff need a player-readability decision even though
the submitted camera track stays continuous.
[Per-frame camera and route traces](plates/camera-traces.json)

These are scripted consecutive captures. The software renderer and image
readback make the on-screen FPS labels unsuitable for a performance
assessment. Native desktop, phone displays, touch reach, real-device frame
pacing, the untested viewport orientations in continuous replay, and
uninterrupted player input on the proposed layer set remain unverified.
The Foxtrot pixel-art check passed. The atlas and the proposed layers
remain outside the default player.

## Reproduce

Use a new scratch copy for each variant. The [prototype build instructions](../README.md#reproduce-the-isolated-test)
apply to all three exports. The atlas scratch project uses
[stage.py](stage.py), and the two layer scratch projects use
[the production stage](../stage.py) with `--fern-palette original` and
`--fern-palette restrained` respectively. The projects retain the current
Godot scripts except for the existing opt-in camera hook in the atlas
fixture. Run the documented Foxtrot launcher outside the restricted
sandbox with `--headless --editor --import --quit` and then
`--headless --export-release "Foxtrot Web" <scratch>/web/index.html`.

```sh
review=versions/foxtrot/art/source/full-maps/forest-pilot-v2/production/references
python=versions/foxtrot/.venv/bin/python
runner="$review/../../viewport/capture-web.mjs"

node "$runner" "$atlas/web" "$atlas/frames" "$chrome" \
  "PASS: Forest reference atlas" "Forest references failed"
node "$runner" "$prior/web" "$prior/frames" "$chrome" \
  "PASS: Forest production" "Forest production failed"
node "$runner" "$revised/web" "$revised/frames" "$chrome" \
  "PASS: Forest production" "Forest production failed"
"$python" "$review/build-reference.py" "$atlas/frames" "$prior/frames" "$revised/frames" \
  "$prior/project/review/production" "$revised/project/review/production" "$review/plates"
"$python" "$review/../build-review.py" "$revised/frames" \
  "$revised/project/review/production" "$review/revised"
```

`$atlas`, `$prior`, and `$revised` identify the disposable work
directories. `$chrome` identifies the local Chrome executable. The
populated sources and their prompts retain their original hashes.
