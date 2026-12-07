# Foxtrot prototype archive

These scenes, captures, and launch commands document earlier Foxtrot builds.
For current play and verification, use the [Foxtrot README](../README.md).
The [prototype milestones](MILESTONES.md) describe what each study tested.
The [mechanism archive](mechanisms/README.md) covers earlier doors, keys,
portals and vortexes.

The [twelve-pose East → South → West replay](turn_studies/sluice_twelve_pose_turns.tscn),
the [original eight-direction head experiments](../art/review/sluice-initial-heads-live-v2/four-panel-comparison.png),
and Moonwell are archived studies. Open an archived scene explicitly with
**F6** or pass its scene path to the launcher.

[Full-snake artwork on the fixed grid](../art/review/sluice-b-full-snake-turns-v23/README.md) ·
[Earlier centered artwork study](../art/review/sluice-b-full-snake-turns-v22/README.md) ·
[Full-snake artwork for all eight turns](../art/review/sluice-b-full-snake-turns-v21/README.md) ·
[Painted outline and native pixels](../animation/east-to-south-painted-edge-v20-review.md) ·
[Full-snake artwork in Godot](../animation/east-to-south-full-turn-art-v19-review.md) ·
[Stable bandana flap through the second turn](../animation/east-to-south-bandana-v18-review.md) ·
[Matching neck profiles and broader triangle](../animation/east-to-south-bandana-v16-review.md) ·
[Compact bandana knot](../animation/east-to-south-knot-v15-review.md) ·
[Matching knot in both profiles](../animation/east-to-south-knot-v14-review.md) ·
[Earlier west-facing knot reveal](../animation/east-to-south-knot-v13-review.md) ·
[Outlined bandana and west-facing fit](../animation/east-to-south-bandana-v12-review.md) ·
[Earlier fitted bandana study](../animation/east-to-south-bandana-v11-review.md) ·
[Three- and five-pose comparison](../animation/east-to-south-cadence-v10-review.md) ·
[Original half-resolution sprite drawings](../animation/east-to-south-original-pixels-v9-review.md) ·
[Earlier pixel-cluster study](../animation/east-to-south-pixel-clusters-v8-review.md) ·
[Chin outline review](../animation/east-to-south-chin-rim-v7-review.md) ·
[Half-resolution trial](../animation/east-to-south-half-resolution-v1-review.md)

## Archived twelve-pose animation tools

