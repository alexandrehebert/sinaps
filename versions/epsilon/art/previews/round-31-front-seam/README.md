# Southbound neck stripe v12

[Before and after](front-seam-comparison-v12.png) · [With bandana](front-seam-dressed-v12.png) · [Native regression](native-seam-check-v12.json)

The black stripe was reproduced during a southbound feeding pose and isolated to the body mesh. When the tangent changed sides near vertical, the shader interpolated flipped profile coordinates across the strip. That could sample outside the opaque scale paint and apply black RGB to the opaque body. The overhead sample now derives from the unflipped transverse UV. The before and after panels use the same route, time and camera.

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_snake_front_seam.gd --audio-driver Dummy
```

Run the graphical capture outside the restricted sandbox on macOS.
