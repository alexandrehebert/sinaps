# Raised neck on the original Twilight board

The [untouched arena crop](original-twilight-arena-reference-v1.png) is the working reference for this snake study. It is an exact 557 × 574 pixel extract of the [first Twilight illustration](../../versions/epsilon/art/previews/round-01/a-twilight-v1.png), starting at source pixel (1017, 131). The [full gameplay panel](original-twilight-gameplay-panel-v1.png) retains the illustrated score, pause button and joystick.

[Original at game scale](original-native-playfield-v1.png) · [Raised-head mockup at game scale](raised-head-native-playfield-v1.png) · [Full 1200 × 900 viewport mockup](raised-head-native-viewport-v1.png)

Both playfield images are 672 × 576. They use Epsilon's illustrated grid registration at 48 px per tile, scaling the original 36 px tile pitch uniformly from grid origin (27, 70). The viewport mockup retains the canopy and shows the same registered playfield.

The built-in image generator used the untouched crop and the [new East head](../original-snake-directions-v1/sprites/head-000-e.png). The [exact prompt](prompt-v1.txt) and [raw generation](generated-raised-head-v1.png) are retained. A local composite uses the generation around the head and neck, keeping the original art pixel-exact outside that patch before scaling. The body stays grounded as the front curves up into the neck.

## Bandana attachment through turns

The [earlier lift study](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/README.md) spread the lift over a long body section. The [grounded-body revision](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/README.md) pulled it back to the front of the neck. This mockup tests a more pronounced upright silhouette confined to that front section.

The [folded bandana study](../../versions/epsilon/art/previews/round-62-bandana-game/README.md) already proved continuous attachment in its own rig. For the raised-neck study, carry one knot on a fixed anatomical side of the collar through the turn. Its screen position can travel around the neck and be occluded by it. The eight atlas paintings establish views, and their individual knot positions have not been registered for animation. The new mockup is a static East pose. Turn continuity and runtime behavior remain open.
