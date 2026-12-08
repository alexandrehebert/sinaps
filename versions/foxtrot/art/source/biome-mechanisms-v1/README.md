# Expansion doors and portals

Each source sheet contains an exit monument, upright portal housing, and
floor vortex rim. The subjects are Urban brick and copper, Sea timber and
rope, Tropical basalt and vines, and Temple limestone and jade. The exact
ImageGen prompts sit beside their sheets.

Bake the assets from the repository root with Pillow 10.1 or newer and the
Foxtrot Godot launcher. The first command registers the painted silhouettes.
The second fits the v2 aperture, paints the shutter cels, and builds the door
crest and shadow masks.

```sh
python3 versions/foxtrot/tools/art_pipeline/prepare_sluice_biome_mechanisms.py
versions/foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/art_pipeline/prepare_sluice_biomes.gd -- --expansion
```

The runtime uses the existing light cores, closure animations, and shadow
tint. Inspect the blue and amber versions, closed and opening shutters, and
the amber portal at the start and end of its closure in **Debug → Biome court**.
