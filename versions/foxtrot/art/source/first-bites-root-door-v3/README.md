# Recessed forest double doors

ImageGen edited the [complete open forest map](forest-edit-reference.png) to
paint the [closed leaves](forest-closed-generated.png) under the existing root
arch. The [half-open edit](forest-half-open-generated.png) established the
receding edges and split down the center. The [closed edit prompt](forest-closed.prompt.txt)
and [half-open edit prompt](forest-half-open.prompt.txt) preserve both requests.

The [registered closed map](../full-maps/forest-recessed-closed.png) uses the
paint from inside the opening. The [registered swing pose](../full-maps/forest-recessed-half-open.png)
and [Forest Court capture](../full-maps/forest-court-recessed-half-open.webp)
show the quieter wood against the original arch and floor. Each leaf uses the
closed paint throughout the swing so plank grain and hardware stay attached.
The keyway shares the existing lock position in the court. The forest opening
uses a low glow and less dust to match the shaded doorway.

Run these commands from the repository root to rebuild the door layers.

```sh
python3 versions/foxtrot/tools/art_pipeline/prepare_biome_map_doors.py --biome forest --bake-only
versions/foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/art_pipeline/prepare_sluice_biomes.gd -- --map-doors --forest
python3 versions/foxtrot/tools/art_pipeline/prepare_biome_map_doors.py --biome forest --check
```
