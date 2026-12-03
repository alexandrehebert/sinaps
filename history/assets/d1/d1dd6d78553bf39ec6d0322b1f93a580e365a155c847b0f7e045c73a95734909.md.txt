# Approved-art motion study

This Godot study moves the approved East master along a grid-centered route with grid-centered food. The head, neck and bandana retain their fitted master silhouette and registration. Exposed skin behind the bandana uses the moving body texture, while the cloth and head keep their original paint. A continuous body and tapered tail use the same sampled path and clock. The moving shadow uses a live silhouette and the Twilight Forest plum palette on a 3 × 3 px lattice.

[Native video v7](motion-v7.mp4) · [Start](motion-start-v7.png) · [Food contact](motion-contact-v7.png) · [Early growth](motion-growth-early-v7.png) · [Late growth](motion-growth-late-v7.png) · [Movement resumed](motion-resumed-v7.png) · [End of travel](motion-travel-end-v7.png) · [Digestion](motion-digestion-v7.png) · [Stopped, early](motion-stopped-early-v7.png) · [Stopped, late](motion-stopped-late-v7.png) · [Guide overlay](motion-stopped-guides-v7.png) · [Final pose](motion-complete-v7.png)

## Run

Open [Launch-motion-study.command](../../../tools/launchers/Launch-motion-study.command), or select **Motion study** in the static arena. **Space** pauses, **R** restarts, **G** shows the grid, body centerline and route cell centers and **O** toggles shadows. The study advances east at 72 px/s, grows after contact, and shows two and a half further cells of normal movement before holding the final pose for two seconds. The bulge stays at the rosehip’s original board position throughout movement and the stop. The status identifies growth, resumed movement and the final presentation hold. Use **Restart** to replay.

## Coverage and limits

The main volume of each food sprite is centered on its cell. The head also starts at its cell center so it has a clear approach to the rosehip. [Initial grid overlay](motion-start-guides-v7.png)

- The motion route uses cell centers `(2,8) → (3,8) → (3,4) → (6,4) → (6,6)` before continuing east to the head. Straight runs follow columns 3 and 6 and rows 8, 4 and 6 on the 48 px grid. Four 20 px radius turns round the centerline inside their corner cells. The static approved comparison retains its original measured pose.
- The mouth and food contact time is measured from opaque pixels. One accepted event removes the rosehip, adds 48 px of body length by withholding the tail, and records one fixed food position for the bulge. After a brief swallow delay, body sections widen as they pass over that place; the bulge does not travel along the stationary body.
- During growth the head continues forward while the tail holds for one cell of travel, about 0.67 seconds at the study speed. Body and tail texture coordinates remain anchored to the tail, keeping existing scales still and revealing extra body at the neck. The tail then travels another 120 px at the head's speed, independently of the bulge. The final stop retains the bulge inside the body. A separate long-route regression verifies that it fades and clears when the tail passes it.
- The bandana is the visual boundary between moving body skin and the fitted head. A measured row-by-row mask extends tail-anchored texture coordinates through the exposed neck; the old 18 px blend no longer locks scales to the head. The master silhouette, dark contour, cloth and head remain protected. This is an East-master presentation treatment; deforming the neck and cloth for other views remains pending.
- The body, neck cut and tail cut share sampled cross-sections. Vertical stretches expose dorsal scales. The raised head keeps the approved East perspective.
- The study uses a long body on a predefined presentation rail. Short lengths, arbitrary steering, the other head directions, separate cloth-tail motion and a true opening jaw remain to produce and review. The head and bandana currently share a rigid translation.
- The source painting is retained. The continuous mesh and moving shadow are a new rendering study awaiting visual review against the approved fixed v10.

## Verification and reproduction

The twelve Godot suites pass, including frame-rate-independent ingestion and growth at 30, 60 and 120 Hz, pause and reset, shared neck and tail sections, and the motion scene controls. Growth regressions check 48 px of uninterrupted head movement with a held tail, followed by two cells of resumed tail movement for short and long food approaches. The scene checks actual mesh UVs and positions during the hold and after resuming. Native captures check head and body centerline coverage in 14 rendered states and compare painted scale pixels between early and late growth, including the former fixed blend near the neck. Native head-relative comparisons verify changing exposed neck pixels while protecting the opaque master pixels of the head and cloth. Dense route sampling and rendered-section checks verify cell-center axes outside the four turn cells throughout motion and growth. [Neck pixel checks](motion-neck-checks-v7.json)

The bulge is anchored to the rosehip’s original cell `(10, 6)`, centered at board position `(504, 312)`. Regression checks cover growth, movement, the stopped hold, tail clearance on a longer route, pause/reset and time jumps. Native mesh peaks stay within 2 px of the food center in moving and stopped states. The complete snake render has identical pixel bytes 1.5 seconds apart during the final hold. [Bulge checks](motion-bulge-checks-v7.json) · [Twelve suite reports](../../exports/engine-validation/motion-v7/)

The v7 video uses 24 fps and a 744 × 764 px arena crop. The encoder reopens the completed MP4 and verifies its dimensions, frame rate and duration. [Encoding report](motion-v7.json) · [Decoded first frame](motion-v7.proof.png)

Earlier recordings remain available for provenance: [v1](motion-v1.mp4), [v2](motion-v2.mp4), [v4](motion-v4.mp4), [v5](motion-v5.mp4) and [v6](motion-v6.mp4). V2 fixed food placement, V4 corrected growth, and V5 extended texture flow to the bandana. V6 replaced the measured illustration path with a grid-centered route. V7 fixes the bulge at the original food cell instead of advancing it on a digestion timer, adds half a cell of straight travel so the bulge clears the fitted head, and records a two-second stop.

From the repository root, capture the stills and video source frames.

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon --fixed-fps 60 \
  --script res://tests/capture_arena_motion.gd --audio-driver Dummy -- --record
versions/epsilon/tools/check_godot.sh
```

The capture explicitly renders each frame so a background macOS window produces current pixels. Frames are saved to `/tmp/sinaps-motion-verified-v7/`. From `versions/epsilon/`, encode to a new output filename.

```sh
swift -module-cache-path /tmp/sinaps-swift-module-cache tools/encode_coordination_video.swift /tmp/sinaps-motion-verified-v7 \
  art/previews/round-18-motion/motion-v8.mp4 24
```
