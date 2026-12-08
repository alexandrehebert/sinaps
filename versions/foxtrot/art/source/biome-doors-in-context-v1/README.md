# Six biome doors designed in context

The [full-map artwork index](../full-maps/README.md) links the registered maps. This folder preserves each original layout reference, the generated full painting with its door, the terrain retouch beneath the door, and the exact prompts.

The Forest and Volcanic paintings run in First Bites and Vortex Riff. The Urban, Sea, Tropical, and Temple paintings run in their Biome Court variants. Registration fits every opening to the shared gameplay threshold and aligns the surrounding paving to the footing. The shutters, portals, pickups, and Charlie remain live gameplay layers. The volcanic terrain keeps the original footprint of its animated lava control map.

The furnace gate's crown used the default glow coordinates, which put the
light above its painted diamond. The volcanic registration now traces the
diamond in the fitted frame shared by Vortex Riff and Volcanic Court. Compare
the lit crown with the closed frame at 1×, and run the map-art check to verify
the baked glow against the registered shape.

```sh
python3 versions/foxtrot/tools/art_pipeline/prepare_biome_map_doors.py --bake-only
versions/foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/art_pipeline/prepare_sluice_biomes.gd -- --map-doors
python3 versions/foxtrot/tools/art_pipeline/prepare_biome_map_doors.py --check
python3 versions/foxtrot/tools/art_pipeline/check_sluice_pixel_art.py
```
