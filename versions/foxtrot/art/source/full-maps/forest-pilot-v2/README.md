# Revised Forest pilot

First Bites and Portal Crossing are paired for visual approval. Open the
plates at actual size for the 62 px gameplay pitch.

The [responsive viewport proposal](viewport/README.md) adds authored scenery
around these same maps and compares a following camera with current framing.
The default game still uses the existing campaign maps and camera.

The [production feasibility prototype](production/README.md) tests a shared
layered fern and a separate riverbank transition against the rendered snake.

| Plate | What to look for |
| --- | --- |
| [Clean proposals side by side](review/clean-proposals-at-1x.webp) | Both full compositions with game-rendered actors and shadows. |
| [Registered proposals side by side](review/grid-and-boundary-at-1x.webp) | Rounded green dashes are drawn by the game. Cyan cell lines and centers are added annotations, orange crosses mark blocked cells, and gold marks the exit and its approach. |
| [Previous and revised clearance](review/clearance-comparison-at-1x.webp) | Matched crops of the First Bites west and south edges and both Portal Crossing banks. |
| [Current game and revised campaign framing](review/campaign-comparison-at-1x.webp) | The same pose and 1106 × 876 crop in each pair. |
| [Actors, outlines and shadows](review/actors-and-shadows-at-1x.webp) | Current game actors on each terrain. The right crop hides the snake shadow and any separate visible forage shadows. |
| [Outline details](review/outline-details-at-1x.webp) | Native-size crops of Charlie's complete body and bandana, the crabapple and the Portal Crossing key. |
| [Turn and portal checkpoints](review/motion-comparison-at-1x.webp) | Matched First Bites bend poses and Portal Crossing intake, emergence and tail clear. |
| [Wide and tall review views](review/wide-and-tall-at-1x.webp) | Unscaled 1320 × 760 and 980 × 1100 views at the bend and portal emergence poses. |

## Art comparison

Both revisions use honey-colored upper-left light, olive and cool green
canopy shadow, matte brown soil, grounded tapering roots, low ferns and flat
moss. First Bites is a broad clearing. Portal Crossing uses the same
vegetation beside moss, wet slate and dark teal water. The river remains a
visible break in the route.

- **First Bites.** The previous west crown and tall isolated tufts projected
  into the route, and the foreground crown crowded the bottom row. The
  revision pulls the large silhouettes back and uses flat moss and occasional
  gold leaf clusters through the center. The brighter canopy highlights,
  warmer soil and softer granular texture on First Bites still stand out
  beside Portal Crossing's finer, darker ground. Some gold leaf clusters
  approach Charlie's gold accents in brightness.
- **Portal Crossing.** The previous bank faces created repeated hard joins
  and extended into the usable shore-side lanes. The regularly spaced water
  stones suggested another crossing. The revision removes those stones,
  sets the cliff faces farther in, and grades brown soil through moss and
  sedges into narrow wet slate lips. Both portal approaches remain on
  continuous soil. Some moss and sedge tips still cross the inset green
  guide into columns 5 and 8. They read as low bank growth at the held
  poses. A long snake beside those edges has yet to be checked.

## Sources and registration

| Map | Artwork | Cleanup registration | Live gameplay grid and anchors |
| --- | --- | --- | --- |
| First Bites | [Populated source](first-bites-populated-source.png) · [Cleanup](first-bites-cleanup.png) | 1360 × 1078. 0.971× on both axes and (−3, −6) px translation. | [Origin (277, 260)](review/first_bites-registration.json), 13 × 9. Spawn (2, 8), exit (6, −1). Seed 42 forage at (3, 5), (7, 2) and (9, 5). |
| Portal Crossing | [Populated source](portal-crossing-populated-source.png) · [Cleanup](portal-crossing-cleanup.png) | 1440 × 954. 0.936× on both axes and (0, 0) px translation. | [Origin (255, 260)](review/portal_crossing-registration.json), 15 × 7. Spawn (2, 3), entry (4, 3), emergence (9, 3), key (11, 3) and exit (11, −1). Columns 6 and 7 block walking. |

The populated paintings preserve the full design pass, including illustrative
actors. The cleanup paintings provide ground to the temporary review shader.
The game positions and draws Charlie, the vortexes, forage and key in the
review plates. The campaign and its asset references are unchanged.
[Exact revision prompts](prompts.md) · [Original populated pilot, prompts and references](../forest-pilot-v1/README.md)

The painted First Bites door leaves measure about 79 source pixels and
77 px in the registered review, close to the current 77 px shutter.
Portal Crossing's painted leaves measure about 77 source pixels and 72 px
registered, slightly wider than the current 68 px shutter. Measure the
separate open and closed layers against the existing anchors before
integration. The native 124 px blocked span and 310 px portal center
distance carry through the registration.

## Verification and limits

The plates come from the existing Godot scenes in a disposable copy exported
to Web and captured in windowless Chrome using WebGL 2 Compatibility. The
fixture renders current game and proposal pairs while holding the same
gameplay state. It hides old scenery and shutters over the proposal
paintings. The snake and forage shadow toggle produced a pixel difference
for each map. The existing Web player opened both current maps through the
level selector separately.

The native head and body show two near-black outer pixels and two
dark-green inner pixels along sampled edges. The crabapple shows the same
two bands along its left edge. The bandana's angled edge reads slightly
heavier around the tip. The key's straight upper shaft has a two-pixel
charcoal edge beside the gold bevel. These are local observations, with
width varying along curved and diagonal silhouettes. Charlie's full taper,
neck join and ground shadow stay visible in the clean proposal frames.
The generated snake and pickups differ in pose, size or line weight from
these rendered assets. They remain part of the source illustration.

The crop checks exposed a framing issue. The narrow, tall Portal Crossing
view shows hard horizontal joins where the painting ends above and below
the river. The tall view needs an exterior continuation before an
integrated pilot can cover that frame. The wide crop trims the upper
canopy. The dashed playable guides, actor scale and portal spacing remain
visible in the sampled frames.

These are held frames on a flattened candidate terrain. The proposal's
moving shutters and river, separate scenery occlusion layers and wind,
continuous candidate playback, native desktop rendering, touch input and
physical-device performance remain unverified. Gameplay collision cells
and portal anchors come from the existing scenes. A foreground overlap test
with split scenery layers belongs to the integration pass after approval.

## Recreate the plates

In a disposable Foxtrot copy, stage [capture.gd.in](review/capture.gd.in)
and [capture.tscn.in](review/capture.tscn.in) as
`res://review/capture.gd` and `res://review/capture.tscn`. Run
[register-terrain.py](review/register-terrain.py) with the version Python
and the disposable copy's `review/` as the output. Include the scene in
the temporary Web export and launch it in a rendering browser. The fixture
prints the PNGs as base64 and the session layout as JSON.
[Build the plates](review/build-comparisons.py) from the decoded original
and revised capture folders using the version Python. See the
[previous capture procedures](../forest-pilot-v1/review-v2/README.md#recreate-the-captures).
