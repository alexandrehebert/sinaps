# Foxtrot artwork direction

Foxtrot's Sluice is a warm, tiled ruin built around an olive snake with
dark ink, gold diamonds, a saffron scarf and cream scutes. Use the native
continuous board as the working color and scale reference. Forage can be
bright and organic. Mechanisms use repeated stonework, readable geometry
and small accents that communicate their current state. [Native board](review/sluice-mechanisms-v1/board-native.png) · [Forage shapes](review/sluice-forage-v2/forage-sprites-on-tiles.png)

Sea of Stars is a reference for sculpted pixel clusters, warm light against
cool shadow, and readable fantasy architecture. Foxtrot uses its own
stone shapes, props, emblems and palette. [Sabotage Studio press kit](https://sabotagestudio.com/presskits/sea-of-stars/)

## Prior SINAPS versions

| Version | What to carry forward |
| --- | --- |
| Alpha | Portal entry and exit are distinct roles attached to cells. A foreground portal piece handles the visible entry or exit. [Alpha renderer](../../alpha/client/scripts/snake.ui.js) |
| Beta | Separate entry, exit and body-transition sprites make the opening and the travelling snake distinct drawing problems. [Beta portal sprites](../../beta/static/sprites/) |
| Charlie | Level data carries portal identity and cell coordinates alongside routes and obstacles. Register the art to a stable cell independently of its outline. [Charlie level model](../../charlie/src/level.ts) |
| Delta | Keep the foreground lip available as a separate draw region and treat the old bounding-box pivots as inspection aids. [Delta art kit](../../delta/assets/README.md) |
| Epsilon | Use idle, warning, active and retreat poses. Link the switch and gate by a diamond, distinguish the portal pair by circle and triangle, and keep the exit's double chevron. Layers share a measured threshold. [Epsilon mechanism pack](../../epsilon/art/previews/round-19-preproduction/mechanisms/README.md) · [Epsilon design](../../epsilon/GAME-DESIGN.md) |
| Zeta | Review a pair of portals, a linked switch and gate, and a clearly warned hazard together at intended grid scale. [Zeta campaign plan](../../zeta/PLAN.md) |

## Grid and palette

- Draw and check at **one texture pixel per native viewport pixel**. The
  board uses a **62 px grid** in a **528 × 568** viewport. Use nearest-neighbor
  integer enlargement for presentation.
- Use the [shared silhouette shader](../game/sluice/presentation/materials/sluice_outline.gdshader)
  for the snake, bandana, forage and mechanisms. Its two-tone rim spans two
  pixels inside and two outside a straight edge. Keep the tongue's narrow
  paint visible by placing both ink bands outside it. Check each registered
  pose and animation frame at native scale.
- Anchor food by its main visual mass. Anchor floor mechanisms by the center
  of the fixed mount. Anchor gates and portals by the center of their ground
  threshold. A leaf, smoke plume or lintel can reach into a neighboring
  cell while the anchor stays fixed.
- Use a warm near-black perimeter and a readable upper-left light. Shift
  terracotta objects toward plum or charcoal in shadow, then use ochre and
  cream to pick out bevels. Keep moss olive to tie the objects to the snake.
  Reserve saturated teal and ember for energy and amber for warnings.
- Express state with geometry as well as color. A pressed plate drops into its
  rim. A gate clears the gap. A spike warning raises the corner catches before
  the tall spikes appear. Open portals have an interior ripple and a dark core.
- Keep front-facing ground thresholds horizontal. The published arches face
  screen-down. Future orientations need their own light and occlusion checks.

## Sluice mechanism dimensions

| Family | Native art and placement |
| --- | --- |
| Floor traps | 53–56 px wide. The base fits one 62 px tile. Spikes, jaws and steam may rise above the mount. |
| Switches and plates | One tile. The bracket plate changes depth, and the diamond switch shares its mark with the gate. |
| Bridge and groove | The deck places one tile wide by two long. Its extended drawing is 111 px tall. The rolling groove uses two cells across. |
| Waygates and exit | 148–158 px wide and 119–124 px tall. Allow three cells across and keep the approach clear. The registered threshold is 88 px wide against the down-facing head's 82 px opaque width. |
| Gates | The diamond gate has an 88 px clear opening at its open threshold. The water lock is a separate one-cell wall-and-water control. |
| Scenery | Size a prop by its role. The key is 38 px wide, floor objects generally fit one tile, and the low wall spans two. |

The player joystick uses a muted olive ring and grip with the shared two-tone
silhouette ink. Both shapes are translucent, and the ring leaves the board
fully visible at its center.

The atlas manifest uses **176 × 144 px** frames with a **[88, 112]** anchor.
For arches, the threshold records an 88 px span and a front rectangle.
The complement above that rectangle is the rear draw region. Static teal and
ember masonry is shared between its four energy poses. The gallery displays
registered art and sample placements. Portal travel, clearances for moving
cloth and shadows, hazard timing, collision, and switch logic belong to a
gameplay integration pass. [Atlas and review guide](review/sluice-mechanisms-v1/README.md)
