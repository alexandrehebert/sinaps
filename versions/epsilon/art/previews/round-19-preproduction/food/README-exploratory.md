# Exploratory biome food finish v1

Forty stationary food sprites carry the Twilight Forest food conventions into the five exploratory biomes. This is a review library: each item has a 56 × 56 transparent frame, a 49 px longest painted axis, a measured main-volume rectangle and a pivot at that rectangle's center. One item still occupies one logical 48 px cell and uses `standard_growth`.

The built-in `image_gen` tool repainted each earlier species sheet using the approved forest food master as its finish reference. The new sheets retain the existing catalogue order and palette while using larger pixel clusters, short warm highlights and a modulated plum edge. The coordinator added separate shadow PNGs from the approved forest recipe after packing; final biome lighting is pending. Earlier sources and atlas exports remain intact.

| Biome | Review | Original generated master and exact prompt | Packed exports |
| --- | --- | --- | --- |
| Marsh | [Measured sheet](marsh-v1.png) | [Master](../../../source/round-19-preproduction/marsh/source-v1.png) · [Prompt](../../../source/round-19-preproduction/marsh/prompt-v1.txt) | [Atlas metadata](../../../exports/food-production-v1/marsh/food-atlas.json) |
| Crystal Cave | [Measured sheet](crystal_cave-v1.png) | [Master](../../../source/round-19-preproduction/crystal_cave/source-v1.png) · [Prompt](../../../source/round-19-preproduction/crystal_cave/prompt-v1.txt) | [Atlas metadata](../../../exports/food-production-v1/crystal_cave/food-atlas.json) |
| Volcano | [Measured sheet](volcano-v1.png) | [Master](../../../source/round-19-preproduction/volcano/source-v1.png) · [Prompt](../../../source/round-19-preproduction/volcano/prompt-v1.txt) | [Atlas metadata](../../../exports/food-production-v1/volcano/food-atlas.json) |
| Sunken Ruins | [Measured sheet](sunken_ruins-v1.png) | [Master](../../../source/round-19-preproduction/sunken_ruins/source-v1.png) · [Prompt](../../../source/round-19-preproduction/sunken_ruins/prompt-v1.txt) | [Atlas metadata](../../../exports/food-production-v1/sunken_ruins/food-atlas.json) |
| Tropical | [Measured sheet](tropical-v1.png) | [Master](../../../source/round-19-preproduction/tropical/source-v1.png) · [Prompt](../../../source/round-19-preproduction/tropical/prompt-v1.txt) | [Atlas metadata](../../../exports/food-production-v1/tropical/food-atlas.json) |

The source folders contain `layout-v1.json` with the final top-left canvas coordinates of each main-volume rectangle. Rectangles were inspected against the enlarged export sheets. Leaves, antennae, protruding legs, tails, outlines and shadows are excluded; the primary shell, fruit or body supplies the pivot. A dragonfly's abdomen is part of its body, while its wings do not set the pivot. Moth wings are the broad primary volume. These measurements are review candidates and can be revised in a new version after a floor comparison.

## Rebuild and actual checks

From `versions/epsilon/`, each command was run after the body measurements were supplied:

```sh
swift -module-cache-path /tmp/sinaps-food-exploratory tools/pack_food_production.swift marsh
swift -module-cache-path /tmp/sinaps-food-exploratory tools/pack_food_production.swift crystal_cave
swift -module-cache-path /tmp/sinaps-food-exploratory tools/pack_food_production.swift volcano
swift -module-cache-path /tmp/sinaps-food-exploratory tools/pack_food_production.swift sunken_ruins
swift -module-cache-path /tmp/sinaps-food-exploratory tools/pack_food_production.swift tropical
```

All five exporters reported eight frames with eight reviewed body rectangles. Additional Python standard-library checks decoded the exported RGBA PNG data and verified binary alpha, transparent borders and matching painted bounds for all forty sprites. The per-biome `png-checks-v1.json` records these results. Metadata checks verified the eight IDs, 56 px frames, 49 px silhouette, 224 × 112 atlas dimensions and the body-center anchor arithmetic. Every master and final measured preview was visually inspected for subject order, upright orientation, clipping and species readability.

Artistic approval, idle animation, bite frames and review on each biome's finished floor with lighting and all bandanas are pending. These images do not establish gameplay integration or phone validation. Native integration evidence is recorded by the coordinator in the round's main review.
