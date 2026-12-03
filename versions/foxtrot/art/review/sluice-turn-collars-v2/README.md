# Sluice turn collars v2

[Reported poses before and after](reported-poses.png) · [All eight turns in Debug and Game](all-inbetweens.png)

[Quarter-speed Game reel](all-eight-turns-quarter-speed.mp4) · [All eight turns looping together](all-eight-turns-loop.gif)

The 32-second reel shows one turn every four seconds in the order below. It
keeps the live Game motion and pairs the full board with a 3× crop of the
head and neck.

Down → Left, Down → Right, Right → Down, Left → Down, Left → Up,
Right → Up, Up → Left, Up → Right.

The native crops show the bandana against the cream jaw and neck. Debug uses
guides and wobble off. Game uses its normal motion. The last column shows the
underlying join with the bandana hidden in Game.

| Pose | Collar change |
| --- | --- |
| Up → Left at 67.5° and Left → Up at 22.5° | Widened the rear wrap beside the tie and lowered the front edge to the jawline. |
| Right → Down at 22.5° | Raised the cloth behind the jaw, extended the front edge under the muzzle, and removed detached pixels near the tie. |
| Down → Left at 22.5° | Lowered the wrap along the cream jaw and retained the left-side tie. |

The other inbetweens have individually traced collar edges. Both the cloth
and dye layers use the same pixel registration. The preparation scripts are
[Right → Down](../../../tools/art_pipeline/prepare_right_down_head_poses.py)
and [the remaining poses](../../../tools/art_pipeline/prepare_turn_inbetweens.py).
