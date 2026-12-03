# Charlie head-only turnaround v7

[Paired native replay](head-only-turns-v7.mp4) · [32 isolated heads](head-directions-v7.png) · [With bandana](directions-bandana-v7.png) · [Without bandana](directions-bare-v7.png) · [Clockwise turns](route-0-turns-v7.png) · [Counterclockwise turns](route-1-turns-v7.png) · [Native readback](native-checks-v7.json)

The East sprite uses the approved 64 × 43 px skull and jaw pixels at 1× in the arena. The other 31 poses are separately drawn, sized against that reference, and registered to a posterior socket and a muzzle point. The turnaround includes 24 base directions at 15° spacing and eight extra paintings around the frontal and rear views. Pose order follows the eye visibility and snout direction in the delivered drawings.

Only the continuous body ribbon draws the neck. The ribbon follows the corner and continues under the skull. The collar sits 43 px behind the head pivot, 5 px closer than in v6. Both cloth tips are pinned at shared collar vertices.

The replay shows the snake dressed on the left and bare on the right, with clockwise turns followed by counterclockwise turns. Native readback passed at all 32 authored angles and 64 sampled turn poses. The new views and jaw inserts are pending visual approval. The progressive prey approach and pounce are a later pass.

## Sources and reproduction

[Base turnaround](../../source/round-26-snake-heads/turnaround-24-v1.png) · [Extra occlusion poses](../../source/round-26-snake-heads/occlusion-8-v1.png) · [Exact base prompt](../../source/round-26-snake-heads/turnaround-24-v1.prompt.txt) · [Exact extra prompt](../../source/round-26-snake-heads/occlusion-8-v1.prompt.txt)

The base turnaround uses the [old sprite reference sheet](../../source/round-26-snake-heads/turnaround-reference.png). The supplementary sheet uses the base turnaround as its reference. The packer keeps the approved East jaw insert, derives the other open jaws from the visible cream rim, and retains a closed silhouette for occluded jaws.

```sh
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --script res://tools/pack_snake_head_only.gd
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_snake_head_only.gd --audio-driver Dummy -- --record
```

Use the outside-sandbox launcher on macOS for the native capture.
