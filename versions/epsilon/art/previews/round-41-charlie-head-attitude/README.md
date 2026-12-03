# Charlie head attitude studies v1

[Labeled comparison](comparison-v2.png) · [A: restrained wedge](../../sources/charlie-head-attitude-v1/attempt-a-v1.png) · [B: mischievous brow](../../sources/charlie-head-attitude-v1/attempt-b-v1.png) · [C: firmer muzzle](../../sources/charlie-head-attitude-v1/attempt-c-v1.png)

Alexandre found the horizontal/rising head in the first 2D prototype too round and requested several attempts that feel more aggressive while staying cute. These three concept sheets explore that balance before changing the assembled animation. No runtime sprite, animation, approved source painting or previous capture is replaced. No bandana is drawn.

## Directions

| Attempt | Intended change | Review reading |
| --- | --- | --- |
| A | Restrained return to the original wedge, lower crown, small natural brow ridge, blunt rounded muzzle and large amber eye. | Closest to the familiar silhouette; the change is deliberately mild and can still read rounded. |
| B | Stronger cheek and sloping brow, slight confident squint and restrained mouth corner. | More cheeky/self-assured, though the cheek volume can retain the roundness Alexandre disliked. |
| C | Firmer, slightly longer muzzle, flatter upper plane, defined jaw corner and soft brow overhang. | The clearest silhouette experiment. The large warm eye retains friendliness. Preferred direction for further review, not an approved replacement. |

The attitude comes from the crown, brow and muzzle rather than fangs, spikes or an angry narrow eye. Each sheet requests the same four views: East profile, about 35° and 70° toward North, and the rear North view. These angles are prompt targets, not measured camera headings. The rising drawings still need camera/perspective calibration; they cannot be dropped into the current turn as registered frames.

The side-facing view keeps one amber eye clearly visible, the later rising view reduces its visible area behind the brow, and the final rear view shows no profile eye. All rear necks show the green back without a cream stripe. These static drawings do not establish a smooth occlusion animation. Crown patterns and apparent volumes differ between views and need correction in any production master.

Independent review favors C's silhouette and B's friendlier expression. It also identifies limits: the rising views resemble an upward pitch more than a calibrated turn away from the fixed camera, C retains more amber in its requested 70° view, and the generated pixel clusters are coarser than the original. Do not interpret the target-angle labels as verified perspective or take these sheets as final pixel cleanup.

## Reference and generation

The [source folder](../../sources/charlie-head-attitude-v1/) preserves all original outputs and exact prompts. Three built-in ImageGen calls produced the A/B/C sheets separately, each 2172 × 724, on an opaque plum preview background. No API/CLI fallback was used.

Each call uses the same three inputs in order:

1. [Original head crop](../../sources/charlie-head-attitude-v1/original-head-reference-v1.png): the approved 64 × 43 head from `snake-rig-v7/e-closed.png`, enlarged 8× with nearest sampling. This defines identity, palette and pixel treatment.
2. [Original portrait crop](../../sources/charlie-head-attitude-v1/portrait-head-reference-v1.png): a read-only crop from the first Epsilon board. Its wedge and brow inform anatomy, not its smoother painting style.
3. [Current prototype crop](../../sources/charlie-head-attitude-v1/current-head-reference-v1.png): the overly round head from assembled v3, enlarged 5× with nearest sampling, used to identify the shape being revised.

The reference helper only crops and enlarges existing images. Input artwork bytes remain unchanged. The exact A/B/C prompts record the shared constraints and each variation; generated sheets remain original full-resolution outputs. The studies are opaque review artwork, not production transparent atlases.

## Comparison and checks

The final comparison places the actual approved and current heads at 3× native size above the three concept rows. Each concept row uses one common nearest scale across its four views; per-pose rectangles remove empty matte and center the complete designs for static review. It does not independently resize a head within its sheet, paint over anatomy or warp the drawings. The concept rows are normalized for comparison and are not certified native-size sprites. [Transforms and source hashes](comparison-checks-v2.json)

The initial [comparison v1](comparison-v1.png) used four equal source cells. The generated sheets drift across their nominal cell boundaries, clipping muzzles and bringing neighboring fragments into those crops. It is retained as a rejected comparison trial. V2 isolates complete designs before making the review panel; this fixes comparison packing without changing the art.

All reference and result PNGs decode successfully. Visual checks inspect all four complete heads in every sheet, the original/current comparison, brow and muzzle changes, eye visibility, rear dorsal visibility and absence of garments. An independent reviewer examines the same sheets and records the remaining concept limitations. [Preservation check](preserved-source-check-v1.json) verifies 40 original/source/runtime file states match the factory starting hashes.

No Godot implementation changed, so engine suites and native animation captures were not rerun for this concept-only task. Existing prototype tests remain evidence for the earlier runtime, not these new drawings. Art approval, final pixel cleanup, exact camera headings, registered anatomy and inbetween animation remain open.

## Commands

Run from repository root. Helpers refuse replacement of their named image outputs; preserve this iteration and use new names for future comparisons.

```sh
swift -module-cache-path /tmp/sinaps-head-swift-cache versions/epsilon/tools/charlie_head_attitude_reference.swift
swift -module-cache-path /tmp/sinaps-head-swift-cache versions/epsilon/tools/charlie_head_attitude_compare.swift
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-head-attitude-v1
```

The source/runtime preservation check reads the original factory baseline and computes SHA256 for the unchanged source artwork, assembled-frame exports and playback scripts. No commit, push or deployment was requested or performed.
