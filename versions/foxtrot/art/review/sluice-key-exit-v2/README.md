# Sluice key and exit

[Vortex Pass replay of the key through the left-to-up turn](continuous-key-outline.mp4) · [Floor and carry sprites at equal scale](native-size-key-comparison.png) · [Native sprite sheet](key-and-exit-native.png)

Foxtrot uses the [v2 key and rounded doorway sprites](../../../game/sluice/art/key-exit-v2/)
at one sprite pixel per game pixel. Their [pixel drawings](../../../tools/art_pipeline/sluice_key_exit_drawings.py)
are the source for the sprite packer. The floor shader shades the foundation
blocks and worn approach using the board’s terracotta paint. The doorway’s ground anchor sits 18
pixels below the center of its cell. The rounded opening spans 62 × 62 pixels
at its widest and tallest points. The surrounding stonework overlaps the
tile seams, and the lock stays centered on Charlie’s approach.
The sixteen carry overlays seat the key in each snake’s registered closed-jaw
pose. The carried sprite rotates the floor key at its original pixel size.
Viewed head-on, the shaft sits at the center of the mouth. The lips cover the
base of the outline where it crosses the muzzle. The exposed edge keeps its
full outline through turns.
The teeth face down when Charlie carries the key left or right. Facing
straight up or down shows the blade from above, hiding the teeth.
The muzzle hides the grip in rear views.
[Coral carrying the key in Sluice](coral-key-grip.png)

Charlie settles onto the center line if he turns just before the lock. He
pulls his head back and hops forward to insert the key. The key's bronze bow
stays fixed in the lock while Charlie eases back and shakes his head. Each
insertion frame uses the same two ink bands as the carried key.
Small puffs of dust spread over the paving from the stone feet
as the bronze shutter lifts behind the arch. Charlie starts
stretching as it lifts, then slips behind the lintel and jambs. He stays
solid over the paving. Inside the dark recess, the head and each section of
the body fade into progressively larger pixels. The win appears after the
tail disappears.
Open **Playback → Key and exit** in Foxtrot Debug to inspect
the poses in a turn, or play **Vortex Pass** to see the complete interaction.

Rebuild the game sprites and review sheet from the repository root with
Python and Pillow.

```sh
python3 versions/foxtrot/tools/art_pipeline/prepare_sluice_key_exit.py
```
