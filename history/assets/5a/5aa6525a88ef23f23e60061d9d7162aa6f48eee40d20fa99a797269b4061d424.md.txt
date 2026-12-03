# Charlie rear skull and collar fit v10

[Paired rear close-up](rear-neck-fit-v10.png) · [Dressed directions](directions-bandana-v10.png) · [Bare directions](directions-bare-v10.png) · [Clockwise turns](route-0-turns-v10.png) · [Counterclockwise turns](route-1-turns-v10.png) · [Native readback](native-checks-v10.json)

In rear views, the body texture continues over the center of the skull socket, and the nearby neck colors blend toward the muted crown. The bandana opening uses a smooth geometric mask, and the collar sits closer to the skull in rear views. The source paintings and the approved East face are preserved.

```sh
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --script res://tools/pack_snake_bandana.gd
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_snake_head_only.gd --audio-driver Dummy
```

Run the native capture outside the restricted sandbox on macOS. Artistic approval remains open.
