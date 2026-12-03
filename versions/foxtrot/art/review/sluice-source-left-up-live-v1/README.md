# Left → Up native Godot review

Open [Left → Up](../../../game/sluice/routes/left_to_up.tscn) with **F6** or press
**6** in any original-art milestone. **←** approaches, **↑** queues the
turn or resumes from the slider, **R** resets, and **1** and **2** show
the registered Left and Up references. **3** toggles their live and static
comparisons. **P** returns to Play.

[Replay through tail clearance](left-to-up-native.mp4) ·
[Frame 40](timeline-frame-40.png) · [Tail clear](tail-clear.png)

| Pose | Native four-pane comparison | Raw RGB pixel diff |
| --- | --- | --- |
| Left entry | [Guided comparison](left-four-panel-comparison.png) | [Pixels](left-pixel-diff.png) |
| 45° up-left | [Guided comparison](diagonal-four-panel-comparison.png) | [Pixels](diagonal-pixel-diff.png) |
| Straight Up | [Guided comparison](up-four-panel-comparison.png) | [Pixels](up-pixel-diff.png) |

Each pane uses the same 495 × 495 board at native 1×. The top row holds
the reference and Godot static reconstruction. The bottom row holds
live Godot and the artwork-to-live pixel diff. The identical cyan travel
and gold gaze guides are added after computing the diff.

The [approved rear-facing plates](../sluice-source-left-up-art-v1/README.md)
are preserved. The static reconstruction draws their sprite and
floor-shadow layers separately and matches both approved PNGs exactly.
Live uses the source head-and-cloth cutouts, a dynamic 3 px outline, and
the existing body renderer. The pixel diff shows remaining differences
in body paint, outlines, tail geometry and head-shadow shape.

The body shadow reaches grout row 442, and row 443 stays clear across
the four measured midpoint columns. The cream mask shows five contiguous
rows across 25 sampled straight-flank columns and no cream on the vertical
body. The palette tests check both new cels for recoloring outside the
cloth. The rear head uses a fixed socket for each cel and stays native size.
Eleven cap samples stay covered at each frame.

The 214-frame replay ran at 119 px/s and 60 Hz, with 6/9/9 in-bend ticks.
Frame 40 shows −134.2° travel and −135° gaze. The final socket is (91, 63)
and the tail is at (91, 375), 7 px beyond the arc.

All four earlier native routes and the default Foxtrot launch passed.
Left → Down matches its newest capture pixel for pixel on the board.
The other three match their earlier board captures outside the shared
Down cheek and bandana refinement introduced before Left → Up.