The [animation factory](../animation/README.md) plans twelve-key grid turns,
registers individual drawings, and captures the same poses and timed motion
from the native Godot viewport. The [pilot evidence](../animation/README.md#pilot-evidence)
covers east → south and the shared south → west handoff.

## Earlier textured east-to-south turn

Open [archive/turn_studies/live_sluice_turn.tscn](turn_studies/live_sluice_turn.tscn) and press **F6**. The
source-painted board is fixed. A 312-pixel body
follows the rounded grid lane with the scales attached to the skin.
The head and bandana use five key drawings, including distinct 22.5° and
67.5° views, with 61 total sprites. The head faces the direction of travel.

The live contact shadow samples the head and belly paint from all six
approved poses. It interpolates between those samples and continues beneath
the scarf as the head turns.

The left and right arrows step through the motion at 120 steps per second,
Space pauses, and R replays.

- [Five head directions in Godot](../art/review/sluice-b-textured-turn-v3/five-head-directions.png)
- [Artwork and live contact shadows](../art/review/sluice-b-contact-shadow-v2/reference-and-live.png)
- [Updated live turn](../art/review/sluice-b-textured-turn-v3/live-turn.mp4)
- [All six approved poses](../art/review/sluice-b-exact-poses-v2/six-poses.png)

## Alternate turn with eased motion

Open [archive/turn_studies/natural_sluice_turn.tscn](turn_studies/natural_sluice_turn.tscn) and press **F6**,
or run `versions/foxtrot/tools/Launch-foxtrot.command res://archive/turn_studies/natural_sluice_turn.tscn`.
It uses the same art and tile lanes. The snake starts gently, slows as the
bend tightens, and settles as it reaches the exit. The head starts looking
around the corner while the neck is still on the straight lane. The body
keeps its length. Press **G** to toggle the rail and arrows. Cyan shows
travel and gold shows gaze. All five key views use a single turn sheet
registered to one neck socket at the same scale.

- [Cleaned-up neck in the vertical pose](../art/review/sluice-b-natural-turn-v5/vertical-clean.png)
- [Redrawn turn with gaze and travel guides](../art/review/sluice-b-natural-turn-v4/live-turn-guides.mp4)
- [Previous guided turn](../art/review/sluice-b-natural-turn-v3/live-turn-guides.mp4)
- [Native capture with anticipatory gaze](../art/review/sluice-b-natural-turn-v2/live-turn.mp4)
- [First alternate turn](../art/review/sluice-b-natural-turn-v1/live-turn.mp4)

## South-to-west corner

Open [archive/turn_studies/sluice_south_west_turn.tscn](turn_studies/sluice_south_west_turn.tscn) and press **F6**,
or run `versions/foxtrot/tools/Launch-foxtrot.command res://archive/turn_studies/sluice_south_west_turn.tscn`.
This standalone preview uses the same board, body texture, pixel scale, and
guide controls. The opening head pose uses the approved south-facing sprite.
Four new drawings carry the head to west at 22.5° intervals, with 61 yaw cels
after interpolation. Every pose shares the neck socket. The knot tucks behind
the jaw while the drape remains visible.

The body rises into the bandana as it turns west, with the white belly along
the lower edge. The rail guides still show the ground path.

- [Full guided Godot capture](../art/review/sluice-b-south-west-v2/live-turn-guides.mp4)
- [West-facing neck without guides](../art/review/sluice-b-south-west-v2/west-neck-clean.png)
- [First guided capture](../art/review/sluice-b-south-west-v1/live-turn-guides.mp4)
- [Source drawing](../art/source/sluice-b-south-west-head-turn-v1.png) and [generation prompts](../art/source/sluice-b-south-west-head-turn-v1-prompt.txt)
- [Palette-matched runtime sheet](art/runtime/sluice-b-south-west-turn-v2.png) and [registration tool](../tools/art_pipeline/prepare_sluice_south_west_turn.gd)
- [West-facing palette before and after in Godot](../art/review/sluice-b-west-palette-v1/palette-before-after.png)

## Two continuous turns

Open [archive/turn_studies/sluice_two_turns.tscn](turn_studies/sluice_two_turns.tscn) and press **F6**, or run
`versions/foxtrot/tools/Launch-foxtrot.command res://archive/turn_studies/sluice_two_turns.tscn`.
The route plays east → south → west in one run on the same grid. The two
head strips meet at the same south-facing cel. The guides are on by default.
The body rounds upward into each side-profile bandana. The scale texture
accounts for the longer outside of each bend. The belly stripe keeps its
painted colors and narrows toward the outline as the body turns away.

During the south-to-west turn, the end of the body follows the bandana inward
as the head looks ahead. The west-facing upper neck rises into the head outline.
Each quarter turn blends paint across the full interval between its registered
poses and uses 121 runtime yaw cels to reduce abrupt sprite changes.
The gaze eases into its look-ahead limit. The intermediate cels sample the
paint between source pixels and retain a hard outline at game resolution.

- [Full guided Godot capture with eased head rotation](../art/review/sluice-b-two-turns-v6/live-turns-guides.mp4)
- [South-to-west neck close-ups](../art/review/sluice-b-two-turns-v4/west-neck-sequence.png)
- [Straight west-facing neck width comparison](../art/review/sluice-b-west-width-v1/west-width-comparison.png)
- [Earlier guided capture with the rounded west-facing shoulder](../art/review/sluice-b-west-width-v2/live-turns-guides.mp4)
- [Rounded west-facing shoulder close-up](../art/review/sluice-b-west-width-v2/godot-west.png)
- [Neck and belly taper close-up](../art/review/sluice-b-two-turns-v3/neck-and-belly-closeups.png)
- [Generated target and prior Godot profile frames](../art/review/sluice-b-two-turns-v2/target-vs-godot.png)
- [Original two-turn capture](../art/review/sluice-b-two-turns-v1/live-turns-guides.mp4)

## Six artwork poses per turn

Open [archive/turn_studies/sluice_six_pose_turns.tscn](turn_studies/sluice_six_pose_turns.tscn) and press **F6**.
Each quarter turn registers six drawings at 0°, 18°, 36°, 54°, 72°, and 90°
relative to its entry direction. Four new drawings sit between each pair of
approved endpoints, and both turns share one south-facing sprite. The body
uses the same continuous grid route as the preceding preview.

- [Both sets of registered artwork](../art/review/sluice-b-six-poses-v1/six-poses-per-turn.png)
- [Guided Godot playback](../art/review/sluice-b-six-poses-v1/live-turns-guides.mp4)
- [East-to-south generation prompt](../art/source/sluice-b-east-six-pose-drawings-v1-prompt.txt)
- [South-to-west generation prompt](../art/source/sluice-b-west-six-pose-drawings-v1-prompt.txt)

## Twelve artwork poses per turn

[Even-outline held artwork](../animation/east-to-south-crown-rim-v6-review.md) is the
full-resolution comparison. The description and captures below document the
[morphed v1 scene](turn_studies/sluice_twelve_pose_turns_morphed_v1.tscn).
Each turn has ten new intermediate drawings, the two approved endpoints,
and 166 total runtime sprites. Both turns share the south-facing drawing.
The eye landmarks align to the painted irises. The east-to-south face shifts
toward the south lane while the bandana stays seated at the same neck socket.
High-contrast facial details favor one drawing during interpolation.

- [All artwork poses](../art/review/sluice-b-twelve-poses-v1/twelve-poses-per-turn.png)
- [Guided Godot playback with the head aligned to the grid](../art/review/sluice-b-twelve-poses-v3/live-turns-guides.mp4)
- [Grid alignment before and after](../art/review/sluice-b-twelve-poses-v3/grid-alignment-before-after.png)
- [Previous Godot playback with corrected eye landmarks](../art/review/sluice-b-twelve-poses-v2/live-turns-guides.mp4)
- [Original twelve-pose playback](../art/review/sluice-b-twelve-poses-v1/live-turns-guides.mp4)
- [East-to-south source](../art/source/sluice-b-east-twelve-pose-drawings-v1.png) and [prompt](../art/source/sluice-b-east-twelve-pose-drawings-v1-prompt.txt)
- [South-to-west source](../art/source/sluice-b-west-twelve-pose-drawings-v1.png) and [prompt](../art/source/sluice-b-west-twelve-pose-drawings-v1-prompt.txt)

### Artwork and Godot pose review

The review sheets show all twelve source paintings beside their live Godot
poses for each corner. Both panels share the body position, board, and
crop. The left panel places the original registered artwork at its assigned
angle. The right panel shows the current runtime placement, including the
east-to-south registration offsets and the live knot layer. Gold marks gaze,
cyan marks travel, and the white dot marks the neck socket.

- [East to south, all twelve pairs](../art/review/sluice-b-pose-check-v1/east-to-south.png)
- [South to west, all twelve pairs](../art/review/sluice-b-pose-check-v1/south-to-west.png)
- [Exact pose, angle, and socket index](../art/review/sluice-b-pose-check-v1/pose-index.json)

To regenerate the sheets, launch Godot graphically with
`versions/foxtrot/tools/Launch-foxtrot.command --script res://tools/capture/capture_sluice_pose_review.gd -- "/absolute/output/directory"`.

### East-to-south poses 9–11 redraw

The earlier revision tested three guide-based drawings with uniform resizing
to preserve their original proportions. The artwork and live capture use the
same crop and body pose.

- [Guide cards used to generate the artwork](../art/source/sluice-b-east-09-11-guide-v1.png)
- [Three artwork and Godot comparisons](../art/review/sluice-b-east-09-11-v2/east-poses-09-11.png)
- [Full east-to-south turn](../art/review/sluice-b-east-09-11-v2/east-to-south-guides.mp4)
- [Generation prompts](../art/source/sluice-b-east-09-11-prompt.txt)

### East-to-south poses 7–10 redraw

Poses 7–10 were painted together between the retained poses 6 and 11.
The far eye comes into view and the nose moves toward the center in order.

- [Guides](../art/source/sluice-b-east-07-10-guide-v1.png) and [endpoint references](../art/source/sluice-b-east-07-10-endpoints-v1.png)
- [Generated artwork](../art/source/sluice-b-east-07-10-drawings-v1.png) and [prompt](../art/source/sluice-b-east-07-10-prompt.txt)
- [Four artwork and Godot comparisons](../art/review/sluice-b-east-07-10-v1/east-poses-07-10.png)
- [Full east-to-south turn](../art/review/sluice-b-east-07-10-v1/east-to-south-guides.mp4)

### East-to-south exit order

Open [archive/turn_studies/sluice_east_redraw_review.tscn](turn_studies/sluice_east_redraw_review.tscn) and press
**F6**. The two near-south drawings are ordered by their nose offset and
positioned at the neck socket with whole-pixel translations.
The flipbook displays one original artwork cel per video frame on a fixed
grid, with the earlier order on the left and the corrected order on the right.

- [Sprite-only flipbook](../art/review/sluice-b-east-exit-order-v1/sprite-flipbook.mp4)
- [Full east-to-south turn in Godot](../art/review/sluice-b-east-exit-order-v1/east-to-south-guides.mp4)

## Moonwell gameplay archive

Foxtrot's original Moonwell prototype is a playable 12 × 9 Snake board with
a deterministic replay. Open [archive/moonwell/moonwell_original.tscn](moonwell/moonwell_original.tscn)
and press F6, or run
`versions/foxtrot/tools/Launch-foxtrot.command --resolution 960x600 res://archive/moonwell/moonwell_original.tscn`.
The painted variant is available in [archive/moonwell/moonwell_painted.tscn](moonwell/moonwell_painted.tscn).
See the [architecture decision](../../../docs/decisions/0005-foxtrot-snake.md) and the
[throat wrap decision](../../../docs/decisions/0007-foxtrot-throat-wrap.md).

| Control | Action |
| --- | --- |
| Arrows or WASD | Steer and take over from the replay |
| R | Start or restart a player round |
| T | Restart the replay |
| Space | Pause or resume |
| B | Toggle Charlie’s bandana |

Swipe steering is implemented. Physical touch devices are still to be checked.

## Bandana review

- [Slow East → North → West turn](../art/review/flank-drape-v2/slow-turn.mp4) and [matched profile](../art/review/flank-drape-v2/slow-turn.png).
- [Earlier fit at the first fruit bite](../art/review/throat-wrap-v2/fruit-bite.mp4) and [matched contact still](../art/review/throat-wrap-v2/fruit-bite.png).
- [Original twelve-second art reference](../art/review/moonwell-replay-v3.mp4).

## Painted variant archive

- [Gameplay replay](../art/review/moonwell-replay-v5.mp4) and [gameplay still](../art/review/moonwell-gameplay-v5.png).
- [Raised approach, dip, contact and recovery](../art/review/charlie-plunge-v5.png), captured from one fruit pickup.
- [Eight runtime headings](../art/review/charlie-runtime-directions-v5.png), clockwise from East, with East at the top left.
- [Dressed and bare sprite preparation](../art/review/charlie-painted-source-v1.png) and [runtime bandana comparison](../art/review/bandana-fit-v5.png).
- [Original Moonwell concept](../art/source/charlie-moonwell-concept-v1.png) and [prompt](../art/source/charlie-moonwell-concept-v1.txt).
- [Original turnaround](../art/source/charlie-turnaround-guide-v1.png) and [prompt](../art/source/charlie-turnaround-guide-v1.txt). The eight runtime heads and their cloth layers are cut from this image. The moving body uses scale and scute paint from the original Moonwell concept.
- [Original clearing plate](../art/source/moonwell-plate-v1.png), [prompt](../art/source/moonwell-plate-v1.txt), and [registered runtime plate](art/runtime/moonwell-plate-v1.png).
- [Prototype plan](../PLAN.md) and [painted revision delivery record](../../../history/changes/foxtrot-02-painted-plunge.md).

## Neutral B chronological turn reference

Open [archive/turn_gallery/turn_reference.tscn](turn_gallery/turn_reference.tscn) in Godot and press F6, or run
`versions/foxtrot/tools/Launch-foxtrot.command res://archive/turn_gallery/turn_reference.tscn`. Every turn
has 97 poses at one native pixel of rail travel per step. The left and right
arrows step through frames. Up and down select a turn. Space pauses, R
replays, B toggles the cloth, G marks the five cells, and A marks the
right-hand triangle anchor in amber and the left-hand knot anchor in cyan.

[Turn sheets, indexed poses and playback](../art/review/sluice-b-turn-reference-v1/README.md)

## Exact source pose archive

The [reference pose playback](../art/review/sluice-b-exact-poses-v2/reference-pose-playback.mp4)
was recorded by rendering Godot’s [exact pose scene](exact_pose/exact_pose_review.tscn)
and stepping through its poses for capture. The [source comparison](../art/review/sluice-b-exact-poses-v2/pixel-verification.json)
covers all six panel interiors. Open the exact pose scene directly to review its original plates.

## Neutral B procedural turn gallery

The turn gallery is a Godot rehearsal scene for the raised green snake in the
[approved six-pose reference](../art/source/sluice-b-grid-reference-v1.png). It
plays all eight quarter turns with five occupied cells. Open
[archive/turn_gallery/turn_gallery.tscn](turn_gallery/turn_gallery.tscn) in Godot and press F6, or run
`versions/foxtrot/tools/Launch-foxtrot.command res://archive/turn_gallery/turn_gallery.tscn` from the repository root.

The left and right arrows choose a turn, Space pauses, and R replays the current
turn. B toggles the bandana and G highlights the five occupied cells.
The [slow-motion reel](../art/review/sluice-b-jaw-fit-v1/all-eight-turns.mp4) and
[exit poses](../art/review/sluice-b-jaw-fit-v1/exit-poses.png) show native Godot captures.
The [profile comparison](../art/review/sluice-b-jaw-fit-v1/profile-comparison.png)
pairs the reference on the left with the native render on the right at the
same tile pitch. The body uses sampled green and gold paint from the reference,
and the scarf wraps directly behind the jaw.
