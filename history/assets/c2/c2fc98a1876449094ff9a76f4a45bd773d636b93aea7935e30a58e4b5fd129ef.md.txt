# Snake v6 head turns

[Native replay](snake-head-turn-v6.mp4) · [All 16 transition close-ups](all-turn-boundaries-v6.png) · [Pixel readback](native-checks-v6.json)

V5 blended the colors of two unwarped head drawings. The eye and muzzle could still occupy two distinct locations in the same frame. V6 registers the muzzle, both eye sockets, lower jaw and crown across the eight paintings. Each intermediate angle moves those points first, then maps each source painting onto the resulting pose. The skin scales move with the face and the rear stays attached to the neck.

The eight original paintings supply the texture and remain exact at their authored headings. The intermediate poses are generated continuously by the rig. Adjacent paintings contribute color and opacity on the shared pose, including where an eye comes into or goes out of view. The render check covers both turn orders and compares each midpoint with the same pose rendered without deformation.

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_snake_head_turn.gd --audio-driver Dummy -- --record
```

Run the graphical capture through the outside-sandbox launcher on macOS. Artistic approval and gameplay steering remain open.
