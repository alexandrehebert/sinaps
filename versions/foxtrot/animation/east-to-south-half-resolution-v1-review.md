# Half-resolution snake on the Sluice B route

The Foxtrot F5 scene starts with Charlie rendered into a transparent
248 × 248 layer, then displayed at 2× with nearest-neighbor sampling. The
head and scarf occupy 36–38 raster rows in most held drawings and 41 in
the shared south-facing drawing, before the outline. Board, guides and
contact shadow keep their existing resolution. Press **P** to switch
pixel scale during playback or while paused.

The held drawings and the continuous glide follow the direction discussed
in the earlier review. The trial reuses the original paint. The coarser
grid groups the eyes, gold markings and scarf folds into larger clusters,
and the shared outline becomes heavier at the same display size. Review
the west-facing mouth and the longer outline steps during the bank into
west. [Sea of Stars character and traversal reference](https://seaofstarsgame.co/)

- [Full resolution and half resolution at 60 fps](../art/review/sluice-b-half-resolution-v1/motion-before-after-60fps.mp4)
- [Quarter-speed comparison](../art/review/sluice-b-half-resolution-v1/motion-before-after-quarter-speed.mp4)
- [Four matched close-ups](../art/review/sluice-b-half-resolution-v1/motion-focused-frames.png)
- [Half-resolution playback with travel and gaze guides](../art/review/sluice-b-half-resolution-v1/native-guided-60fps.mp4)

Godot 4.6.3 rendered 313 frames in each mode at 528 × 568. All 313
playback samples and 24 key samples matched the full-resolution capture
for time, logical socket, gaze and selected cel. A graphical check
confirmed exact 2×2 output blocks for 2,930 opaque snake texels and
verified that switching both ways with **P** kept the same socket and
cel. The Foxtrot animation suite passed all 15 tests.

The [capture binding](east-to-south-half-resolution-v1.json) works with
`tools/capture_animation_factory.gd` for its `plan` and `capture` stages.
The [full-resolution scene](../archive/turn_studies/sluice_twelve_pose_turns_crown_rim_v6.tscn)
is available for direct playback. Artistic approval is pending.
