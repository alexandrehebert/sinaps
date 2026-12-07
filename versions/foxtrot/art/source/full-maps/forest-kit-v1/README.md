# Forest kit v1

The Forest kit fixes the 62 px cell pitch and reuses approved Forest paint.
The [kit manifest](kit.json) lists the floor and woodland materials and
the native cutouts for oak roots, canopy, fern, mossy boulders, and small
ground cover. The cutouts use the existing Forest assets and the First
Bites ground painting. The shared Forest biome resource supplies the
gate frames and gameplay materials.

[The Key layout](the-key.json) assembles the kit around an existing route.
It defines the earth edge, ordered plant and rock placements in board
pixels, and the snake, key, and exit cells. The
[populated proof](the-key-populated.webp) shows the assembled map at native
size. The playable scene loads the baked ground and places the shared
Forest gate and key through its existing game logic. The
[earlier populated painting](../forest-campaign-painted-v1/the-key-populated.png)
and its prompt are preserved. The oak and crown shapes use the approved
Portal Crossing painting, uniformly registered at its existing 0.735×
scale. Floor and fern paint come from First Bites. The kit keeps their
native texel sizes after registration.

Run `python3 versions/foxtrot/tools/art_pipeline/prepare_forest_kit.py`
with Pillow and NumPy to regenerate the populated proof and runtime ground.
Pass a layout name from this folder to compose a different map. The
layout controls the floor regions and placements; the kit controls texture,
silhouette, anchor, and scale.
The map registration check reconstructs both from the registered kit and
compares their pixels. Each placement can translate or reflect an approved
piece. It keeps the same native scale and silhouette. Larger woods or
clearings come from different layouts and combinations of pieces.
