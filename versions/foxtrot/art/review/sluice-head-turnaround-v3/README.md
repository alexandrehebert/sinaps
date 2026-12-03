# Matched head contours and round knots

[Eight directions rendered by Godot](head-turnaround.png) ·
[Native transparent atlas](head-atlas-native.png) ·
[Ink-free source fills](head-fills-no-outline.png)

The [contour generator](../../../tools/art_pipeline/clean_head_contours.py) cleans
single-pixel edge steps and uses a shared 80 × 62 face silhouette in
the straight front and rear views. Each uses symmetrical paint around
its own neck socket. Left and Right use registered mirror images.
The front diagonals also mirror their eyes, nostrils, and surface
markings. The rear diagonals mirror the crown and retain the scarf
placement associated with each pose.

The knot is a 13 px circular shape on the cloth tie. Godot draws a
2 px ring on that small shape and a 3 px rim around the larger
silhouette. A separate mask keeps both ink colors out of the sprite
fills. The mouthless expression and the original head palette carry
forward. Clean pixel footprints and grouped shadows were informed by
the [Sea of Stars studio screenshots](https://sabotagestudio.com/presskits/sea-of-stars/#screenshots).

[All five native replays](all-five-live.mp4) ·
[Left → Up entry comparison](left-up-entry-four-panel-comparison.png) ·
[45° comparison](left-up-diagonal-four-panel-comparison.png) ·
[Up exit comparison](left-up-exit-four-panel-comparison.png)

All five replays passed at 214 frames with 7 px of tail clearance.
The native atlas was checked pixel for pixel against the 3 px
silhouette rim and 2 px knot mask. All eight cels passed the blue
bandana isolation check. The opposite profiles and front diagonals
match their mirrored source pixels after socket registration.
