# Charlie body-driven tail — v1

The tail follows a bend with a delayed pull and a soft recoil. Alexandre rejected the previous irregular swing because it looked self-propelled; the new response comes from the occupied body's direction and its quiet lateral wave. Straight travel is restrained. There is no separate tail oscillator, random phase or response feedback into the driver.

## Native comparison

[Before left / body-driven right](tail-driven-before-after-v1.mp4): ten seconds, 24 fps, 768 × 384. Both columns use the same three-cell snake, 48 px grid, actual simulation speed, artwork and map. A native map crop sits above a fixed-ground-reference nearest-2× tail detail. The first five seconds show the straight start into a bend; the next five show the opposite turn. The detail camera follows the logical ground reference rather than cancelling the tail movement.

[Representative matched frame](comparison-frame-048-v3.png), [final clean map](map-clean-after-v3.png), [final guides](map-guides-after-v3.png), [final detail strip](tail-motion-strip-after-v3.png), [before capture report](native-before-v1.json), [final capture report](native-after-v3.json).

The previous movie footage retains the stronger independent swing. The final tail ranges from approximately −4.00 to +4.04 native px across these routes, with zero elevation. Native pause and seek reproduce exact pixels. The rounded cap, quiet body, occupied rail, head timing and original pigment remain intact. Existing shared floor shadows consume the same lateral displacement.

## Driver and response

Use the adaptive taper root, which stays inside the occupied body. Its driver is a 24 px chord clamped to the body's ends, plus the quiet body's lateral offset and slope. Reconstruct historical accepted growth without seeking or changing the path. Changes in attachment heading/offset feed a damped spring residual on a fixed 60 Hz elapsed-time lattice. A bend causes lag, catch-up and a small recoil; a stopped input decays during the route's final hold. Pause holds elapsed time, so it freezes the spring as well. Arbitrary seek order reconstructs the same state.

The spring has angular frequency 11/s, damping ratio 0.52 and up-to-14 px heading lever. A smooth 7 px limiter precedes the existing short-length gain, adaptive taper fade, curvature attenuation and full final-24 px skull guard. Three seconds of history bounds computation; only exponentially negligible older residuals are omitted. The response is calculated once per refresh. This is a presentation response to the body, not a full mass-chain physics simulation. Production gameplay clearance, live steering/feeding and Web/phone behavior remain separate.

## Verification and retained trials

Final actual-mesh matrix: **12,091,441 checks / 7,566 poses / 3,062,874 triangles**, zero reversed/degenerate triangles, exact ground head samples and head attachment. Coverage includes 12 routes, five lengths, eight ordered cardinal turns, 0/6/12 px lift, organic-on/off tight bends, pause and seek. Integrated map: **226,887 checks / 495 poses / 204,435 triangles**. All 18 required Godot suites pass.

The final causal math check passes 1,882 assertions: no turn anticipation before the occupied root section bends, opposite response for mirrored turns, −3.898 px peak lag and +0.637 px recoil, straight driver below 0.284 px, maximum 60 Hz response step 0.259 px, stopped settling, exact seek/pause, fixed skull overlap and spatial derivative error below 0.000016. The growth/toggle check passes, and all 72 protected artwork/head/path/profile/shader states match the original task baseline. Independent source and continuity review is recorded separately; mathematical reproduction is not another engine or device test.

The first driver used an instantaneous rail tangent and an 18 px lever. Its math check exceeded the chosen turn-entry step limit (0.880 px per frame); exact trial sources, failed report/log, native frames and passing trial geometry remain. The final driver uses the occupied body chord and 14 px lever, reducing the measured maximum step to 0.258 px without relaxing that limit. Intermediate after-v2 captures acquired a yellow grid overlay; they and their composites remain archived. The final capture disables desktop key/GUI input and asserts guide/grid flags are off for every movie frame. The clean final comparison was visually inspected.

All 1,680 before, intermediate, final and composite PNG frames are archived with dimensions, CRC and per-frame SHA256 checks. H264 verification checks duration, frame rate, dimensions and independently decoded proof. Native evidence uses macOS Godot 4.6.3 Compatibility / Apple M1 Pro. Technical checks do not establish artistic approval, exact original painted-tip likeness or gameplay/Web/phone acceptance. No artwork generation, commit, push or deployment was performed.
