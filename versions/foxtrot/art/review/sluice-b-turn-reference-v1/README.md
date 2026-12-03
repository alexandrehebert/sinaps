# B’s chronological turn reference

[Watch all eight turns](all-eight-turns.mp4) · [Inspect the grid and cloth anchors](grid-and-anchors.png) · [Open the frame index](frame-index.json)

Read each sheet left to right, then down to the next row. It contains every
one-native-pixel step of the turn, with 97 poses including the first and last.

| Incoming | Left turn | Right turn |
| --- | --- | --- |
| East | [East → North](east-north.png) | [East → South](east-south.png) |
| South | [South → East](south-east.png) | [South → West](south-west.png) |
| West | [West → South](west-south.png) | [West → North](west-north.png) |
| North | [North → West](north-west.png) | [North → East](north-east.png) |

Each frame advances its predecessor on the same five-cell rail. The frame
index records the predecessor, occupied cells, heading, head and tail
positions, and both cloth attachments and their projected depths.
Amber marks the triangle's sewn point on B's right flank. Cyan marks the knot
on B's left flank. The nearer artwork can cover the far cloth.

The three pictured head angles and the gold cloth paint were sampled from
the [approved screenshot](../../source/sluice-b-grid-reference-v1.png)
at Godot's 24-pixel tile pitch. The remaining head angles and transitions
are derived views. Open the [Godot reference scene](../../../archive/turn_gallery/turn_reference.tscn)
to step through every image or toggle the grid and attachment marks.
