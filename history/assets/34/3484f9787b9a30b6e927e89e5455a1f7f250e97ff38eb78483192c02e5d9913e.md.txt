# Charlie unified floor shadow — v2 runtime / v4 evidence

The integrated map shadow was too heavy: three body copies and three head copies accumulated opacity, leaving a detached block beneath the face. This revision replaces that stack with one floor-shadow field.

## Compare

- [Before/after turns](map-shadow-v4.mp4): previous shadow left / reworked shadow right, native upper and3×lower,8seconds,24fps,768×384. Both use the same current Charlie and forest scene, including the parallel grounded-tail correction.
- [East head/body contact](review-east-before-after-4x-v4.png), [left turn](review-turn-left-4x-v4.png), [right turn](review-turn-right-4x-v4.png), [whole revised map](review-map-after-v4.png).
- Cardinal and diagonal views, one/two/ten-cell lengths and0/12px lift have separate captures.
- Open the normal Epsilon arena launcher. O toggles shadows; existing guides, scrub and detail controls remain.

## Change

A single672×576 native-pixel mask carries near-floor contact in red and the combined body/head footprint in green. Saturating mask coverage is converted to visible opacity once: max(contact×0.32,cast×0.23), capped at0.32. Body/head intersections cannot accumulate separate dark layers. A tight1px contact kernel anchors the body; a wider, lift-dependent cast kernel softens the raised head region. Colour remains the existing plum floor-shadow tint.

Body centers use ground position, organic lateral displacement and optional grounded-tail floor_offset_px exactly once. The silhouette is90%of body width. Screen-south displacement is2+0.45×height pixels: the default6px lifted head casts4.7px from its ground anchor, instead of the previous fixed13px. Contact strength fades with actual elevation. A continuous32-point head ellipse follows ground yaw (radii21/12px, screen-Yprojection0.65), avoiding the stepped/different head outlines in the former shadow. No bitmap art, face pose, steering, height profile or debug control is changed by this task. There is no CPU image readback or independent clock.

## Verification

Final v4 has clean native and headless logs:77,959checks/384poses across32headings,4lengths and3lifts. Ground projection error is at most0.00003052px; an independent check relates the shadow footprint midpoint to the actual rendered body plus removed height, detecting duplicate or missing floor offsets.

Native checks cover32headings and80,994nonzero shadow-alpha samples. Maximum alpha is82/255=0.321568638, the RGBA8 rounding of the0.32cap. Changing authored face texture at fixed geometry/yaw leaves shadow pixels identical. Shadow-off actor/map pixels are unchanged; pause, toggle restoration and source hashes pass. Native before/after covers both turn senses, cardinals/diagonals, short/long bodies and grounded/raised heads. All18required Godot suites pass. Final movie dimensions/duration/decoded proof pass; all576PNGframes from v2/v3/v4 are CRC/source-SHA archived.

Trial1 exposed a shader helper using TEXTURE outside fragment; its green/yellow fallback-mask pictures are invalid visual evidence despite the helper’s static assertion result. Trial2 corrected native compilation but the headless dummy compiler rejected passing builtin TEXTURE as a sampler argument. A uniform mask sampler fixes both backends. v3 rendering assertions pass but its source-stability gate fails because the parallel tail source changed mid-capture. The parallel task also added floor-offset support while this shadow task did, briefly duplicating the term; final v4 applies it once. All intermediate logs, source trials and reports remain explicitly non-final.

83protected artwork, material/path/map/default-launch states remain unchanged. Two rig/tail-profile states changed in the separate grounded-tail task and are preserved, not attributed to this shadow change. Final context snapshots and runtime hashes retain the exact common Charlie used in the comparison. Native macOSGodot4.6.3Compatibility/M1Pro is the tested platform. Artistic approval, exact physical lighting and browser/phone rendering remain open. Continuous cream jaw/belly registration is still deferred. No commit, push or deployment.
