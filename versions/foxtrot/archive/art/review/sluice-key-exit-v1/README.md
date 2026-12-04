# Sluice key and exit

[Vortex Pass lock animation](key-and-door-insertion.mp4) · [Closed-mouth sprite sheet](key-and-exit-native.png) · [Earlier gameplay with a close-up](key-and-door-determined.mp4)

These captures show the first key and door design. The current game and Debug
preview use the [mechanisms v2 key and exit](../../../../art/review/sluice-key-exit-v2/README.md).

The cast brass key has a slim shaft for Charlie to grip. The bit points along
each of the sixteen straight and turning poses. The sandstone exit
uses the existing double chevron, with a bronze shutter and a visible
keyhole. The open state exposes the walkable threshold. The masonry and
outer edge stay fixed across both states.

## Godot placement

The [placement manifest](../../runtime/key-exit-v1/placement.json)
uses native pixels and top-left texture coordinates. Use nearest filtering.
The sprites already have a warm outline.

| Sprite | Placement |
| --- | --- |
| [Floor key](../../runtime/key-exit-v1/key-pickup.png) | Subtract the pickup anchor from the cell center. The painted key is 38 px wide. |
| [Locked door](../../runtime/key-exit-v1/door-locked.png) and [open door](../../runtime/key-exit-v1/door-open.png) | Both use a 176 × 144 canvas and the same threshold anchor at (88, 128). Allow three cells across. The doorway faces screen-down. Use the front region as an atlas crop above Charlie if he crosses the open threshold. |
| [Carry overlays](../../runtime/key-exit-v1/carry) | Draw each overlay on the relaxed head cel at its origin plus `top_left`. A short lip crease frames the shaft in front and side views. The key bit projects past the muzzle in rear views. |

In play, Charlie opens his mouth on approach and closes his lips around the
shaft as he lifts the key. The carry pose keeps his blink animation. At the
locked doorway Charlie stops, leans into the lock and rattles the key. The
shutter opens and he resumes moving through the doorway.

While carrying the key, Charlie raises his right brow and lowers his upper
lids toward the nose for a focused look.

## Sources

- [Key image](../../source/sluice-key-exit-v1/key.png) · [Exact prompt](../../source/sluice-key-exit-v1/key.prompt.txt)
- [Exit-door sheet](../../source/sluice-key-exit-v1/exit-door.png) · [Exact prompt](../../source/sluice-key-exit-v1/exit-door.prompt.txt)

The source images were made with built-in ImageGen.
