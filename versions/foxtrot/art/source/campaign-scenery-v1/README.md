# Authored Foxtrot campaign terrain

The layout guides record the layout from `sluice_session.gd` at 62 native pixels per cell. The ImageGen source paintings follow those guides and use the current biome sprites as material references. Each level places its ground painting relative to the board origin and instances a scenery scene assembled from reusable crops of its biome’s exterior tile. Prop silhouettes sit beyond the play area. The gate, key, arrows, vortexes, and Charlie draw in the game.

| Level | Layout and artwork |
| --- | --- |
| The Key | [Layout](desert-layout.png) · [Ground](desert.png) · [Scenery placement](../../../game/sluice/art/biomes/desert-campaign-scenery.tscn). Worn sandstone pavers frame the north exit and low rubble and scrub mark the perimeter of the 9 × 8 court. |
| Portal Crossing | [Layout](snow-layout.png) · [Ground](snow.png) · [Scenery placement](../../../game/sluice/art/biomes/snow-campaign-scenery.tscn). The ice banks register to the two-column gap. The east shelf has room for the amber vortex, key, and north exit. |
| Vortex Riff | [Layout](volcanic-layout.png) · [Ground atlas](volcanic.png) · [Scenery placement](../../../game/sluice/art/biomes/volcanic-campaign-scenery.tscn). The two atlas panels join in the lava at the center of the 36 × 7 scrolling corridor. The arrow route runs from the west approach to the east key and gate. |

Run from the repository root with Pillow installed.

```sh
python3 versions/foxtrot/tools/art_pipeline/prepare_campaign_scenery.py
python3 versions/foxtrot/tools/art_pipeline/check_sluice_pixel_art.py
```

The bake keeps all ground and scenery on the 2 × 2 native terrain pixel grid. Keep the original PNGs, guides, and corresponding prompt files together when updating the runtime textures.

## Painted doors

The sandstone and ice housings come from the original [desert](desert-concept.png) and [snow](snow-concept.png) full-map compositions. The terrain-only retouches provide the ground behind the separate frames and shutters. The [new shutter faces](../campaign-shutters-v1/) were generated in those same maps. The bake registers that paint to the key socket and fits the shared lift animation to the recess. The current whole-map compositions are kept in the [full-map artwork index](../full-maps/README.md).

The [campaign keyhole artwork](../campaign-keyholes-v1/) supplies the sandstone, ice, and basalt fittings and their warning rims. The desert ground origin maps the reference's paving seam to the existing gate threshold.

```sh
python3 versions/foxtrot/tools/art_pipeline/prepare_campaign_doors.py
versions/foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/art_pipeline/prepare_sluice_biomes.gd -- --campaign-doors
python3 versions/foxtrot/tools/art_pipeline/check_sluice_pixel_art.py
```
