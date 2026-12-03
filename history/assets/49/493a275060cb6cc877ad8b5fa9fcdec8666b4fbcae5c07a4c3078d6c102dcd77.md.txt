# Charlie head-led flexible-body prototype v1

[Open prototype](../../../tools/launchers/Launch-charlie-2d.command) · [12-second replay](head-led-turns-v1.mp4) · [Clean board](board-clean-v1.png) · [Guides](board-guides-v1.png) · [Workshop](workshop-guides-v1.png)

Alexandre rejected the previous whole head/short-neck sprite: the neck swung as a rigid part of the skull, and a posterior attachment point drove movement. This revision makes the skull center lead and makes the complete body, including the exposed neck, follow its travelled path. No bandana is present. No new raster art was generated.

## Movement and artwork

`head_led_path.gd` samples analytic straight lines and 24 px-radius circular quarter-arcs. A turn starts at the incoming border midpoint of its 48 px cell and ends at the outgoing border midpoint, exactly facing the outgoing direction. Adjacent turns can meet without an artificial straight section. The debug Curve2D approximates the path for display only; it does not determine position or heading. Immediate reversals are rejected.

The front reference is the visible skull center, not a socket behind the head. `head_led_rig.gd` uses the retained **head-only** v7 PNGs, selected from 32 directions at a single 0.75 scale without image rotation or face blending. Their visible bounding centers register to the moving reference. Maximum head dimension is 42–48 px; East is 48 × 32.25 px, approximately one grid cell. This reuses the earlier face as a movement baseline; it does not install the newer neck-bearing expression study or claim new artistic approval.

One continuous mesh owns the tail, body and entire neck. Every cross-section follows an earlier distance on the skull-center trail, ending underneath the skull center. The final sections are neither straightened nor head-locked. The roughly 22.5 px-wide body uses the retained approved East body paint through the existing fixed-camera skin shader; its belly vanishes on vertical runs. Tail-relative body paint stays anchored during scripted held-tail growth. Continuous skin phase across the rigid skull/body boundary is not established.

```mermaid
flowchart LR
    A[Grid route and clock] --> B[Leading skull center and heading]
    B --> C[Head-only yaw drawing]
    B --> D[Ordered travelled trail]
    D --> E[Flexible body and neck samples]
    E --> F[Body ends beneath skull center]
```

## Controls and guides

Choose any of 12 retained route fixtures at lengths 1, 2, 3, 6 or 10 cells: both full corner orders, double-left/right, tight alternating S, compact U, serpentine, four cardinal approaches and scripted growth. Routes remain deterministic presentation fixtures, not gameplay collision acceptance. Length measures tail to skull center, so the painted nose extends ahead of that reference.

Controls provide native-size and 2× detail, all-heading sweep, pause/play, restart, frame step, scrub, quarter/half/normal/double speed, fixture repeat, plain silhouette and default-on guides. Space pauses, arrows step and Home restarts. Repeat restarts a fixture rather than creating a seamless gameplay loop.

Cyan marks the skull center, heading arrow and reference cell; gray outlines its current drawn bounds. Amber marks the painted leading nose point. Blue dots follow the flexible body. Green/amber path points mark turn entry/exit. Purple markers show scripted food positions; they are synthetic diagnostics, not cell-centered production food or verified muzzle contact. The reference cell is not a full collision occupancy claim, especially at turns and self-overlap.

## Native evidence

- [Tight alternating turns](turn-boundaries-tight_s-v1.png), [double-left](turn-boundaries-double_left-v1.png), [double-right](turn-boundaries-double_right-v1.png), [compact U](turn-boundaries-compact_u-v1.png): each row is entry, middle, exit and after exit. The neck bends behind the skull rather than rotating as a painted extension.
- [32 drawn directions](directions-v1.png); matrices and junction crops at [1](matrix-1-cells-v1.png), [2](matrix-2-cells-v1.png), [3](matrix-3-cells-v1.png), [6](matrix-6-cells-v1.png), [10](matrix-10-cells-v1.png) cells. All 180 original matrix frames are retained in `matrix-frames-v1/`.
- [12-second native movie](head-led-turns-v1.mp4): normal-speed double-left and double-right for four seconds each, then quarter-speed tight S for four seconds. H.264 744 × 640, 24 fps; duration, dimensions and decoded proof verified. All [288 original PNGs](head-led-turns-v1-native-frames.zip) are CRC/source-SHA256 verified by [the archive report](frame-archive-v1.json).
- [Native check report](native-checks-v1.json): 180 route/length states, 44 turn-boundary states, 32 headings, exact paused pixels, held-tail growth and stable runtime/source hashes. Captures reject headless rendering. `head-only-first-v1.png` is an early incorrectly scaled window preview, retained as an investigation rather than native-scale evidence; `head-only-first-v2.png` corrects that viewport scaling.

## Checks and limits

The independent [v2 report](review-checks-v2.json) passes 1,431,192 checks across 3,232 poses and 1,379,326 actual triangles. Zero reversed/degenerate triangles; skull-to-leading-reference error is exactly zero, maximum body-center/trail error is 0.000031 px. All eight ordered cardinal turns, exact entry/exit cell-border headings, 32 source views, a 720-heading nearest-view sweep, head size, terminal source coverage, pause/reset and held-growth material coordinates pass. The near-head body deviates by up to 11.19 px from a rigid extension, confirming that those sections actually follow the bend. [Independent visual review](review-visual-v1.json) remains separate from these geometry checks.

All 18 existing Epsilon suites pass in `engine-checks-v2/` and [suites-v2.txt](suites-v2.txt). The first restricted run (`suites-v1.txt`) stopped at the macOS system certificate access error; the required outside-sandbox retry passed cleanly. The independent restricted run likewise passed its assertions but reported that environment warning; v2 is the clean outside-sandbox run. [Preservation report](preserved-sources-v1.json) verifies 167 earlier head/art/runtime states unchanged from the task baseline. Native macOS Godot 4.6.3 Compatibility / Apple M1 Pro startup and the running workshop were verified. No browser/phone acceptance or manual UI click test is claimed.

**Remaining:** bold body scales and palette/cream transitions differ from the finer skull artwork. Discrete drawn poses can change silhouette or shimmer; moving artistic review remains open. The original stronger/cuter expression direction is unapproved. This prototype establishes movement mechanics and inspectable configured cases, not production likeness, arbitrary input steering, wall/self collision, food-contact geometry, feeding, complete material advection, arena lighting or Web/phone performance. Never conceal the paint seam by restoring a rigid painted neck.

The previous yaw/rigid-neck workshop remains through [its preserved launcher](../../../tools/launchers/Launch-charlie-2d-perspective-v2.command); its source and immutable history are unchanged. No commit, push or deployment was performed.
