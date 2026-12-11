# Vortex Riff · Windcut Ravine

[Populated painting](windcut-ravine.png) · [Playable boundary](review/boundary.webp) · [Grid and target centers](review/grid.webp) · [Live comparison](review/actor-comparison.webp)

This is a scenery proposal for Foxtrot’s existing Vortex Riff. The west shelf introduces the crooked pine and the blue mouth in a clearing of red maples. The pine leans over open air while the shale drops through several bands of violet haze. The east shelf opens onto quieter soil around the brass key. Three grooves above the northeast shutter repeat the curves of the wind-bent branches. Keep the dark shutter readable against the ridge as Charlie travels east. The nearby Portal Crossing already has a two-tier waterfall, so this ravine stays dry.

## Route and framing

The [fresh native capture](references/live-clean.webp) and [recorded layout](references/vortex_pass.json) come from Foxtrot’s actual Vortex Riff scene in a headless Chrome WebGL build. The 2730 × 876 review frame shows the full 36 × 7 board at its 62-pixel pitch. The normal gameplay camera follows Charlie. The [western approach](review/western-approach.webp) and [eastern gate](review/eastern-gate.webp) are design crops to judge what a player can read in a narrower frame.

| Landmark | Live cell, zero-based | Design intention |
| --- | --- | --- |
| Charlie and first forage | (2,3) and (5,3) | Leave open light ground and an immediate eastward read. |
| Blue entrance | (13,3) | Two inlaid arrows lead to the open mouth before the precipice. |
| Chasm | Columns 16–19 | Continuous drop with no ford or bridge. |
| Amber landing | (22,3) | Keep open ground to its east so Charlie can clear the mouth. |
| Key | (27,5) | The south-pointing carving draws the player off the landing row. |
| Shutter | (33,1) | Follow the lower eastward lane, then turn north into the ridge. |

Only the starting state is painted. The original scene still controls forage respawns, portal travel, camera motion, key collection, and shutter states. The generated characters and items are placement studies. Preserve the live ones for implementation.

## Registration and remaining work

The [generation references](references/forest-reference.png) sample all four Forest maps at native scale. The [composition guide](references/layout-reference.png) is the live route at half scale. The [exact prompt](prompt.txt) and original generated painting are preserved. To regenerate review layers, run the adjacent build_review.py with the Foxtrot Python interpreter. A single scale of 1.25 and translation of (33.5, 4) express painting coordinates in the native gameplay frame. The captured [runtime dashes](references/boundary-alpha.png) and cell guides remain separate from the painting.

The key and blue mouth register closely. The west cliff toes fall inside the last walkable column in places, and the east cliff leaves a visible sliver of floor on the blocked side. Repaint both rims against the actual dashes before collision integration. Pull foreground canopy clear of the bottom playable row. Snap Charlie, the amber center, the carvings and the shutter to their live anchors during layer assembly. Keep the existing 62-pixel pitch, 248-pixel gap and real gate opening. No camera, collision or gameplay files were changed.

The [carved-arrow sprite](review/arrow-sprite.png), [soil beneath it](review/arrow-ground.png) and [reassembled sample](review/arrow-assembled.png) test one separable contact prop. The source patch is 65 × 48 painting pixels with a ground pivot near (32,31). Split the rock ledges, distant haze, tree contacts and crowns into independently authored layers before a playable preview. This asset sample does not verify scenery depth, portal traversal with the new art, or release-device performance.
