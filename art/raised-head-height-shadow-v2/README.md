# Raised head with a lower lift and floor shadow

The [first mockup](../raised-head-original-gameplay-v1/raised-head-native-playfield-v1.png) had a tall upright neck that read like another turn on the floor. This East-facing revision keeps the head looking along the original lane, limits the rise to a short neck transition and separates the cast shadow from the muzzle. The eye sits approximately 17 native pixels above its position in the [original playfield](../raised-head-original-gameplay-v1/original-native-playfield-v1.png). The body contact shadow remains under the belly.

[Native playfield, 672 × 576 at 48 px per tile](raised-head-native-playfield-v2.png) · [Full 1200 × 900 viewport](raised-head-native-viewport-v2.png)

The [untouched original arena](../raised-head-original-gameplay-v1/original-twilight-arena-reference-v1.png) is the working reference. The built-in image generator used it as the edit base and the tall first study as a comparison. The [exact prompt](prompt-v2.txt) and [unaltered generated output](generated-raised-head-v2.png) are retained. The final composite keeps the original pixels beyond the local head, neck and shadow patch. The [verification report](verification-v2.txt) records the native dimensions, patch coverage and estimated eye lift.

This is a static East pose for visual review. It revises both lift and shadow together. Turning, cloth continuity, and runtime rendering remain open.
