# First Bites · newly drawn Forest kit

[Open the sprite library](atlas.html) · [Approved painting and native Godot capture](review/comparison.png) · [Live standalone Godot scene](http://127.0.0.1:60410/) · [Editable scene hierarchy](hierarchy.md)

The painting guided the layout and visual review. The art generator draws on empty canvases from locally authored shapes. It has no image-loading calls. The assembly reads only PNGs drawn by that generator. The comparison program is the only build or review script that opens the approved painting. The rejected candidate and all historical sources were left in place.

## First Bites construction

First Bites is registered to a 1460 × 888 landscape. The 13 × 9 board starts at (327,165) with a 62 px pitch. Berries, pear and crabapple sit at (3,2), (9,2) and (6,6). Their cell centers are (544,320), (916,320) and (730,568). Each fruit is placed on the plinth’s offering surface, 10 native pixels below the center at the base of the silhouette. Charlie’s head sits at the starting cell (2,8), centered at (482,692). The north threshold is centered at x=730. Charlie is a newly drawn static scale study. The scene is an art workbench without gameplay.

The hero maple brings two large boles together over a separate doorway. Spreading roots, root flares, a claw fork, sweeping branches, rear foliage and crown fans are editable children. Its full silhouette extends above the northern camera edge. The complete tree and gate can be viewed on transparency in the atlas. The stone arch has individual voussoirs, stacked jambs, crossbeams and pegs. Each wooden panel carries its ring. Open the door with **G** in the isolated scene. [Hero assembly](review/first-bites-gate.png) · [Open gate](review/open-gate.png) · [Scene source](prefabs/first-bites-gate.tscn)

## Design and asset ownership

The [manifest](library.json) lists native width and height, pivot, named sockets, material, contact convention, animation owner and draw depth in each consuming assembly. Coordinates are native texture pixels measured from the upper-left corner. The drawing source uses a two-game-pixel grid. Nearest sampling, integer placement and uniform scale preserve it. Only placement variants use horizontal reflection. The three full tree forms have different branching geometry.

| Family | Construction, surface and motion |
|---|---|
| Clay and terraces | Four 124 px periodic clay tiles share a common boundary field. Fine interior marks vary. Sixty-two-pixel straight edges and inner/outer corners are independently rotatable. The light break, diagonal light, warm wash, drift and flakes have transparent edges. Place them independently of terrain repetition. [Ground study](review/ground-system.png) |
| Trees and foliage | The red fork, copper column and leaning tree each have a complete body. Branch-seat nodes attach distinct spreading, pendant or directional crowns. Leaves use broad scarlet, copper and plum planes. Upper-left edges take the warm light. A root or stone owns its local material edge; there is no silhouette dilation. [Full tree forms](review/prefab-selection.png) |
| Understory | Bracken has divided fan blades, sickle fern has longer swept fronds, grasses use narrow blades, and asters have separate flower heads. Sumac makes a low red shrub. Detached leaf clusters sit flat. Optional wind bends standing tips and crown pixels. Soil, wood, fallen leaves and shadows stay fixed. |
| Wood and stone | Warm lit bark (#B44E29) transitions into umber (#51221C). Root flares and exposed toes attach to the bole independently. A forked windfall has an exposed end grain. Rocks include a high ochre boulder, a split wedge and a low skerry, with ochre facets and localized moss. |
| Altars and gate | The offering bed, beveled cap, tufts and optional litter are separate. Near-black detail is reserved for recesses and joints. Gate panels translate behind an aperture and keep their brass rings through the moving hinge nodes. |
| Future Forest interfaces | The stream has three contour sections, water fill, a separate glint, reeds and a skerry. The ravine has three cliff profiles and a deep fill. Their extent can be extended using the next-section socket. The sanctuary has two votive uprights, an offering plinth and a trigger with raised and active inserts. The plate owns its 2 px depression. These are interface specimens. They do not constitute a finished river map or an approved sanctuary. |

All cast contacts in the assembled scene are generated geometry beneath a corresponding assembly. Moving or hiding the parent carries or removes that contact. There are no shaded cutout textures from another scene. A few naturally shadowed material facets belong to the sprites themselves.

## Visual checks and limits

The comparison uses the entire Godot frame without exclusions, including the freshly drawn Charlie and fruit. No complete RGB triplets match exactly. Across the frame, mean absolute channel error is 20.27 on a 0–255 scale; 49.08% of pixels are within 16 levels in every channel. All comparison pixels have the same origin and scale. The result has the original placement pattern and a quieter middle, while the crown tiers and bark ridges have a more regular rhythm than in the painting. The stones have sharper facets, the gate arch and altar bevels differ, and the broad clay light lacks some of the painting’s depth. The character and pickup silhouettes also differ. [50% overlay](review/blend.png) · [Absolute RGB difference](review/difference.png) · [Measured regional differences](review/comparison.json)

In the running scene, **F2** opens a relocation study, **F3** moves the complete brook grove, and **F4** hides or replants it. The neighboring ravine and sanctuary remain in place. The tree, log, fern, flowers and generated shadows move together. Compare a vacated footprint directly with the same ground after removing the grove. [Relocation evidence](review/relocation.webp) · [Ground after removal](review/lab-vacated.png)

Each of the 16 pairings of clay variants changes by at most one RGB level across the join. All 18 same-material joins across the three stream and three ravine profiles have matching end rows. The engine check loads every prefab, exercises gate travel, swaps the sanctuary insert, and enables and disables wind. The capture is a visual verification at device pixel ratio one. Sustained FPS was not measured. [Join checks](review/checks.json) · [Engine checks](review/engine.json) · [Browser environment](review/capture.json)

## Reproduction

Run from the repository root. These commands regenerate only this candidate and a fresh temporary Godot project.

```sh
R="$PWD/versions/foxtrot/art/source/full-maps/forest-drawn-candidate"
PY="$PWD/versions/foxtrot/.venv/bin/python"
export PYTHONDONTWRITEBYTECODE=1
"$PY" "$R/draw.py"
"$PY" "$R/assemble.py"
"$PY" "$R/gallery.py"
"$PY" "$R/ground.py"
W=$(mktemp -d /private/tmp/foxtrot-drawn.XXXXXX)
"$PY" "$R/stage.py" "$W/project"
export GODOT_BIN="$PWD/versions/epsilon/.tools/Godot.app/Contents/MacOS/Godot"
"$W/project/tools/Launch-foxtrot.command" --headless --editor --import --quit
"$W/project/tools/Launch-foxtrot.command" --headless --script res://verify.gd
mkdir "$W/web"
"$W/project/tools/Launch-foxtrot.command" --headless --export-release Review "$W/web/index.html"
"$PY" -u "$R/../first-bites-copper-maple-phase2-proof/review/revision-02/serve.py" "$W/web" > "$W/origin" &
while [ ! -s "$W/origin" ]; do sleep 0.1; done
export PLAYWRIGHT_MODULE=/Users/axoune/Projects/axoon/bookloop/node_modules/.pnpm/playwright@1.64.0/node_modules/playwright
node "$R/capture.cjs" "$(head -1 "$W/origin")" "$R/review"
"$PY" "$R/compare.py"
"$PY" "$R/check_move.py"
```
