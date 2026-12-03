# Foxtrot eight-direction head turnaround

[Native transparent atlas](head-atlas-native.png) ·
[Labeled turnaround](head-turnaround.png) ·
[Alternate bandana color](head-turnaround-blue.png)

The original painting supplies the head and cloth palette. The seven
existing cels supply the facial features, shading shapes, silhouette
and neck registration. The
[turnaround generator](../../../tools/art_pipeline/prepare_head_turnaround.py)
maps their olive, cream and gold paint to shared ramps and matches the
rear crown accents. It calibrates each cloth’s shadow, midtone and
highlight values to the same ramp. Godot applies the same bandana tint
and 3 px outline across the set.

The new up-right rear three-quarter cel was drafted with built-in
ImageGen from the original painting and the two approved rear views.
It was registered at native scale and run through the same palette
pipeline. [Generation prompt](source/up-right-prompt.md) ·
[Raw up-right image](source/up-right-imagegen.png)

The [eight runtime cels and neck sockets](../../../archive/art/runtime/sluice-head-turnaround-v1/poses.json)
cover all eight headings. The remaining Right → Up, Up → Right and
Up → Left routes have the needed head art. This review integrates the
new palette into the five existing routes.

[Native Left → Up replay through tail clearance](left-to-up-native.mp4) ·
[Left comparison](left-up-entry-four-panel-comparison.png) ·
[45° comparison](left-up-diagonal-four-panel-comparison.png) ·
[Up comparison](left-up-exit-four-panel-comparison.png)

The Godot atlas tint test switched all eight cels from gold to blue
and checked that every changed pixel was inside its bandana mask.
The seven inherited alpha silhouettes match their source rasters
pixel for pixel. Native Left → Up comparisons confirmed the paint
differences are localized to the heads and cloth.
All five milestone replays passed at 214 frames with 7 px of tail
clearance. The default Foxtrot scene passed its launch check.
[Watch all five replays](all-five-live.mp4)
