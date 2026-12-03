# Full-snake artwork on the fixed Sluice grid

Read each row left to right. Each turn has a straight-facing entry, three
intermediate drawings and a straight-facing exit. The tail follows the
same grid rail while the head turns. The exact south-facing board pose
is shared between the east-to-south exit and the south-to-west entry.

[All eight turns with guides](all-turns-guides.png) · [Clean artwork](all-turns.png) · [Pose index](index.json)

| Turn | Clean artwork | Travel and gaze guides |
| --- | --- | --- |
| East to North | [Artwork](east-to-north.png) | [Guides](east-to-north-guides.png) |
| East to South | [Artwork](east-to-south.png) | [Guides](east-to-south-guides.png) |
| South to East | [Artwork](south-to-east.png) | [Guides](south-to-east-guides.png) |
| South to West | [Artwork](south-to-west.png) | [Guides](south-to-west-guides.png) |
| West to South | [Artwork](west-to-south.png) | [Guides](west-to-south-guides.png) |
| West to North | [Artwork](west-to-north.png) | [Guides](west-to-north-guides.png) |
| North to West | [Artwork](north-to-west.png) | [Guides](north-to-west-guides.png) |
| North to East | [Artwork](north-to-east.png) | [Guides](north-to-east-guides.png) |

Cyan marks the body route and direction of travel. Gold marks the neck
socket and intended head gaze. The panels share Foxtrot's 495-pixel board
and original tile pitch.

The [source drawings, exact ImageGen prompts and grid references](../../source/sluice-b-full-snake-turns-v23)
preserve the original on-grid full-snake images. The default route's
entry, shared south pose and west exit reuse the approved painting.
The six other turns use paint from their whole-snake artwork registered
to the same board rails. They share the four canonical straight-facing
drawings where the snake enters or exits.

The [registered textures](../../../archive/art/runtime/sluice-b-full-snake-v23) include
28 head/bandana sprites, 28 tail-to-neck body strips and 40 fixed-board
gallery textures. The runtime draws the painted rim once and derives
a contact shadow beneath the pose. During the replay the body paint
follows the original live rail.

Press **F5** in the Foxtrot project for the live east → south → west
replay. Press **V** and step with **←/→** to see all 40 poses in Godot.
Press **V** or **Esc** to return to the replay.

[Native Godot replay at 60 fps](godot-replay-60fps.mp4) · [Native held-pose sheet](godot-route.png) · [Verification results](verification.json)

The replay kept the original neck path, timing and hold thresholds across
313 frames. All 40 gallery positions were in bounds and matched the
registered opaque artwork pixels. The live head and bandana also matched
the registered paint, with zero pixel differences.
