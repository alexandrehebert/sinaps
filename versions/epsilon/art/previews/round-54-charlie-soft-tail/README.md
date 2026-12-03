# Charlie shorter, softer tail tip — v6

The previous grounded point still ended in a long narrow pixel line. This revision trims the rendered tip by up to 6 native px and gives the remaining end a small rounded cap, following Alexandre’s request to shorten, soften or round it. The terminal point stays on the floor. Native pixel-art rasterization still has individual terminal pixels; the prolonged pale filament is removed.

## Review

[Matched before / after](matched-before-after-v6.png): before above, softer tip below, both at 4× nearest enlargement. Both use the same current artwork, pose, camera and disabled subtle motion. This comparison isolates the tail geometry from concurrent outline changes. The baseline fixture comes from the task’s original immutable rig/tail snapshots; only its tail-profile preload is redirected. The [native report](matched-native-v6.json) confirms exact head/neck pixels and exact body sections beyond the cap.

[Original / earlier tip / rounded tip](reference-before-after-v3.png) retains the first gameplay illustration as a separate pose reference. These earlier sequential map captures include concurrent outline/shadow work; use the matched v6 pair for the isolated shape comparison.

Final native evidence: [clean map](map-clean-after-v6.png), [guides](map-guides-after-v6.png), [tail detail](map-tail-4x-after-v6.png), [lengths 1/2/3/6/10](lengths-after-v6.png), [32 headings](tail-headings-after-v6.png), [both turn senses at 1/2/3 cells](tail-bends-after-v6.png), and [61-state report](native-after-v6.json). Captures use macOS Godot 4.6.3 Compatibility / Apple M1 Pro at the unchanged 48px grid scale; pause is pixel-exact.

## Shape and scope

The visible start is `trim=min(6,taper_length*0.08)`, scaling down smoothly for compact tails. The cap rejoins the old width at `2*trim`. Interpolating squared radius with a cubic Hermite curve and taking its square root gives a rounded opening while matching the existing width and derivative at the join. Beyond that local join, the old taper and paint phase remain unchanged. Logical occupied length, head path and growth/tail-hold rules are unchanged.

Only the cap receives new geometry samples. Original body and neck sample positions are preserved elsewhere. Its local organic envelope starts at the newly visible endpoint and rejoins the previous wave smoothly. A separate finite-slope seating curve keeps the terminal point on the floor without folding the first triangle; the small rounded underside differs from that floor reference by less than 1 native px. The map shadow automatically uses these same sections.

## Checks and retained trials

The final full route/length/lift matrix passes 12,091,441 checks / 7,566 poses / 3,062,874 triangles with zero reversed or degenerate faces and exact ground/head attachment. It checks actual triangle areas, logical ground samples, cap opening, trim bounds, pause and seek. The final map regression passes 226,887 checks / 495 poses / 204,435 triangles; all 18 required Godot suites pass. Results are recorded in the corresponding v6 reports and logs. Final cap mathematics passes 637,908 checks across 901 fractional body lengths: monotonic opening, unchanged old taper beyond the join, join derivative error below 0.0000022, first-native-pixel half-width at least 0.9547px, and maximum underside rounding 0.9944px. These are geometry/rendering checks, separate from artistic approval.

V1/V2 placed the cap’s center using its square-root silhouette and failed three first triangles on a tight one-cell turn. V1 also revealed the need to anchor the organic envelope at the trimmed tip. Their sources and failed reports remain. V3 fixes the seating and passes the complete matrix, but its global resampling changed rear-skull coverage; final v6 limits new samples to the cap. The v5 paired capture preserves that comparison; v6 verifies exact head/neck pixels. An initial paired-capture parse error and its exact source are retained as failed v4 evidence.

All 70 protected artwork/head/path/height states match the task baseline. A separate outline task changed the unowned body shader; its work is preserved, and both rows of the matched pair use the same current paint. No new bitmap painting, generation prompts, commits, pushes or deployments were used.

Artistic approval, exact original painted-tip extraction, the deferred continuous cream jaw/belly surface, gameplay and Web/phone verification remain open.
