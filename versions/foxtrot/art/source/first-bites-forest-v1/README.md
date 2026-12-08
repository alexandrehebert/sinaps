# First Bites forest

The playable rectangle is 9 × 8 cells at 62 native pixels per cell. The centered north exit and three fruit positions come from the gameplay session. The [layout guide](forest-layout-guide.png) shows the grid and door registration over the [approved painting](forest.png). The [retouch](forest-retouch.png) clears raised rocks from the playable floor and keeps the north approach open.

The [level scene](../../../game/sluice/play/sluice_first_bites.tscn) registers the ground painting to the board origin. The [scenery scene](../../../game/sluice/art/biomes/forest-first-bites-scenery.tscn) places reusable moss rocks and foliage around the grid. Keep their silhouettes outside the playable rectangle and leave the door approach open. Charlie, the gate, food, and their shadows are drawn by the game.

From the repository root, rebuild and check the textures with Pillow installed.

```sh
python3 versions/foxtrot/tools/art_pipeline/prepare_first_bites_forest.py
python3 versions/foxtrot/tools/art_pipeline/check_sluice_pixel_art.py
```

The source images and prompts record the ImageGen passes. The bake keeps the artwork on the game's 2 × 2 terrain pixel grid.

The current breeze composition includes the [closed root gate](../full-maps/forest-soft-wind-closed.png)
and the [open root gate](../full-maps/forest-soft-wind-open.png). The
[leaf and fog bake](../../../tools/art_pipeline/prepare_first_bites_breeze.py)
cuts four broadleaf silhouettes and retains the soil beneath them. Their tips
sway around fixed stem sockets. Layered fog pools at the roots and along the
rim, with a lower ribbon that crosses Charlie's tail and thins near his head.
The [first ambience study](forest-ambience.png) preserves the earlier fern and
mist treatment.
