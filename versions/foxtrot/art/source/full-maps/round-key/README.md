# Round gold key

The [original screenshot](screenshot-reference.png) supplied the ring-shaped
bow, amber bevel, dark outline, and two teeth. The key was hand-painted in
the populated Portal Crossing composition at its gameplay anchor. Each
working map places that paint on the same cell used by gameplay. The terrain,
thresholds, and portals retain their native proportions. [Placement](placement.json)

Use the [current in-game map references](../live/README.md) for design and
previews. The compositions below record the original key placement pass.

| Where | Key placement compositions |
| --- | --- |
| Campaign | [The Key](the-key.webp) · [Portal Crossing](portal-crossing.webp) · [Vortex Riff](vortex-riff.webp) · [Switchyard](switchyard.webp) · [Tidebreak](tidebreak.webp) · [Canopy Bends](canopy-bends.webp) · [Jade Galleries](jade-galleries.webp) |
| Biome Court | [Forest](forest.webp) · [Desert](desert.webp) · [Snow](snow.webp) · [Volcanic](volcanic.webp) · [Urban](urban.webp) · [Sea](sea.webp) · [Tropical](tropical.webp) · [Temple](temple.webp) |
| Debug playtests | [Compact board](compact.webp) · [Floor vortex board](large-map.webp) · [Upright portal board](upright-portals.webp) |

At 1× the key body is 36 pixels wide on a 62-pixel tile. Compare the 85-pixel
head and the ice gate across roughly three tile widths in Portal Crossing.
The ground shadow is painted below the key. The transparent opening in
the bow picks up the color of the surface behind it.

The [registered paint cutout](key-paint.png) supplies the floor pickup and
all sixteen carry poses. The carry bake hides the entire bow inside Charlie’s
mouth and shows the blade beyond the jaw. Straight up and down use the
edge-on blade. The old preview came from the door sprite bake. Refresh the
key preview from the live Portal Crossing and The Key scenes so its
surroundings match the current game. Review a pickup beside the terrain,
then carry it through left and right turns and into the lock. Check the
Debug **Key carried** preview as well.
[Live floor and carry preview](carry-review.png) · [Sprite bake](../../../../tools/art_pipeline/prepare_sluice_key_exit.py)
