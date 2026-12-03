# Sluice forage redraw

[Gameplay video of all 15 pickups](foxtrot-full-tile-forage.mp4) · [All 24 registered frames](forage-sprites-on-tiles.png) · [Grid center comparison](body-centers.png) · [Food height adjustment](food-height-adjustment.png) · [Native apple frame](apple-in-game.png) · [Native scarab frame](scarab-in-game.png)

Foxtrot's current Game draws each atlas pixel as one native viewport pixel.
The snake and pickups share that raster and the new pickups have a
one-pixel dark edge. The 12 food silhouettes measure 56–65 pixels along
their longest edge on the 62-pixel grid. Each pickup uses its main body as
the cell anchor, with leaves, stems, legs and wings extending around it.
Eight foods sit 2–5 native pixels above that anchor for visual balance.
The plum moth spans 66 pixels with its wings spread. Larger silhouettes can
reach across interior grout.
The game clips artwork at the board perimeter and collects the pickup from
its original grid cell.

ImageGen redrew the 15 designs using the earlier sheets for item order
and pose identity, and the [native Godot capture](../sluice-forage-v1/scarab-in-game.png)
for the palette, outline, and pixel pitch. The exact prompts and original
transparent sheets are preserved:

- [Food source](../../source/sluice-forage-v2.png) · [Food prompt](../../source/sluice-forage-v2.prompt.txt)
- [Insect source](../../source/sluice-forage-insects-v2.png) · [Insect prompt](../../source/sluice-forage-insects-v2.prompt.txt)

Run the [v2 preparation script](../../../tools/art_pipeline/prepare_sluice_forage_v2.py)
with Python and Pillow to regenerate the [96 × 96 px cel atlas](../../../game/sluice/art/sluice-forage-v2.png).
The script isolates connected silhouettes, registers each food's body and
each insect's carapace or thorax to the cell center, and adds the native-pixel
edge and ground shadows.

Godot 4.6.3 passed all eight Foxtrot Debug route checks, the Game and F1
transitions, and the isolated Foxtrot Player smoke check. The boundary
check compares the rendered open moth against the empty outer gutter.
The 60 fps video uses a staged spawn route to show every pickup in one
continuous run, displayed at 2× native scale with nearest-neighbor sampling.
