# Sluice forage v1

[All 24 cels on Sluice tiles](forage-on-tiles.png) · [Insect loops captured in Godot](insect-idles.gif) · [Native player-pack frame](scarab-in-game.png)

[Gameplay 1 · Fruits and scarab](forage-01-fruits-and-scarab.mp4) · [Gameplay 2 · Mushroom, moth and fruit](forage-02-mushroom-moth-and-fruit.mp4) · [Gameplay 3 · Forage and cricket](forage-03-forage-and-cricket.mp4)

The three 60 fps clips follow one recorded route through the exported player.
The capture sets pickup locations along the route so the snake can collect
all 15 in order on camera. The clips display the native viewport at 2×.

Foxtrot's continuous Game starts with a crabapple. Each collection advances
through 15 items in a fixed rotation, including a jade scarab, plum moth and
amber cricket. Each insect uses four drawings at a registered body anchor.
The poses loop in place during play and hold on pause.

The art takes its dark perimeter, compact colored shading and warm light
from the live Sluice board and snake. Fruits use stronger accent colors so
they read at a glance against the terracotta. Each food sprite's longest edge
is 39 native pixels on the 62-pixel tiles. The insect poses share their scale
and body anchor within each species.

Two original ImageGen outputs and their exact prompts are archived here:

- [Food sheet](../../source/sluice-forage-v1.png) · [Prompt](../../source/sluice-forage-v1.prompt.txt)
- [Insect sheet](../../source/sluice-forage-insects-v1.png) · [Prompt](../../source/sluice-forage-insects-v1.prompt.txt)

The [preparation script](../../../tools/art_pipeline/prepare_sluice_forage.py)
cuts the sheets along transparent gutters, snaps the alpha edges, scales with
nearest-neighbor sampling and packs 48 × 48 px frames into the
[runtime atlas](../../../game/sluice/art/sluice-forage-v1.png). The first three
rows contain food in source order. The last three rows contain the scarab,
moth and cricket, four poses each. Run the script with Python and Pillow
to regenerate the atlas.

Godot 4.6.3 passed all eight Debug route checks, the Game and F1 transitions,
and the isolated Foxtrot Player pack smoke check. The pack check verified
collection, growth, a rendered scarab pose change, pause and restart.
