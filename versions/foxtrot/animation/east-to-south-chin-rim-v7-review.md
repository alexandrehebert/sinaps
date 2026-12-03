# Chin outline in the half-resolution Sluice B replay

The west-facing lower jaw carried a dark painted band inside Godot's
shared silhouette stroke. At frame 312, the flat part of the chin read
as three dark raster pixels. Repainting the exposed edge with a nearby
cream shade makes that span read as two raster pixels, or four display
pixels at 2×. The contour still steps where it curves.

- [West profile at the end of the glide](../art/review/sluice-b-chin-rim-v7/west-chin-before-after.png)
- [Both turns at 60 fps](../art/review/sluice-b-chin-rim-v7/motion-before-after-60fps.mp4)

The [atlas preparation script](../tools/art_pipeline/prepare_sluice_chin_rim.py)
applies the same lower-jaw treatment to both turn strips. Both atlases
retain all 24 alpha masks and the registered south-facing handoff.
The 313 matched Godot samples retain their timing, socket, gaze, and
cel selection. All visible pixel changes in the clean capture are
localized to the lower-jaw region. All 15 Foxtrot animation tests passed.

The [earlier half-resolution scene](../archive/turn_studies/sluice_twelve_pose_turns_half_resolution_v1.tscn)
is available for comparison.
