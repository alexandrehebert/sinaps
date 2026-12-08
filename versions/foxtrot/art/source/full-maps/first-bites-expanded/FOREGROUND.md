# First Bites foliage depth

A terrain registration moved the west fern and changed parts of the clearing's
edge. The foliage frames and the separately positioned foreground mask still
described the previous painting. Charlie rendered over the visible fern, and the
old mask could cut his outline over open ground.

Author the foreground in the [populated map](uniform-registration/foreground-depth-review.webp).
Keep the registered terrain RGB and binary foreground depth together in
[`forest-ground-depth.png`](uniform-registration/forest-ground-depth.png).
An alpha of 255 marks raised foliage that covers Charlie. Preserve RGB in pixels
with zero alpha so those pixels still supply ground paint. The
[first mask](foreground-cover.png) and [re-registered mask](uniform-registration/foreground-cover.png)
record the earlier depth passes.

The [clearing baker](../../../../tools/art_pipeline/prepare_first_bites_expanded.py)
checks the registered RGB against the annotated pixels and their four-pixel
margin. If that paint changes, update the RGB and alpha together in the source
before baking. Changes outside the margin can use the existing depth annotation.
Run the clearing bake to write the terrain, foliage textures, and foliage scene
together, then check the shipped files against the source.

```sh
python3 versions/foxtrot/tools/art_pipeline/prepare_first_bites_expanded.py
python3 versions/foxtrot/tools/art_pipeline/check_map_registration.py
```

The floor reads the ground texture's RGB. Charlie's shaders use its alpha for
still foliage. The baked sprite positions use painting coordinates and share
the floor's origin at runtime. Each moving understory pixel stores replacement
paint and the depth of the same sampled point. The active sprite frame supplies the atlas
coordinates used by Charlie's shaders. Leaf tips can expose ground as they sway,
and their coverage moves with that same frame.

The map registration check compares the shipped terrain, animation frames, and
sprite positions with a fresh bake. The [rendered regression](../../../../tests/check_first_bites_foliage.tscn)
checks that Charlie remains visible over clear ground and that the west fern and
south leaves cover him as he passes. See the [verification guide](../../../../VERIFICATION.md)
for the renderer and launch command.
