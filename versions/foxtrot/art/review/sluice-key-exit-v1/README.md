# Sluice key and exit

[Native-scale preview](key-and-exit-native.png)

In full **Foxtrot Debug**, choose **Playback**, then use **Key and exit** to
switch between the floor pickup, Charlie carrying the key through the route,
and the open door. Use the playback controls to inspect any facing.

The cast brass key has a slim shaft for Charlie to grip. The sandstone exit
uses the existing double chevron, with a bronze shutter and a visible
keyhole. The open state exposes the walkable threshold. The masonry and
outer edge stay fixed across both states.

## Godot placement

The [placement manifest](../../../game/sluice/art/key-exit-v1/placement.json)
uses native pixels and top-left texture coordinates. Use nearest filtering.
The sprites already have a warm outline.

| Sprite | Placement |
| --- | --- |
| [Floor key](../../../game/sluice/art/key-exit-v1/key-pickup.png) | Subtract the pickup anchor from the cell center. The painted key is 38 px wide. |
| [Locked door](../../../game/sluice/art/key-exit-v1/door-locked.png) and [open door](../../../game/sluice/art/key-exit-v1/door-open.png) | Both use a 176 × 144 canvas and the same threshold anchor at (88, 128). Allow three cells across. The doorway faces screen-down. Use the front region as an atlas crop above Charlie if he crosses the open threshold. |
| [Carry overlays](../../../game/sluice/art/key-exit-v1/carry) | Hold the facing's bite opening cel and draw its matching overlay at the cel origin plus `top_left`. The key is clipped along the upper lip. For the five rear facings without an overlay, use the normal head with the key hidden by the muzzle. |

For play, reuse the bite approach and take the key on contact. Switch the
floor pickup to the held overlay at that moment, keep the blink layer, and
suppress tongue flicks while carrying. When Charlie reaches the exit's
approach cell facing the threshold, spend the key and switch the door to
open before he crosses. The door and pickup rule are ready for a gameplay
integration pass.

## Sources

- [Key image](../../source/sluice-key-exit-v1/key.png) · [Exact prompt](../../source/sluice-key-exit-v1/key.prompt.txt)
- [Exit-door sheet](../../source/sluice-key-exit-v1/exit-door.png) · [Exact prompt](../../source/sluice-key-exit-v1/exit-door.prompt.txt)

The sources were made with built-in ImageGen. To rebuild the sprites and
preview with Pillow installed, run [the packer](../../../tools/art_pipeline/prepare_sluice_key_exit.py)
from the repository root. It uses the current registered bite-opening cels.

```sh
python3 versions/foxtrot/tools/art_pipeline/prepare_sluice_key_exit.py
```
