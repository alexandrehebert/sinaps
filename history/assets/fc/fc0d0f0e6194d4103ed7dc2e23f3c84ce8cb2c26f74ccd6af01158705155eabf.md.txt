# Snake v8 neck and collar fit

[Paired rear view](rear-neck-fit-v8.png) · [Dressed directions](directions-bandana-v8.png) · [Bare directions](directions-bare-v8.png) · [Clockwise turns](route-0-turns-v8.png) · [Counterclockwise turns](route-1-turns-v8.png) · [Native readback](native-checks-v8.json)

The body ribbon retains its local width up to the skull socket. Its final section tapers under the skull. The bandana fits the fuller neck and curves around its cross-section as the view becomes more overhead. The fabric and both tip roots use the same projection. The rear capture shows the fitted collar on the left and the exposed neck on the right.

The native review captures all 32 authored angles and both turn orders with and without the bandana. The engine regression checks the exposed neck width through the turns. Visual approval remains open.

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_snake_head_only.gd --audio-driver Dummy
```

Use the outside-sandbox launcher on macOS for the native capture.
