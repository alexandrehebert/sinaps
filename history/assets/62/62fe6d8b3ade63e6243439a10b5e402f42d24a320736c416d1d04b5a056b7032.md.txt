# Snake v4 turn fit

[Approved source, v3, and v4](approved-v3-v4-comparison.png) · [Dressed/bare replay](skin-cloth-comparison-v4.mp4) · [Full arena replay](snake-motion-v4.mp4) · [Dressed turn](route-0-turn-3-v4.png) · [Bare turn](route-0-turn-3-bare-v4.png) · [Native checks](native-checks-v4.json) · [Godot suites](godot-checks-v4.txt)

The comparison shows the approved static source on the left, the v3 runtime pose in the center, and the v4 runtime pose on the right, at the same arena scale. V4 draws the source skull at 85% scale. Its axis runs from a neck seat to the head anchor. The skin ribbon tapers under the skull and carries the collar through the same bend. The two cloth tips stay rooted throughout the turn.

Native macOS captures cover both turn orders, bare and dressed skin, one-, two-, three-, and six-cell lengths, feeding, pause and stopping. The skin comparison at a fixed pose excludes pixels covered by either head painting. The held-tail growth check samples material as the neck advances away from it. Artistic approval, gameplay steering and real-device checks remain open.

## Reproduce

Launch outside the restricted sandbox on macOS.

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon \
  --script res://tests/capture_snake_approved_head.gd --audio-driver Dummy -- --record
```

The review captures are saved here. The recording writes native frames and a paired dressed/bare sequence to `/tmp/sinaps-snake-motion-v4` and `/tmp/sinaps-snake-motion-v4-comparison`.
