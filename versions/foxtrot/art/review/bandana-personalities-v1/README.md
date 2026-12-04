# Foxtrot snake personalities

[Selector portraits](selector-portraits.png) · [Sluice and Vortex Pass screenshots](in-game.png) · [Sprite coverage](coverage.json) · [Production plan](../../../animation/snake-personalities-production-plan.md)

The native-scale sheets show travel and all five feeding phases for the 16 head views. [Coral](coral-head-cels.png) · [Gold](gold-head-cels.png) · [Cyan](cyan-head-cels.png) · [Ivory](ivory-head-cels.png)

The regular gameplay faces use a plain cream muzzle. The eyes and brows carry the expressions, and the mouth appears for feeding and when a snake grips the key.

| Snake | Game artwork | Selector portrait and exact ImageGen prompt |
| --- | --- | --- |
| Coral | Moss, dark saddles, freckles, a raised brow and a cheeky one-sided squint. | [Portrait](../../source/sluice-selector-portraits-v1/coral.png) · [Prompt](../../source/sluice-selector-portraits-v1/coral.prompt.txt) |
| Gold | Existing Charlie art with an even, open amber gaze. | [Portrait](../../source/sluice-selector-portraits-v1/gold.png) · [Prompt](../../source/sluice-selector-portraits-v1/gold.prompt.txt) |
| Cyan | Blue slate, broken pale chevrons, a low crown and sharply angled eyelids. | [Portrait](../../source/sluice-selector-portraits-v1/cyan.png) · [Prompt](../../source/sluice-selector-portraits-v1/cyan.prompt.txt) |
| Ivory | Lavender, fine speckles, a rounded crown and heavy rounded lids. | [Portrait](../../source/sluice-selector-portraits-v1/ivory.png) · [Prompt](../../source/sluice-selector-portraits-v1/ivory.prompt.txt) |

The [design lineup](lineup.png) and the [Coral](../../source/sluice-coral-v1/turnaround.png), [Cyan](../../source/sluice-cyan-v1/turnaround.png) and [Ivory](../../source/sluice-ivory-v1/turnaround.png) turnarounds guide the pixel edits. Gold’s registered head, feeding, defeat and body canvases supply the runtime geometry. Coral, Cyan and Ivory each have 102 separate raster assets. The existing cream strip fills the remaining core slot. All profiles share the registered cloth and dye masks, key overlays, muzzle anchors, body rig, shadows and portal effects. The repainted crowns, expressions and back strips keep the lower registration stable so those layers still fit.

From the repository root, run the following with Python 3.9+ and Pillow to rebuild the game sprites and portraits.

```sh
python3 versions/foxtrot/tools/art_pipeline/prepare_snake_personalities.py coral gold cyan ivory
```

The [personality check](../../../tests/check_snake_personalities.gd) passed in the project and the exported player pack. It covers selector portraits, registration, both levels, feeding, holding the key, defeat and restart. The project run also checks all eight Debug routes. A separate headless run took each character through both portals, key pickup and door completion. The screenshots are from the local Foxtrot Web export rendered in headless Chrome. Frame-by-frame visual review of every portal and defeat transition is pending.
