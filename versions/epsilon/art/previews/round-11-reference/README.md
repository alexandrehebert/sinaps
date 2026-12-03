# Charlie and terrain in Godot

Round 11 placed a painted East-facing Charlie and separate bandana, tail, food and terrain textures into a native Godot review. The body ribbon follows a smoothed route with continuous UVs. This local study used 26 px body width and a corner radius of 0.35 cell on a 48 px grid. Its painted lighting rotates with the ribbon and its inner-corner scales compress. Later art and motion reviews carry those limitations forward for inspection.

[Before and after at equivalent tile scale](comparison/reference-comparison-v2.png) · [Native capture](engine/reference-scene-v2.png) · [Same pose with grid](engine/reference-grid-v2.png) · [Alternate route](engine/reference-pose-s-v2.png)

The [executed checks](../../exports/engine-validation/test_reference_scene.txt) cover three poses and 24 phases per pose, including occupied-cell connectivity, anchors, body envelope, free food cell and asset loading. The viewer provides pose, pause, wave and bulge controls for the reference motion study. [Character and terrain sources and packers](../../source/README.md#character-and-terrain-studies)

From the repository root:

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon --resolution 720x1080 presentation/reference_scene.tscn
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_reference.gd --audio-driver Dummy
```
