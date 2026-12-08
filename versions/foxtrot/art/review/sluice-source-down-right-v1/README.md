# Source-art Down → Right

[Down on the original grid](down-four-panel-comparison.png) ·
[Down-right at frame 40](diagonal-four-panel-comparison.png) ·
[Right on the original grid](right-four-panel-comparison.png)

[Native Godot replay through tail clearance](down-to-right-native.mp4) ·
[Final guided frame](tail-clear.png)

Each comparison shows the same 495 × 495 board crop at 1×. The four panes
show the artwork placed on the grid, Godot's static reconstruction, the
running Godot renderer, and the artwork-to-live pixel difference before
guides are drawn. The Down and Right poses use source paint. The 45° reference
uses a reflected version of the generated full-snake study from Down → Left.
Its scale and fold details still differ from the supplied six-panel painting.
The right exit uses its own horizontal flank and belly sampled from the
original top-left panel.

The native Godot capture verified the three cels in order, arrow-key steering,
the slider, the middle cel's bandana tint mask, and tail clearance. See the
[play and capture commands](../../../archive/MILESTONES.md#original-art-steering-milestones).

Both directions passed at 60 Hz with 214 native frames, 6/9/9 bend ticks by
cel, 119 px/s and 7 px of tail clearance. The Down → Right capture shows
44.2° travel and 45° gaze at frame 40. The six Down → Left comparison
crops and playback frames 0, 40 and 213 match the prior capture pixel for
pixel. Static reconstructions match the registered reference in all three
Down → Right panels. The live contact shadow and the texture and silhouette
at the bend and taper still show differences.
