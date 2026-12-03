# Coordinated Charlie study

Round 12 starts from a dressed master with the head, neck, collar, knot, loose ends, body and tail painted together. Every texture cut shares the master’s scale and coordinates. Neck and clothing layers deform together through corners, while the face stays rigid. The collar follows the neck anchor. Loose ends sway around their marked attachment below the knot. The body and tail share texture phase, width and tangency at the join. [Master, prompts and exports](charlie/README.md) · [Coordination contract](../../../COORDINATION.md)

| Evidence | Capture |
| --- | --- |
| Native animation | [12-second video](engine/coordination-v2.mp4) · [Playback metadata](engine/coordination-v2.json) · [Decoded frame](engine/coordination-v2.proof.png) |
| Contact and turn | [Approach](engine/coordination-start-v2.png) · [Food contact](engine/coordination-contact-v2.png) · [Mid-turn with guides](engine/coordination-midturn-guides-v2.png) |
| Digestion | [Body bulge](engine/coordination-digestion-v2.png) · [Tail handoff](engine/coordination-tail-v2.png) |

The Godot demo runs a preset route. Contact removes the berry and triggers a single moving bulge. Pause freezes movement, attachments and digestion. The [head rig checks](../../exports/engine-validation/test_coordinated_head.txt) and [coordination checks](../../exports/engine-validation/test_coordination.txt) cover recomposition, both cuts, timing, pause and several frame rates. The center of the neck measured up to 10.099 px from the rail in the recorded checks. Full neck envelope, gameplay collisions, open-jaw art and the completed directional animation set remain open.

From the repository root:

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon --resolution 720x1080 presentation/coordination_scene.tscn
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_coordination.gd --audio-driver Dummy
versions/epsilon/tools/record_coordination.sh v3
```

Space pauses the study. G shows guides and R restarts it. Video capture on macOS uses a native window and Swift/AVFoundation. The committed v2 video contains 360 frames at 30 fps.
