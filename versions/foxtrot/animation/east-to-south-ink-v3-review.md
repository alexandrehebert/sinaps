# Head outline and held-pose cadence

The intermediate head drawings had lighter ink around the crown than the
endpoint drawings. In the previous strip, the first opaque pixel averaged
about 25 on the 0–255 luminance scale across the crown of east pose 09.
The approved south endpoint was about 5. The lighter ink made the edge
look thinner on the intermediate drawing even though Godot held exact
sprite pixels.

The registration pass darkens bright pixels along the existing outer edge
of the interior drawings. East pose 09 now averages about 19.5 at the
crown. All 24 alpha masks match the previous revision, and all four
endpoint cels remain pixel-identical. The factory can apply the same
pass to future strips with `interior_edge_luma_cap`.
[Same-pose outline comparisons](../art/review/animation-factory-east-to-south-ink-v3/outline-same-cels.png) ·
[Alpha and endpoint check](../art/review/animation-factory-east-to-south-ink-v3/outline-check.json)

This revision uses seven drawings for each 90° turn. East → south uses
1, 3, 5, 7, 9, 11 and 12. South → west uses 1, 3, 5, 7, 8, 9 and 12.
During each hold the snake keeps moving, so the trajectory reads as a glide
and the head changes angle on the drawing switches. The traversal
sequence around 1:13 in the linked review shows the same visual
relationship between movement and pose changes.
[Sea of Stars review footage](https://www.youtube.com/watch?v=0tVb_vLqWic&t=73s)

- [Native before-and-after at 60 fps](../art/review/animation-factory-east-to-south-ink-v3/motion-before-after-60fps.mp4)
- [Native before-and-after at quarter speed](../art/review/animation-factory-east-to-south-ink-v3/motion-before-after-quarter-speed.mp4)
- [Clean seven-pose playback](../art/review/animation-factory-east-to-south-ink-v3/native-clean-60fps.mp4)
- [Native validation and cel holds](../art/review/animation-factory-east-to-south-ink-v3/validation.json)

The [held v2 scene](../archive/turn_studies/sluice_twelve_pose_turns_held_v2.tscn) remains available
for direct comparison. The [v3 manifest](east-to-south-ink-v3.json) records
the outline treatment and active cels. Artistic approval is pending.
