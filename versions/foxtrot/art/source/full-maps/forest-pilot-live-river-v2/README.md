# Forest prototype v2

Two fresh populated paintings for **First Bites** and **Portal Crossing**.
Each starts from its current game layout at 1×. The live Portal Crossing
river supplies the material reference for both. The earlier pilot paintings
and their prompts remain available for comparison.

- **First Bites** opens into a dry clearing with mossed slate on the upper
  left and blue-green ferns along the lower right. The rounded stone faces,
  broad moss shapes and dark contact shadows carry over the river's treatment.
- **Portal Crossing** uses curved dark teal current, low submerged
  olive-brown stones and curled wakes, with a rock shelf and fern groups
  that continue into the forest on either bank.

## Sources

| | First Bites | Portal Crossing |
| --- | --- | --- |
| New populated painting | [Source](first-bites-populated-source.png) | [Source](portal-crossing-populated-source.png) |
| Live reference | [Capture](references/first-bites-live.png) | [Capture](references/portal-crossing-live.png) |
| Actor-free derivative | [Cleanup](first-bites-cleanup.png) | [Cleanup](portal-crossing-cleanup.png) |

[Exact prompts](prompts.md) · [Live river texture](references/live-river.png) ·
[1× actor and material style board](../forest-pilot-v2/production/references/plates/style-board.webp) ·
[Actor and animation atlas guide](../forest-pilot-v2/production/references/README.md)

The painted actors in the source are illustrative. The review fixture draws
the actual game snake, forage, portals, key, shadows and dashed boundaries.
The gate and perimeter scenery are painted into the review background.

## Review

- [Clean pair at 1×](review/clean-proposals-at-1x.webp)
- [Actual game boundaries and registered grids](review/grid-and-boundary-at-1x.webp)
- [Live and proposed river crops at 1×](review/river-at-1x.webp)
- [Matching live and proposed scenes](review/campaign-comparison-at-1x.webp)
- [Game actors and shadow comparison](review/actors-and-shadows-at-1x.webp)
- [Turn and portal sequence stills](review/motion-comparison-at-1x.webp)
- [1320 × 760 wide](review/wide-viewport.webp) · [980 × 1100 tall](review/tall-viewport.webp)

The native review uses 62 px cells and seed 42. First Bites is 1360 × 1078
with board origin (277, 260). Portal Crossing is 1440 × 954 with board
origin (255, 260), a 124 px blocked corridor and 310 px between portal
centers. [Registration](registration.json) uses one scale on both axes
and a translation. The clean pair hides the guide. The registered review
retains the Godot-rendered dashes beneath the added grid and markers.

In the annotated render, a few perimeter root and canopy tips cross the
dashed guide. The center of each lane remains visible. At Portal Crossing
some moss on the inner banks reaches the guide, with the water visibly
separating the approaches. These overlaps need a depth and clearance pass
if the direction is approved.

The disposable Godot 4.6.3 Web export rendered both scenes in windowless
Chrome with layouts matching the saved live references. The review includes
shadow-on/off comparisons and sampled First Bites turns and Portal Crossing
intake, emergence and tail-clear poses. Foxtrot's existing pixel-art check
passed for the live asset set. The new paintings were judged in the rendered
frames.

The wide review fills both viewports. At 980 × 1100 the paintings run out
above and below the centered board, most visibly on Portal Crossing. The
tall capture records that coverage gap. No viewport or camera changes were
made to the default game.

## Reproduce the review

Use [stage.py](review/stage.py) to stage the two clean plates in a disposable
copy of the Foxtrot project, then import and export that copy with the
local `Foxtrot Web` preset set to include all resources. Open the export
with the existing [windowless capture runner](../forest-pilot-v2/viewport/capture-web.mjs),
passing `PASS: Forest proposal previews` as its success prefix, then run
[build.py](review/build.py) with the resulting frame directory. It checks the
captured layout against the saved live references before assembling the plates.

Visual approval is pending. The default game is untouched. A layered reusable
scenery cutout, depth sorting against the new paintings, moving exit shutters,
continuous camera coverage and physical-device play remain open.
