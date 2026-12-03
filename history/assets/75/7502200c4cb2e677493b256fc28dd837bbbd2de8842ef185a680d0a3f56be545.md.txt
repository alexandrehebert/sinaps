# Charlie tail shadow taper v1

The shadow ribbon already followed the tail’s width, but its fixed five-pixel southward shift left a dark strip beneath the thinnest part. The shift now follows the same taper used to draw the tail and reaches zero at the tip. The full-width belly keeps its five-pixel cast, and the raised neck blends into the same head footprint. The arena’s plum palette and 3 × 3 pixel clusters still shape the edges.

## Native before and after

Before on the left, after on the right. Both sides use the same replay pose on the 48 px Twilight Forest grid, enlarged 3× with nearest-neighbor sampling.

![Straight run](straight-before-after-v1.png)

![Forest loop bend](forest-bend-before-after-v1.png)

![Reverse loop bend with a two-cell body](reverse-bend-before-after-v1.png)

[Full map at native resolution](map-straight-v1.png)

The number of visible shadow pixels inside the tail crop fell from 672 to 582 on the straight run, from 578 to 443 on the Forest bend, and from 444 to 354 on the Reverse bend. The full-width body and head region matched exactly on the straight run. With Charlie’s shadow hidden, the actor and map matched pixel for pixel in all three poses. Captured in Godot 4.6.3 on macOS. Artistic approval and Web and phone rendering remain open.
