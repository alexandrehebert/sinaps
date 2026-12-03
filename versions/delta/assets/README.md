# SINAPS Delta Art Kit

Delta is a legacy sprite prototype with a grayscale body palette, a separately colored face, optional bandanas, and modular body pieces. The approved Twilight Forest appearance and bandana customization direction for subsequent versions are documented in Epsilon. [Approved reference](../../epsilon/art/previews/round-17-arena/reference-pose/comparison-v10.png)

## Sheets

| Sheet | Frames | Contents |
| --- | ---: | --- |
| [Snake master](sprites/snake-master.png) | 32 | Head expressions, straight and corner pieces, necks, tails, digestion and death pieces, and whole snakes of one to three cells. |
| [Whole states](sprites/snake-full-states.png) | 16 | Short and long snakes, bends, coils, feeding, digestion, injury, and death poses. |
| [Bandanas](sprites/bandanas.png) | 32 | Coral, gold, cyan, and ivory overlays in four directions, with alive and dead variants. |
| [World and effects](sprites/world-and-effects.png) | 32 | Legacy collectibles, walls, portals and their foreground lips, and effect frames. |

Read each PNG's sibling JSON for exact source rectangles. Its pivots are bounding-box centers. Production assembly would require verified attachment points, matching port widths, and a uniform logical scale. For inspection or prototyping, use nearest-neighbor sampling and an alpha cutoff of 128 for faint fringes. Use the modular pieces for changing body lengths and the complete poses as state references.

## Legacy palette helper

`recolor.mjs` exports `createRecoloredAtlas` and four sample palettes. The transform takes four `#RRGGBB` shades ordered from darkest to lightest, preserves the eyes, mouth, tongue, and ink, and applies to the grayscale snake sheets. Cache each recolored atlas after decoding the input image. [Palette helper](recolor.mjs)

## Assembly references

The heads and complete poses face east. Clockwise rotations produce south, west, and north. Tails point west before rotation, the canonical neck is vertical, and the canonical body corner connects west to south. Find the art mapping and the prototype cases for short lengths, growth, collisions, wrapping, and clipping behind a portal lip in the coverage data. Derive body connections from consecutive path cells. [Coverage](coverage.json)

Blink, tongue, bite, digestion, and collision frames are available as still poses. Movement along the body, interpolation, masking, and playback timing belong to the consuming renderer. The kit has no integrated game or validated seam registration.

Original generation requests and alpha and crop checks are saved alongside the source art. [Original prompts](source/prompts.json) · [Revision prompts](source/revised-prompts.json) · [Validation data](source/validation.json)
