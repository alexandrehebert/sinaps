# Game references and cloth workflow — study v5

Alexandre rejected the current bandana appearance. The two supplied North views show a green break between the collar and triangular tab, an oversized knot and a flat strap. The v4 exporter produces 32 affine rasterizations of the same three crops, not 32 individually drawn assembled garment fits. Its upper knot crop also contains old collar paint. Stable roots and visible parts do not establish convincing cloth.

## Visual references

- [Pokémon Mystery Dungeon: Rescue Team DX — Nintendo](https://www.nintendo.com/en-gb/Games/Nintendo-Switch-games/Pokemon-Mystery-Dungeon-Rescue-Team-DX-1695693.html): official character artwork shows compact triangular neck cloth. Use this as a reference for a recognizable folded garment and proportion. DX uses 3D characters; this is not evidence of a pixel-sprite implementation or its internal rig.
- [Hyper Light Drifter — Heart Machine](https://www.heartmachine.com/hyper-light-drifter): official gameplay stills and trailer show readable red cloth at a small pixel scale. The useful visual lesson is a clear silhouette and grouped color planes. Its cloak is not Charlie's bandana, and the game page does not document its implementation.

These are visual interpretations of official media, not claims that either studio used our proposed pipeline. No third-party game asset is copied into the generated cloth.

## Documented production tools

- [Aseprite sprite structure](https://aseprite.org/docs/sprite/) documents layers, timed frames and a painted cel at each layer/frame intersection. This supports drawing each complete pose, then keeping the cloth on a registered layer. [Layer export](https://aseprite.org/docs/cli/) supports exporting those layers separately.
- [Spine slots](https://en.esotericsoftware.com/spine-slots/) documents bone-parented attachments and independent draw order; only one attachment per slot is shown at once. This supports the alternative of rigged cloth images with deliberate front/back composition. It does not automatically solve drawing, neck fit or cloth shape.

## Proposed approach for Charlie

Author the garment on the actual snake pose before extracting cloth. Establish the East and North designs first. Keep a continuous coral junction from the wrap into the flank triangle, a curved hem and one compact knot on the opposite side. Use the same painted pixel scale and plum contour as Charlie, with a restrained gold mark. Once the appearance is accepted, extend the assembled design through directions on shared canvases and stable neck anchors, and check the actual animation. Preserve the flexible neck; do not restore a rigid painted head/neck unit.

Image generation supplies a visual study. It does not supply registered production frames, exact original anatomy preservation or evidence of stable motion. The new study does not replace the live v4 renderer. Artistic acceptance and any later runtime implementation remain open.
