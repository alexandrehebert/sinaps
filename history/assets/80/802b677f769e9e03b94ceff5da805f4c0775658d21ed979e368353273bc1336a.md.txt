# Grounded body and local head rise — v5

The reference is Charlie **inside the gameplay board** on the right of the original round-01 illustration. The taller bottom-left and central character previews are not the intended posture. The final default is a modest 6 px head lift concentrated in only the final 32 px of flexible body, replacing the rejected 12 px /96 px broad rise. A three-cell body has112px at exactly zero elevation. No bandana or new raster artwork is introduced.

## Review

- [Original gameplay crop left / final prototype right](review-original-reference-v5.png). Source bandana is historical; runtime is bare.
- [6/10/12 height detail, top to bottom; East left / diagonal right](review-height-detail-4x-v5.png).
- [Final turn movie](grounded-neck-v5.mp4):6px left,12px right, both with final32px local rise; native upper /4× lower. Eight seconds,768×384,24fps. Double-left and tight-S routes run at0.65/0.4 simulation speed.
- [All32 heading states at12px stress](review-directions-v5.png), [bends at6/10/12](review-tight-bends-v5.png), [workshop](review-workshop-v5.png).
- Open `versions/epsilon/tools/launchers/Launch-charlie-2d.command`. Head heights0/6/10/12, default6; other route, length, guide, pause and subtle-motion controls remain.

## Mechanism and evidence

The height helper integrates a trapezoidal slope, with short quadratic transitions at each end. Rise length is min(32,body_length*0.75); height is capped at min(requested,12,body_length*0.25). Cross sections retain their ground normals and move vertically with elevation, preventing the sharp projected-normal curvature from pinching the neck. The skull remains the ground movement leader and the flexible ribbon ends exactly beneath it. No fixed painted neck, face rotation or ground-path adjustment is used.

Independent geometry v4 passes7,685,533 assertions /7,566 poses /3,134,424 triangles, with zero projected and ground reversed/degenerate triangles and exact0px ground/attachment/tip/effective-lift errors. Final default-only switch from12 to6 did not change geometry; v4 explicitly tested6/10/12. Native v5 records final runtime hashes,32headings,ninebends,exact paused pixels and the complete UI. All18 required Godot regression suites pass (suites-v4.txt).73 original artwork/path/shader/tail states match the task baseline. H264 duration/dimensions/decoded proof pass; all five192-frame capture iterations are archived with CRC/source SHA256 verification. Native macOS Godot4.6.3 Compatibility/M1Pro workshop process83852 and clean startup were observed after reload.

## Retained attempts and limits

v1/v2 tested a24px/60px neck against the wrong large character preview. They are safe geometry intermediates, not the target appearance. v1 original-reference composition failed an RGB/RGBA blit; v2 fixed that diagnostic. v3 tested40px/36px using that wrong reference:24,950 projected triangle overlaps, rejected; its separate valid ground-space report does not establish a passing final mesh. Exact intermediate runtime copies and all media remain preserved. v4 corrected the reference to the actual gameplay board and used a12px/32px posture. v5 sets6px default and records the final scene. v4/v5 movies retain explicit6/12 comparison heights, not the earlier broad-rise renderer. The first restricted suite run encountered a macOS certificate initialization error; clean outside-sandbox runs pass.

Independent code/native review is not Alexandre's artistic approval. Pose shape, texture joins and exact all-angle likeness remain visual review items. Collision/feeding clearance, arena lighting and Web/real-phone behavior are not established by these captures. No commit, push or deployment was performed.
