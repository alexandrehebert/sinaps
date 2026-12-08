# Campaign expansion artwork

The [material and lighting paintings and prompts](material-study/prompts.md) for the first four
expansion maps show connected districts and landscapes with the exits
built into them. The [current placement file](uniform-registration/placement.json) uses one scale and a translation for each full painting. Door surrounds are retouched in the populated painting to align their sills with the northbound exits. The
open-door paintings supply the recess behind each moving shutter and clean
backing under the pickups and whirlpools. The closed paintings supply the
shutter panels and the rest of the scenery, including the gate surrounds.
The [shared campaign art board](../campaign-style-board/README.md) places
these maps alongside the first four opening levels. The bake registers
scenery on 2 × 2 native-pixel blocks and shares an 80- or 88-color terrain
palette between lock states. The longer ramps preserve reflected light,
stone and wood variation, and the color of streams and foliage.

The [flat palette study](pixel-scale/prompts.md), [architectural paintings](world/prompts.md),
[earlier populated paintings](populated/prompts.md), and
[terrain studies](repaint/prompts.md) remain available as source history.

The [layout source](layouts.json) defines walkable cells with `.`, the initial
straight snake from `T` to `S`, the key with `K`, and the northbound exit with
`E`. In Tidebreak, `B` and `A` mark the blue and amber ends of a bidirectional crossing. `#` marks impassable ground or water.

The original terrain paintings are preserved in
[Biome Terrain Expansion](../../biome-terrain-expansion-v1/), the gate paintings
in [Biome Doors in Context](../../biome-doors-in-context-v1/), and the whirlpool
source and prompt in [Biome Vortex Surfaces](../../biome-vortex-surfaces-v1/).
The earlier layouts used these shared terrain sources to establish the routes.

The [current populated and open maps](uniform-registration/) preserve the
proportions of the material paintings. The earlier
[mesh registration points](world/registration.json) remain with those artwork
studies. Use the [native pixel standard](../../../ART-DIRECTION.md#native-pixel-standard)
and run the map bake check after rebaking.

```sh
python3 versions/foxtrot/tools/art_pipeline/prepare_biome_campaign.py --register
python3 versions/foxtrot/tools/art_pipeline/check_map_registration.py
```

Jade Galleries' [foreground review](uniform-registration/jade_galleries-foreground-review.webp)
marks the fixed foreground in teal and the depth-sorted lintel in amber. The
[contours](uniform-registration/jade_galleries-foreground.json) use registered
painting coordinates. The bake copies those pixels from the clean ground at
2 × 2 pixel pitch and places the cropped sprite on the board using the same
origin as the floor. To rebuild this map alone, add
`--scene sluice_jade_galleries` to the bake command above.

At the stairwell, the west and east lanes run along columns 2 and 6
(zero-based). Their gameplay centerlines land at x = 299 and x = 547 on the
registered composition. The pillar bases sit between those centerlines. The
columns can overlap Charlie's silhouette while he moves along the adjacent
paving, so the vertical faces stay with the base painting. The lintel has its
own layer and a depth threshold at board y = 372, the north edge of the blocked
stairwell cells. The bake copies its original contour and pixels at 1×.
