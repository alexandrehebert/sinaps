# East head-family and colour correction — v2

The reported pop is a source-family mismatch. The moving rig switched from the drawn345° head (`view-690`) to the older exact approved East profile (`e`) at−7.5°. The latter has64×43sourcebounds and2,020opaque pixels; its neighbor62×37 and1,600. Its extra lower-left cream lobe and different greens make the head appear larger and detached at that boundary. Both user screenshots are preserved byte-for-byte with provenance.

## Review

- [Exact negative threshold: previous above / corrected below](review-east-negative-threshold-3x-v2.png). Four adjacent bent-neck frames expose the−7.51→−7.49° switch.
- [Focused East transition sheets](review-east-transition-v2.png) cover both sides of East, including±7.5°boundaries.
- [Before/after return-to-East movie](east-turn-join-v2.mp4): genuine frozen round49baseline left/current right, both6px lift; native upper/4× lower. Eight seconds,768×384,24fps. East→North→East then East→South→East, focused around the second turn, with0.65/0.4simulation speed.
- [Original gameplay reference](review-original-reference-v2.png), [before/after East/diagonal detail](review-before-after-detail-4x-v2.png), [32headings](review-directions-v2.png), [workshop](review-workshop-v2.png).
- Open `versions/epsilon/tools/launchers/Launch-charlie-2d.command`. Existing route/length/height/guide/pause/Subtle motion controls remain. No bandana is present.

## Fix

Runtime East now comes from frame0 of the same original24-view turnaround that supplies its neighbors. The historical packer had replaced that frame with the older approved profile. `head_led_view_finish.gd` derives this unused frame from the retained source, applies the same0.55alpha trim and Lanczos64px maximum-size convention as the historical exporter, and places the resulting64×39head on a160pxcanvas. No source bitmap, old manifest or old export is overwritten. No face crossfade, face rotation, clipped jaw or head-attached neck is added.

Each view receives a continuous RGB gain on eligible green pigment. The target is the actual gameplay head crop(1360,408,60,39), whose stable mean greenRGB is approximately(.373,.505,.307). Ratios of target/view mean are bounded0.75–1.25 and blended85%toward the target. No palette snapping or forced pixel clusters are used. Colour correction does not modify source alpha, amber eyes, cream jaw or dark facial ink; the existing rear-skull body feather follows it. The selected East drawing naturally has a different face/alpha shape from the former approved sprite; protection compares each current drawing with its own unmodified texture, not with the old silhouette.

The body remains26px wide, the head48px maximum, head lift6px through a local32px rise, and the entire flexible body follows the unchanged travelled ground path. Existing texture/body wobble and corrected southwest pose selection remain intact.

## Evidence and limits

All18requiredGodot suites pass. Independent actual-mesh review passes7,685,533assertions/7,566poses/3,134,424triangles with zero projected/ground folds and exact ground/attachment/tip/effective-height errors. Native v2 passes32headings,ninebends,focused threshold states,exactpause/runtimehashes,zeroheadalphaerrors and8,454GPU-classifiedprotectedfacepixels with no colour-correction differences.75protected original artwork/export/path/body-motion states match the task baseline. Separate diagnosis verifies36originalsourcefiles and predicts reduced RGBmeanerror to the gameplay reference for32/32sourceviews:average0.06416→0.00963. This prediction excludes rear feather, UVdeformation and compositing and is not a perceptual/GPU likeness score.

The first capture helper stopped on a typed-array assignment error after saving partial static frames; v1 is retained but is not a passing complete native capture. v2 fixes that helper and completes. Diagnostic warnings and an optional opaque-only head-pair mean-colour probe are retained with their actual outcomes; that probe is biased by different source alpha coverage and is not used to claim reference colour matching. A corrected GPU-source-green mask/unpremultiplied diagnostic reduces the neighboring rendered head mean-colour distance from0.059685 to0.018682 and the opaque height step from28→32px to28→29px; this measures the focused pair, not all-angle artistic likeness. Final video duration/dimensions/decoded proof pass, and all192authoritativePNGframes are CRC/source-SHA256archived. Native macOSGodot4.6.3Compatibility/M1Pro workshop process93495 and clean startup were observed.

Independent visual review finds a substantially smaller silhouette jump and a more consistent painted join. Finite authored yaw steps, residual all-angle pigment/scale differences and48pxbodytile repetition remain. This is not final artistic approval, exact reference likeness or collision/feeding/Web/phone acceptance. The source-approved old East profile remains preserved as historical/reference art. No commit,push or deployment was performed.
