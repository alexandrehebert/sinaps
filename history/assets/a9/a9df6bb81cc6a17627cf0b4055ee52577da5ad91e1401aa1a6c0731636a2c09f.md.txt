# Four painted directions

This study addresses the neck pitch and scale-size mismatch seen in the earlier East strip. It takes anatomy from the original play panel. North shows crown and back. South uses a frontal face. East and West each have their own painted side profile. The native preview shows all four silhouettes at 48 px per cell, with separate anchors. [All four views](engine/directions-four-v1.png) · [Anchor grid](engine/directions-four-grid-v1.png) · [Comparison at the same scale](audit/comparison-head-detail-v2.png)

The body is approximately 30 px thick in this review. A shorter neck and smaller scale rhythm bring it closer to the first image. The drawings are assembled pose studies. Directional transitions and finished rig layers remain future work. [Source sheets and prompts](../../source/round-13-directional/charlie/) · [Export manifest](../../exports/directional-charlie-v1/manifest.json) · [Executed check](../../exports/engine-validation/test_directional_review.txt)

From the repository root:

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon presentation/directional_review.tscn
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_directional_review.gd --audio-driver Dummy
```
