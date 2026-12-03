# Food library

Nine biome sets provide 72 fixed transparent food drawings and their animation briefs. Use the catalogue for identifiers and assignments. Each review board shows exported textures against a calculated 48 px grid. The library uses 48 × 48 px cells, [24,24] anchors and a 28 px centered alpha envelope. The later three foods in the approved Twilight Forest arena have their own bounds and placement rules. [Overview](ensemble-biomes-v2.png) · [Catalogue](../../../data/design/food-catalogue.json) · [Twilight Forest arena recipes](../../source/README.md#food)

| Biome | Current review | Export metadata | Source sheets and prompts |
| --- | --- | --- | --- |
| Clearing | [v1](../round-08-nourriture/clearing-check-v1.png) | [Atlas](../../exports/clearing-food-v1/clearing-food-atlas.json) | [Source](../../source/round-08-nourriture/) |
| Twilight Forest | [v2](twilight_forest/food-check-v2.png) | [Atlas](../../exports/twilight_forest-food-v2/food-atlas.json) | [Source](../../source/round-09-biome-food/twilight_forest/) |
| Desert | [v1](desert/food-check-v1.png) | [Atlas](../../exports/desert-food-v1/food-atlas.json) | [Source](../../source/round-09-biome-food/desert/) |
| Ice | [v2](ice/food-check-v2.png) | [Atlas](../../exports/ice-food-v2/food-atlas.json) | [Source](../../source/round-09-biome-food/ice/) |
| Marsh | [v2](marsh/food-check-v2.png) | [Atlas](../../exports/marsh-food-v2/food-atlas.json) | [Source](../../source/round-09-biome-food/marsh/) |
| Crystal Cave | [v2](crystal_cave/food-check-v2.png) | [Atlas](../../exports/crystal_cave-food-v2/food-atlas.json) | [Source](../../source/round-09-biome-food/crystal_cave/) |
| Volcano | [v2](volcano/food-check-v2.png) | [Atlas](../../exports/volcano-food-v2/food-atlas.json) | [Source](../../source/round-09-biome-food/volcano/) |
| Sunken Ruins | [v2](sunken_ruins/food-check-v2.png) | [Atlas](../../exports/sunken_ruins-food-v2/food-atlas.json) | [Source](../../source/round-09-biome-food/sunken_ruins/) |
| Tropical | [v1](tropical/food-check-v1.png) | [Atlas](../../exports/tropical-food-v1/food-atlas.json) | [Source](../../source/round-09-biome-food/tropical/) |

All ordinary food is designed to grant one point and one body cell. The atlas metadata and alpha bounds were checked, and both Godot review scenes loaded all 72 current drawings and their originals. Broader visual approval, idle animations, production flooring contrast and device testing remain separate. [Swift validation run](../../exports/food-batch-validation.txt) · [Godot load checks](../../exports/engine-validation/test_food_library.txt) · [Original overview](ensemble-biomes-v1.png)

From `versions/epsilon/`:

```sh
swift -module-cache-path /tmp/sinaps-swift-cache tools/validate_food_exports.swift
swift -module-cache-path /tmp/sinaps-swift-cache tools/build_food_overview.swift v2
```
