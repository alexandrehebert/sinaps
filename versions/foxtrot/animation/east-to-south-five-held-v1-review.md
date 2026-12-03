# Five held poses versus seven

The [trial scene](../archive/turn_studies/sluice_five_held_poses_review.tscn) uses the same re-inked
drawings, socket placement, body path, camera, and playback timing as the
[seven-pose v3 scene](../archive/turn_studies/sluice_twelve_pose_turns_ink_v3.tscn). Both versions hold the head drawings as the snake travels.

| Turn | Seven-pose default | Five-pose trial |
| --- | --- | --- |
| East to south | 1, 3, 5, 7, 9, 11, 12 | 1, 5, 7, 9, 12 |
| South to west | 1, 3, 5, 7, 8, 9, 12 | 1, 3, 7, 8, 12 |

The five-pose sets use subsets of the seven-pose sets and preserve all
endpoints. The east selection keeps the diagonal, near-front and frontal
drawings. The west selection keeps two distinct intermediate profiles before
the final west view.

- [Side-by-side at 60 fps](../art/review/animation-factory-east-to-south-five-held-v1/motion-before-after-60fps.mp4)
- [Side-by-side at quarter speed](../art/review/animation-factory-east-to-south-five-held-v1/motion-before-after-quarter-speed.mp4)
- [Matched close-ups](../art/review/animation-factory-east-to-south-five-held-v1/motion-focused-frames.png)
- [Native sprite cadence and validation](../art/review/animation-factory-east-to-south-five-held-v1/validation.json)

Seven poses are on the left. Five are on the right. The
[trial manifest](east-to-south-five-held-v1.json) binds the scene and the
active drawings for repeat capture. Artistic approval is pending.

The two native captures agree exactly on head socket position at all 313
timestamps. The factory flagged one larger change in the drawing at frame
38 (0.633 s). The east crown moves 11.9 px between the opening drawing and
pose 5. The seven-pose east turn peaks at 7.8 px. For the west turn, the
five- and seven-pose peaks are 6.6 and 5.5 px, respectively. These crown
measurements include travel and changes in the drawn head silhouette.
