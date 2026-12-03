# Right/up neck paint study v16

[Full-thickness target B](../../source/round-35-right-neck-study/painted-target-v16b.png) · [Target B exact prompt](../../source/round-35-right-neck-study/painted-target-v16b.prompt.txt) · [Original feedback](../../source/round-35-right-neck-study/user-right-neck-v15.png) · [Rejected thin target A](../../source/round-35-right-neck-study/painted-target-v16.png)

Alexandre requested an image study of the remaining right/up-facing transition. The body appears as a separate lower protuberance below the jaw, with an occasional upper bump. Only this directional range is under review. The built-in ImageGen tool produced two paint-over studies; both exact prompts and original outputs are retained.

## Corrected target

Target A connected the cream throat smoothly, but narrowed the neck. Alexandre rejected that change: keep the body at its original thickness and draw it farther forward beneath the jaw.

Target B follows that instruction. Treat the body as the same thick scaled tube extending under the head. The head and jaw occlude its front end; there should be no visible cap, lobe, pinched connector or abrupt upper shoulder. Keep the visible belly/throat surface coherent with the cream jaw while preserving the full body diameter. This is a shape reference: generated head details, scale and resolution vary, so it is not a registered replacement sprite or evidence of a runtime fix.

## What the comparison indicates

- The isolated-skull mask is a likely contributor to pinching before the body is properly hidden under the jaw. At 315°, the recorded v15 cross-sections are approximately 30 → 13.5 → 27.5 → 30 px as the join approaches the covered socket. A zero-leak check in the later overlap does not detect that earlier notch and re-expansion. These section samples alone do not separate masking from the fitted centerline; a local mask/extension comparison is still needed in the engine. [V15 recorded sections](../round-34-neck-shoulder/diagnosis-sections-final-v15.json)
- The neck shader also suppresses its cream throat by multiplying by `1 - dorsal`. Around a 45° local tangent the dorsal blend is about 90%, and at 60° it is complete, while these head paintings still show a cream jaw. This is a likely surface-disconnection contributor, separate from the visible contour defect.
- The targeted follow-up is to continue the full-width body beneath the actual jaw-root overlap and replace the early isolated-skull pinch in roughly the 300–345° range. Fit the upper edge smoothly and keep the lower body contour substantial; avoid another neck taper or symmetric width reduction. Use the head painting's visible throat as the shading reference for these poses.
- This study does not establish that changing head turn speed is needed. The objection is visible in static poses. Evaluate the local body extension and occlusion first, preserving the remaining directions and the moving body-texture phase.

## Verification and status

The two generated PNGs were inspected visually and their dimensions read with `sips`. Target B preserves the intended full-thickness connection better than A, while its generated face changes remain a limitation. Image generation is a concept check, not artistic approval or engine verification. No runtime scripts or exports changed in this task; Godot suites and native motion were not rerun. The next implementation still needs native comparison of these affected poses and their turn sequence.
