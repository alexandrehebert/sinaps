# Charlie posterior outline and cream contact — v5

The user screenshot shows the painted head outline crossing the flexible body as a dark internal collar, with independently drawn jaw and belly edges. This is not another leftover sprite.

## Review

- [Final turn comparison](neck-seam-v5.mp4): previous round50 left / corrected right, native above and 4× below; both turn senses, 8 seconds, 24 fps, 768×384.
- [East and rising diagonals](review-east-diagonal-4x-v5.png), [descending diagonals](review-east-down-4x-v5.png), [actual bent necks](review-bent-diagonal-3x-v5.png): previous above / corrected below.
- [Bent selection boundaries](review-bent-transitions-v5.png), [cardinals](review-cardinals-4x-v5.png), [12px lift](review-height12-4x-v5.png), and one/two/three-cell captures cover the join conditions.
- Open `versions/epsilon/tools/launchers/Launch-charlie-2d.command`; the final prototype has been refreshed on macOS. No bandana.

## Mechanism

The head shader receives the last34 exact projected flexible-body cross sections. Barycentric triangle coverage gates a posterior alpha feather, forward −0.80 to −0.12 of the skull half-axis, inset1 native pixel from the body rim. It removes only covered internal head pixels and reveals the actual ribbon below. The exposed combined silhouette and front face remain unchanged. There is no rigid neck, new motion path, guessed underlying texture or edited source painting.

Rear cream pixels from each selected head drawing register a small local belly-band extension onto those same body cross sections. The extension is capped at0.08 × head-profile visibility, smoothed over ±4 samples and confined to the final44px. COLOR.b carries only this fitted excess, rounded downward to RGBA8 steps: actual maximum20/255, approximately2.04 native pixels on the26px body. Baseline belly occlusion still follows local ground yaw. A visible profile jaw may expose a small immediate contact patch on an otherwise vertical neck; distant vertical body remains cream-free. Vertices, path, height, tail, texture phase and head selection remain unchanged.

## Iterations and checks

v1 alpha feather removes most collar but leaves cream offset. v2 unrestricted local band fit produces a broad beige patch and is rejected. v3 caps the patch, but review catches smoothing of the baseline band away from the head. v4 smooths only the excess; actual mesh checks then catch RGBA8 quantization of the duplicated baseline causing up to0.003765 unintended excess. Its geometry/native checks pass but material locality gate fails. v5 transmits excess alone and passes. Exact trial runtime sources, reports and all960PNGframes across five passes are retained in CRC/SHA-verified archives. A snapshot-copy race was corrected by reconstructing the truev4 files and verifying their exact hashes against the completedv4 native report.

Final independent actual-mesh review passes14,110,027checks/7,566poses/3,134,424triangles: zero projected/ground folds, exact ground/attachment/tip/height, maximum combined band0.318432, maximum excess0.078432, exact zero excess outside44px and for a vertical head. Native review passes32headings,13bent focus states,6tight bends,6/12px lift and1/2/3cell lengths;15,970anterior pixels have zero RGBA/alpha errors and the combined head/body alpha in the160×128join region has zero differences from frozen round50. Pause and runtime/source hashes remain exact. All18required Godot suites pass.80protected original art/export/path/height/tail/organic/source states match the task baseline. Movie dimensions/duration/decoded proof and frame archives are verified separately.

Native macOSGodot4.6.3Compatibility/M1Pro is the tested platform. Small warm body-cream versus shaded jaw differences and finite authored pose changes remain; this improves spatial contact, not exact all-angle painted likeness or final artistic approval. Gameplay collision/feeding and Web/phone acceptance remain separate. No commit, push or deployment.
