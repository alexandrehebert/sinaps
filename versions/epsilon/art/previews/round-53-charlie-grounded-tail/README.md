# Charlie floor-seated tail — v2

The reported final pixel line came from a 0.6px minimum half-width combined with a smoothstep taper that stayed almost flat at its start. The symmetric taper also ended at the tube’s middle height rather than its lower floor edge. This revision removes the minimum-width strip and gives the narrowing profile an underside seated on the floor, following the first illustration.

[Original / before / after comparison](reference-before-after-v3.png): top is an enlarged crop of the unchanged original gameplay tail; middle is the native map before; bottom is the corrected native map. The original has a different pose; the two engine frames share the same camera and pose. These are crops and nearest enlargements, not repainted targets. The first comparison assembly had a format mismatch and a blank source row; its v2 output, script and error log remain as failed evidence. The final v3 layout converts all inputs to RGBA8 and includes the source correctly.

## Native review

- [Final clean map](map-clean-after-v2.png), [placement guides](map-guides-after-v2.png) and [tail at 4×](map-tail-4x-after-v2.png).
- [Native lengths 1/2/3/6/10 cells, top to bottom](lengths-after-v2.png).
- [32 headings, increasing yaw left to right then top to bottom](tail-headings-after-v2.png). Each tile centers the ground tail; some continuing body portions are cropped.
- [Moving tail bends](tail-bends-after-v2.png): rows 1–3 use one turn sense at lengths 1/2/3; rows 4–6 use the opposite sense. Columns progress from tail entry to tail exit. These are actual deterministic replay states at native scale.
- [Final native report](native-after-v2.json): 61 isolated states, exact paused pixels, 48px grid, macOS Godot 4.6.3 Compatibility / Apple M1 Pro.

## Geometry and verification

Adaptive taper lengths are unchanged: half of short bodies through three cells, then a smooth rise to the 96px cap. Normalized width is now `t+t²−t³`: a finite opening slope at one true point and a tangent-continuous full-width join. The first collapsed pair uses one triangle into the next section; later pairs use two. The jaw fit skips the zero-width endpoint.

The shrinking cross section seats screen-down by `B*(1−width_scale)*ground_tangent.x²`. In East/West profile, this puts the tip on the full body’s lower floor line. The offset vanishes smoothly in vertical dorsal views. It is explicit as `floor_offset_px`, separate from the existing neck elevation and the unchanged logical ground path. The current map shadow receives the same offset. The concurrent shadow revision’s mask, opacities and head cast are preserved; the tail change adds only its seating offset to the footprint center.

The initial absolute-yaw trial passed at ordinary lift but produced eight projected reversed triangles in one-cell, 12px-lift stress poses. Its actual sources, captures and failed report are retained under `trial-v1/` and `review-checks-v1.json`. Squared yaw removes the vertical cusp and reduces that displacement during the short neck/tail overlap. Final [v2 geometry checks](review-checks-v2.json) pass 12,330,709 assertions across 7,566 poses and 3,126,858 triangles, with zero reversed/degenerate triangles, zero ground-path error and zero head attachment error. Coverage includes 12 routes, five lengths, all eight ordered cardinal turns, 0/6/12px lift, organic on/off tight bends, pause, seek and source preservation.

The [map integration regression](review-checks-map-v2.json) passes 231,045 checks / 495 poses / 208,593 triangles. All 18 required Godot suites pass in `suites-v2.txt` and `engine-checks-v2/`. The current neck-seam test’s topology assertion is updated for the one-triangle point. Independent read-only review found no blocking issue. [71 protected source states](protected-source-check-v2.json) match the original task baseline, including the original artwork, head PNGs, path, height and shaders.

The first restricted importer emitted editor-settings write errors and the first restricted geometry run emitted the macOS certificate error; those logs and the failed first geometry outcome remain. Final geometry, engine suites, native captures and comparison assembly ran outside the sandbox with clean logs. No new bitmap painting or generation prompts were used.

This is a geometry/presentation correction, not exact original painted-tip extraction. Tail scale paint still samples the retained body tile. Artistic approval, the separately deferred cream jaw/belly surface, actual steering/collision/feeding and Web/phone verification remain open. No commit, push or deployment.
