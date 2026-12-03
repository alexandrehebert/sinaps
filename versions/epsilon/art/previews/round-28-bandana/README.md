# Charlie bandana turnaround v9

[Dressed and bare replay](bandana-turns-v9.mp4) · [Paired arena directions](directional-bandana-paired-v9.png) · [16 bandana directions](bandana-directions-v9.png) · [Original turnaround sheet](../../source/round-28-bandana/turnaround-16-v1.png) · [Exact image prompt](../../source/round-28-bandana/turnaround-16-v1.prompt.txt)

The new paintings redraw the collar folds, knot, short fabric tips and gold embroidery. The packer registers the opening of each painting, fits the transverse span to the neck and lets the skin show through the opening. Each pose uses the same neck-path attachment. The collar advances up to 6 px toward the skull in rear overhead views. The runtime samples adjacent drawings from the local neck tangent and confines secondary movement to the trailing fabric.

```sh
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --script res://tools/pack_snake_bandana.gd
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_snake_bandana.gd --audio-driver Dummy -- --record
```

The image generation reference is the [v8 rear-view comparison](../round-27-snake-collar/rear-neck-fit-v8.png). The native review covers [clockwise](route-0-bandana-v9.png) and [counterclockwise](route-1-bandana-v9.png) turns and records the [pixel readback](native-checks-v9.json).

Use the outside-sandbox launcher on macOS for native captures. Visual approval remains open.
