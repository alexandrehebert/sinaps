# Forest campaign compositions

These native-scale compositions use the established Forest floor, exterior,
root doorway, and vortex artwork. The source is assembled in
[the Forest composition script](../../../../tools/art_pipeline/prepare_forest_campaign.py),
with terrain, thresholds, portals, pickups, and pressure plates at their
gameplay anchors. The script saves the populated designs before exporting the
clean terrain and the raised and pressed pressure-plate atlas. The earlier
[Sandstone, Ice, Lava, and Temple references](../live/README.md) remain indexed.

| Composition | Native live view | Registered landmarks |
| --- | --- | --- |
| [The Key](the-key.webp) | [The Key](../live/forest-the-key.webp) | 255 px visible root frame and 44 px key sprite bounds |
| [Portal Crossing](portal-crossing.webp) | [Portal Crossing](../live/forest-portal-crossing.webp) | 124 px ravine and vortex centers 310 px apart |
| [Vortex Riff](vortex-riff.webp) | [Vortex Riff](../live/forest-vortex-riff.webp) | 248 px ravine and vortex centers 558 px apart |
| [Threefold Gate](threefold-gate.webp) | [Threefold Gate](../live/forest-threefold-gate.webp) | 255 px visible root frame and 88 px native plate cels |

Each canvas uses a 62 × 62 px tile pitch and a ground origin of
`(-192, -216)` in scene coordinates. Runtime uses the same pixel size on
both axes. Charlie’s right-facing head is 85 px across, the crabapple
is about 65 px, and each gate occupies the same approach cell as before.
The pressure-plate cels retain their original footprints and pressed-state
insets. Threefold Gate’s Forest scene lives alongside the earlier Temple
scene, so an earlier terrain bake can still rebuild that variant.

Rebuild with Pillow and NumPy using
`python3 versions/foxtrot/tools/art_pipeline/prepare_forest_campaign.py`.
The map registration check compares the resulting populated designs and
runtime layers pixel for pixel.
