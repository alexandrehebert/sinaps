# Original half-resolution Sluice B sprite art

The drawing starts from a blank 72 × 76 cel. Five authored views define
the head, muzzle and scarf forms. Each registered pose places its own
eyes, nostrils and visible knot. The front view uses the same painted
cel through the turn handoff. The body uses a new 40 × 15 repeat with
overlapping scale plates, alternating golden marks and cream scutes.
The Sea of Stars screenshot informed the cooler shadows, stepped warm
highlights and shape of the larger color clusters.

- [East, south and west at matched camera scale](../art/review/sluice-b-original-pixels-v9/pose-comparison.png)
- [Before and after in motion at 60 fps](../art/review/sluice-b-original-pixels-v9/motion-before-after-60fps.mp4)

The [sprite drawing source](../tools/art_pipeline/paint_sluice_original_pixels.py)
contains the paths, palette and pose placements. The displayed scale
stays at 2× and the redrawn contours differ between the two versions.
Godot uses the same body mesh, sliding path and seven held drawings
per turn. All 313 sampled frames and 24 keys match the earlier replay
for timing, logical socket, gaze, and pose selection. All 15 Foxtrot
animation tests passed.

The [earlier pixel-cluster study](../archive/turn_studies/sluice_twelve_pose_turns_pixel_clusters_v8.tscn)
is available for direct playback. Artistic approval is pending.
