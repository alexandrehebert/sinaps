# Charlie stronger, irregular tail sway — v1

The tail now has a broader sideways swish with smoothly changing timing, while the middle body stays quiet. The previous animation pinned the rounded endpoint and kept body/tail motion below a pixel, contributing to the impression of one rigid shape translating across the floor. The new endpoint can move laterally on the floor; its elevation remains zero.

## Watch the comparison

[Before / after native movie](tail-wobble-before-after-v2.mp4): six seconds, 24fps, 768×384. **Previous motion is on the left; new tail sway is on the right.** Each column shows an actual native map crop above and a nearest 2× tail detail below. The detail camera follows the logical ground reference, so it does not cancel out the sideways sway. The first three seconds show straight/start movement, the final three an opposite-direction bend at the actual simulation speed. Both versions use the same routes, three-cell body, current artwork, camera and environment.

[Representative comparison frame](comparison-frame-048-v1.png), [clean updated map](map-clean-after-v1.png), [map guides](map-guides-after-v1.png), [updated motion strip](tail-motion-strip-after-v1.png), [before capture report](native-before-v1.json), [after capture report](native-after-v1.json).

Across the movie, the previous endpoint displacement is 0px; the revised tip moves from −3.215 to +4.094 native px. Its shadow uses the same lateral displacement. Native pause and seek reproduce exact pixels. These captures use macOS Godot 4.6.3 Compatibility / Apple M1 Pro with the unchanged 48px grid.

## Motion contract

The old quiet body wave and bounded width modulation are retained. An extra tail-only field has a 5px maximum gain, a smooth short-body gain, the adaptive taper as its fade length, and the existing curvature attenuation. It disappears before the fixed final 24px under the skull. A travelling swing uses smooth seeded variation in its phase plus a second smooth noise signal, avoiding a single repeated mechanical cycle or per-frame jitter. Quintic noise interpolation is continuous in value, speed and acceleration at its knots.

All variation uses travelled distance. Pause, seek, restart and speed changes stay reproducible in this runtime; no wall-clock phase or per-frame random calls are introduced. The existing motion toggle disables the sway. The rounded cap and its sample lattice are retained, but the old cap pin is removed. Logical occupancy and head movement are unchanged. During scripted growth, the logical tail still holds while lateral presentation can continue as the head travels. This does not establish production collision clearance or real gameplay feeding.

## Verification

The full actual-mesh matrix passes **12,091,441 checks / 7,566 poses / 3,062,874 triangles**, with zero reversed/degenerate faces and exact ground/head attachment. It covers 12 routes, five lengths, all eight ordered cardinal turns, 0/6/12px lift, organic-on/off tight bends, pause and seek. The map regression and all 18 required Godot suites pass.

The corrected motion-math report records 18,537 assertions before its final report-writing guard (18,538 in the console). Across 2,400 distance samples, tail RMS is 2.464px versus 0.408px at the middle-body probe: 6.041× stronger. Successive nominal swings differ in 2,308 of those samples. Maximum movement per 0.5px travel step is 0.130422px; constant-curvature spatial derivative error is below 0.000081. Growth/toggle checks pass and all 72 protected art/path/profile/shader states match the starting baseline. Independent read-only review found no blocker.

All 432 generated before/after/composite PNG frames are retained in three CRC/SHA256-verified archives. Final H264 encoding verifies dimensions, duration and decoded proof. The first math script had two type-inference parse errors; its exact source and log remain as failed evidence. The sandboxed encoder could not access H264; the final outside-sandbox retry passes. No runtime trial was rejected by geometry checks.

Artistic naturalness remains for review in motion. Exact original artwork likeness, gameplay/collision acceptance and Web/phone behavior remain separate. This revision does not add an independent idle-animation clock. No artwork generation prompts, commits, pushes or deployments were used.
