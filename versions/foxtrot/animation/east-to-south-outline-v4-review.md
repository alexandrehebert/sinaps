# Heavier outline at native scale

This revision adds one dark pixel outside each held head drawing and gives
the body a two-pixel dark rim inside its mesh. The head proof compares every
one of the 24 registered cels to v3. Each silhouette grows by one pixel on
each side, and all previously visible pixels match. The head still uses seven held poses per turn, while the head and body
follow the same travel timing.

- [Native side-by-side at 60 fps](../art/review/animation-factory-east-to-south-outline-v4/motion-before-after-60fps.mp4)
- [Matched close-ups](../art/review/animation-factory-east-to-south-outline-v4/motion-focused-frames.png)
- [Outline check](../art/review/animation-factory-east-to-south-outline-v4/outline-check.json)
- [Native validation](../art/review/animation-factory-east-to-south-outline-v4/validation.json)

The v3 outline is on the left. The heavier outline is on the right. The
[previous seven-pose scene](../archive/turn_studies/sluice_twelve_pose_turns_ink_v3.tscn) and the
[five-pose trial](../archive/turn_studies/sluice_five_held_poses_review.tscn) retain the v3 art
for comparison. The [v4 manifest](east-to-south-outline-v4.json) records the
registration recipe. Artistic approval is pending.

## Pixel scale reference

Valere and Zale's published running GIFs repeat each drawn pixel in an exact
3 × 3 block. Counting the visible figure in each of their six drawings gives
38–41 and 46–51 draw pixels of height, respectively. The sampled Foxtrot
pre-stroke head and scarf drawings at the east, diagonal and west views
are 72–76 native pixels tall. The screenshot alone combines character detail,
lighting and display scale. The GIF measurement applies to the published
examples. [Official Sea of Stars character animations](https://seaofstarsgame.co/)
