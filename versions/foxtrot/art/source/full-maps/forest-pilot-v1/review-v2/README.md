# Registered Forest proposal review

The original populated sources and [their prompts](../prompts.md) remain
intact. These plates use the registered cleanup paintings and the current
Foxtrot renderer in a disposable review project. The campaign still loads
its existing scenes and materials.

| Review plate | What to inspect |
| --- | --- |
| [Clean proposals at 1×](clean-proposals-at-1x.webp) | Complete scenery and live-rendered actors without guides. |
| [Registered grid and actual playable boundary at 1×](grid-and-boundary-at-1x.webp) | Cyan squares and center marks are gameplay-grid annotations. Orange crosses mark blocked river cells. Gold marks the exit and its approach. Rounded green dashes are drawn by the game's own boundary node. |
| [Campaign framing at 1×](campaign-comparison-at-1x.webp) | Current game and proposal at the same pose, seed and 1106 × 876 crop, with the live dashed guide. |
| [Actors, outlines and shadows at 1×](actors-and-shadows-at-1x.webp) | Check the full tapered tail, neck join, bandana and food ink, and the contribution of the real shadows. The third view in each row hides the snake shadow and any separate forage shadows. |
| [Matched movement checkpoints at 1×](motion-comparison-at-1x.webp) | Two held frames of the First Bites north turn, then Portal Crossing intake, emergence and amber after tail clearance. |

Open at actual size. The square grid is 62 native pixels per side. Grid
labels use zero-based coordinates. S is spawn, E is the exit, F is forage,
K is the floor key, B is the blue entry and A is the amber exit. The engine's
inset dashed guide is a visual aid distinct from the collision grid.

| Map | Registration | Gameplay anchors |
| --- | --- | --- |
| [First Bites](first_bites-registration.json) | 1360 × 1078, origin (277, 260). Campaign crop starts at (127, 101). | Spawn (2, 8), exit (6, −1) from (6, 0). Seed 42 places berries (3, 5), crabapple (7, 2), and pear (9, 5). |
| [Portal Crossing](portal_crossing-registration.json) | 1440 × 954, origin (255, 260). Campaign crop starts at (167, 39). | Spawn (2, 3), blue (4, 3), amber (9, 3), key (11, 3), and exit (11, −1) from (11, 0). Columns 6 and 7 block walking. |

The 1× registration uses the existing uniform cleanup transforms documented
in the [pilot source guide](../README.md#source-and-registration). The First
Bites forage altars and food are drawn by the existing game. The two Portal
Crossing mouths remain 310 px apart and the blocked gap is 124 px wide. The
[map scale review](../../map-scale-review.md) records the current 160 px
crabapple altar, 77 px First Bites shutter, 68 px Portal Crossing shutter
and roughly 36 px key body for comparison. The painted proposal openings
have yet to be fitted to the animated shutters.

The plate comparison uses Godot 4.6.3 Compatibility in windowless Chrome.
The default scenes are rendered first, then the harness swaps in the
registered painting and hides the old scenery and gate art. It leaves the
runner, outline materials, shadow geometry, pickups, vortex shaders and
boundary in Godot. Both proposal gates are illustrative paint. Their moving
shutters and the proposal's eventual foreground depth and wind layers
remain unverified. On Portal Crossing some painted slate lips project
toward the walkable lanes. In First Bites some canopy tips and tall tufts
project into the outer routes. The next art decision is whether those
intrusions should be reduced before authoring the separate scenery layers.

The frames show representative poses rather than an uninterrupted playback.
The rendered oak and portal regression fixtures exercise the **current**
campaign assets independently. Continuous motion on the proposals,
revised scenery occlusion, gate animation, native desktop rendering,
mobile touch and physical-device performance remain open.

## Recreate the captures

Stage [capture script](capture.gd.in) and [capture scene](capture.tscn.in) as
`res://review/capture.gd` and `res://review/capture.tscn` in a disposable
copy of Foxtrot. Register the two cleanup paintings with the uniform scales
and translations from the pilot guide as
`res://review/first_bites_terrain.png` and
`res://review/portal_crossing_terrain.png`. Make the temporary review scene
the startup scene and include these resources in the temporary Web export.
The Web fixture prints base64 PNG frames and the session layout as JSON.
[Build the review plates](build-plates.py) from the decoded captures without
resampling them. [Commands and combined verification](../../../../../docs/audit/combined-refactor-review.md)
