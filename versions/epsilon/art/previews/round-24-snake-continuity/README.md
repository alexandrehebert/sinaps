# Snake v5 head and tail continuity

[Motion replay](snake-continuity-v5.mp4) · [First turn blend](route-0-head-blend-v5.png) · [Opposite turn blend](route-1-head-blend-v5.png) · [Six-cell tail](length-6-tail-fit-v5.png) · [Native readback](native-checks-v5.json)

The head transitions between neighboring direction paintings over roughly 22 degrees. Both paintings use the same skull axis and head anchor. The shader combines color and opacity in one draw, keeping the view blend consistent through the midpoint and leaving the source paintings intact.

The tail switches gradually into the body skin while still on the tail mesh. The body texture starts 16 pixels inside the repeat, so both meshes sample the same column at their shared edge and the blend clears the texture wrap. The tail keeps its original taper.

The native check compares pixels immediately before and after all 16 direction boundaries on both turn orders. It checks the opaque center of the tail join at one, three and six cells. Visual review and gameplay verification remain open.

## Reproduce

Launch outside the restricted macOS sandbox.

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_snake_continuity.gd --audio-driver Dummy -- --record
```
