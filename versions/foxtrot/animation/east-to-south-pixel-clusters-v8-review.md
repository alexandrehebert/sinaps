# Redrawn eye, scale and scarf clusters

The Sea of Stars reference pairs clear silhouettes with compact highlights
and broad planes of shadow. Charlie's eye redraw uses a palette of five
swatches, with separate shapes for profile and two-eye views. The back uses
a repeating strip drawn 40 pixels wide, with a broad green ramp, gold
scale clusters and smaller offset markings. The saffron wrap and knot
use a stepped ramp, with a broad diagonal fold on the scarf flap.

- [East, south and west at matched scale](../art/review/sluice-b-pixel-clusters-v8/pose-comparison.png)
- [Both turns before and after at 60 fps](../art/review/sluice-b-pixel-clusters-v8/motion-before-after-60fps.mp4)

New color clusters are drawn on the half-resolution grid and written into
the registered textures. The masks, cloth occlusion, head size, and
shared south-facing cel match across the turn strips. The body retains
its UV mapping, mesh and belly stripe. The [preparation script](../tools/art_pipeline/prepare_sluice_pixel_clusters.py)
regenerates the revised artwork from Foxtrot's original assets and pose
landmarks.

Godot's 313 matched playback samples and 24 key samples retain their
timing, head socket, gaze and cel selection. All 15 Foxtrot animation
tests passed. The [previous half-resolution artwork](../archive/turn_studies/sluice_twelve_pose_turns_chin_rim_v7.tscn)
is available as a separate scene.
