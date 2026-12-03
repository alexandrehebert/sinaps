# Down → Right shadow placement

[Same-frame before and after](shadow-closeup.png) ·
[Guided native Godot replay](down-to-right-native.mp4) ·
[Final frame after tail clearance](tail-clear.png)

The old right-facing contact shadow pooled behind the bandana. The original
puts it under the jaw and out toward the muzzle. The live footprint now
follows the original Right plate and blends continuously from the Down
footprint as the snake turns. The footprint is composited with the body
shadow in board coordinates.

Against the registered Right plate, the mean absolute RGB error in the
2,052 sampled floor pixels around the head fell from 27.65 to 4.09 per
channel. The captured shadow remains an approximation of the painted edge.
Native play still runs at 119 px/s and clears the bend by 7 px.

The guided 1× sheets include source or derived artwork, Godot static,
Godot live and the pixel diff.

- [Down](down-four-panel-comparison.png)
- [45°](diagonal-four-panel-comparison.png)
- [Right](right-four-panel-comparison.png)

[Previous review](../sluice-source-down-right-v2/README.md)
