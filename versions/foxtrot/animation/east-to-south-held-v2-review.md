# Held head cels on the Foxtrot two-turn route

This revision advances the body and head socket every
rendered frame and switches the head between authored drawings. The
earlier [morphed scene](../archive/turn_studies/sluice_twelve_pose_turns_morphed_v1.tscn) is playable
for comparison.

- [Native before-and-after at 60 fps](../art/review/animation-factory-east-to-south-held-v2/motion-before-after-60fps.mp4)
- [Native before-and-after at quarter speed](../art/review/animation-factory-east-to-south-held-v2/motion-before-after-quarter-speed.mp4)
- [Focused frames](../art/review/animation-factory-east-to-south-held-v2/motion-focused-frames.png)
- [Clean held-cel playback](../art/review/animation-factory-east-to-south-held-v2/native-clean-60fps.mp4)
- [Validation and cel holds](../art/review/animation-factory-east-to-south-held-v2/validation.json)

## West exit

The earlier review flagged a 2.82 px backward change in the nose-to-crown
projection between poses 11 and 12. The source drawings confirm that pose 11
extends beyond the exact west profile. In the previous native footage,
frames 200–205 (3.333–3.417 s) show the muzzle retracting and the eye and jaw
softening in generated intermediate cels. The selected socket stays on the
same route.

The held revision plays pose 10 through frame 199 and switches directly to the
original pose 12 at frame 200 (3.333 s). The last active nose projections are
30.15 and 32.26 px, respectively. The complete authored set, including pose
11, remains visible in the [source sheet](../art/review/animation-factory-east-to-south-held-v2/corner-02-clean.png).
The [west Godot pairs](../art/review/animation-factory-east-to-south-held-v2/corner-02-godot-pairs.png)
mark the omitted drawing and show the cel selected at that intended gaze.

## Cadence and translation

The dock run in the official Sea of Stars gameplay reel, around 2.05–2.38 s,
visibly holds drawings for several video frames as the scenery moves
relative to the characters. Foxtrot uses that same visual distinction
between cel changes and translation. The reference gives an observed
cadence in the published clip. [Official Sea of Stars gameplay reel](https://seaofstarsgame.co/wp-content/uploads/2026/02/sos-mobile-reel.mp4)

The paired native captures measured the same socket coordinates at all 313
timestamps. The held atlases pass a pixel comparison against the registered
art and both generate zero intermediate cels. During the turns the head
silhouette changes at cel boundaries, with small whole-pixel movement as
the socket travels. The eye and jaw stay clean in the matching comparison
frames. A faster east muzzle tuck, the change in paint into the exact south
endpoint, and the west knot's abrupt occlusion are visible authored changes
to consider during artistic review.

The [manifest](east-to-south-held-v2.json) records the active sequence.
Artistic approval is pending.
