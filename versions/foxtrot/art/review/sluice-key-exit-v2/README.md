# Sluice key and exit

[Current round key artwork and carry poses](../../source/full-maps/round-key/README.md)

[Vortex Pass replay of the red warning and gold open crown](../sluice-exit-proposal/red-warning-gold-exit.mp4) · [Floor and carry sprites at equal scale](native-size-key-comparison.png) · [Native sprite sheet](key-and-exit-native.png)

Foxtrot uses the [v2 key and rounded doorway sprites](../../../game/sluice/art/key-exit-v2/)
at one sprite pixel per game pixel. Their [pixel drawings](../../../tools/art_pipeline/sluice_key_exit_drawings.py)
are the source for the sprite packer. The floor shader shades the foundation
wear and the sunrise engraving using the board’s terracotta paint. The wear
fades into the existing tiles, with small stone chips along the threshold.
The gate casts a shadow in the same direction and tint as Charlie. Its
shutter shadow recedes as the passage opens.
The doorway’s ground anchor sits 23
pixels below the center of its cell so the stone feet meet the lower grid seam.
The rounded opening spans 62 × 62 pixels
at its widest and tallest points. The decorative sandstone monument spans
three tile columns, with the lock centered on Charlie’s approach.
The sixteen carry overlays seat the key in each snake’s registered closed-jaw
pose. The carried sprite rotates the floor key at its original pixel size.
Viewed head-on, the shaft sits at the center of the mouth. The lips cover the
base of the outline where it crosses the muzzle. The exposed edge keeps its
full outline through turns.
The teeth face down when Charlie carries the key left or right. Facing
straight up or down shows the blade from above, hiding the teeth.
The muzzle hides the grip in rear views.
[Coral carrying the key in Sluice](coral-key-grip.png)

The two buttresses occupy their own collision cells. The center cell accepts
an approach from below with the key. The crown and keyhole pulse red if
Charlie approaches empty-mouthed. Charlie settles onto the center line if he
turns just before the lock. He
pulls his head back and hops forward to insert the key. The key's bronze bow
stays fixed in the lock while Charlie eases back and shakes his head. Each
insertion frame uses the same two ink bands as the carried key.
Small puffs of dust spread over the paving from the stone feet
as the bronze shutter lifts behind the arch. The sunburst crown lights from
its center outward as the jamb lamps come on and stays gold while the gate
is open. The rising shutter reveals the
stairs and lets warm light spill onto the threshold. Charlie starts
stretching as it lifts, then slips behind the lintel and jambs. He stays
solid over the paving. Inside the dark recess, the head and each section of
the body fade into progressively larger pixels. The win appears after the
tail disappears.
Open **Playback → Key and exit** in Foxtrot Debug to inspect
the poses in a turn, or play **Vortex Pass** to see the complete interaction.

Rebuild the current game sprites from the repository root with Python and
Pillow. Capture the current key preview in the live game.

```sh
python3 versions/foxtrot/tools/art_pipeline/prepare_sluice_key_exit.py
```
