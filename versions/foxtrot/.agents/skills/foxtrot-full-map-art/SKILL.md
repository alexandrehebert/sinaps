---
name: foxtrot-full-map-art
description: Required by Foxtrot AGENTS.md when adding or changing an asset visible on a Foxtrot gameplay map, including doors, portals, forage, characters, scenery, terrain, and effects. Design in the full map before cutting runtime assets.
---

# Foxtrot full-map art

Read [Art Direction](../../../art/ART-DIRECTION.md#full-map-art-workflow) and the [current map artwork index](../../../art/source/full-maps/README.md).

Keep terrain free of props. Build scenery from independently placeable scenes with explicit pivots, draw order, contact shadows and animation owners. Never animate a flattened painting through a motion mask or color selection. Verify that hiding scenery reveals clean terrain and that wind moves only the intended sprites. Check visible fallen leaves both during wind and with their layer hidden. Follow the [Maple component guide](../../../art/source/full-maps/autumn-sanctuary-v1/maple-kit/README.md).

1. Find every affected map, including Biome Court variants that reuse an asset. Start from its current populated composition and confirm its grid, thresholds, positions, and lighting against the live scene at 1×. Treat it as a baseline, not a constraint to reproduce defective scenery. Preserve the liked snake, vortex, key, food and animations; show them and the actual gameplay anchors in design references and previews. Use legacy assets only when the user explicitly requests them.
2. Build the full populated composition first. Include playable terrain and surroundings, the exit, and every applicable portal endpoint, key, forage, puzzle control and map-specific prop at its real size and location. Apply this step even when only the scenery changes. Where an approved biome kit fits the design, compose its recurring pieces with the map layout before baking; a Forest redesign may develop a new kit. If generating new map-specific artwork, generate it in the full populated context. A clean terrain plate or a screenshot with sprites added afterward can support registration and verification. The primary source must be the populated composition itself.
3. Preserve the original, the exact generation prompt and references, and the new populated source under `art/source/`. Index this as the working composition before baking runtime layers. Extract and register individual layers after that. Keep clean background beneath moving art, preserve collision geometry and animation anchors, and fit the locked, active, and open states to the design.
4. Verify the pixel-art check and review the affected map in the rendered game at native scale. Compare source and baked landmarks across the map to confirm their proportions match. For changes to static scenery or display fitting, verify wide and tall viewports. Update the indexed in-game references for every affected map during the same change. Derive detail previews from those captures so the surrounding pieces match the live scene.

Use the movement grid to mark clearance and obstacle footprints. Include
Charlie and representative food at runtime size. Mark and measure at least
two familiar features in the populated map, then check their sizes after
registration and update the [map scale review](../../../art/source/full-maps/map-scale-review.md). Design the
surrounding district or landscape at the same time. Check where the materials
continue past the route and what physically blocks Charlie at each turn.
Register static scenery with one scale shared by both axes and a translation.
Repaint any misaligned wall, route edge, or doorway in the source composition
before baking. Mesh warps, perspective transforms, and per-axis scaling are
prohibited for static map registration.

For a new biome or substantial scenery redesign, assess production
feasibility alongside visual quality before calling the design
production-ready. Identify which materials and scenery families can be
shared, which landmarks and transitions must remain map-specific, and how
ground, moving pieces, actor-depth and foreground layers relate. Favor
readable native-scale pixel clusters and deliberate detail; do not make a
design flat or require tiles merely to make extraction easier.

For that redesign, prepare or refresh two labeled visual references before
generating or revising the populated maps:

- A compact 1× style board with actual game-rendered Charlie, bandana,
  representative food, key and portals beside representative terrain and
  foliage. Use the same 62-pixel cell pitch and preserve native sizes.
  Record the shared pixel-cluster, palette, lighting, outline and shadow
  treatment, including justified material-specific differences. Use the
  board as a generation reference, not as a promise of exact reproduction.
- A separate review atlas of the relevant existing assets, variants and
  animation states for the affected maps, using actual renders where effects,
  outlines or shadows matter. Label asset, state, scene, renderer and scale;
  document the scope and any missing or unverified variants or effects.
  Use multiple sheets or motion captures if necessary rather than shrinking
  individual assets or implying stills prove animation fidelity.

Keep both references with the version's art sources and record how to
reproduce or refresh them when their inputs change. Do not redraw protected
assets as atlas evidence. Compare the populated compositions and derived
runtime layers with these references at 1× and in motion where applicable;
correct scenery with deliberate native-scale authoring or repainting rather
than assuming downsampling creates consistent pixel art. Run existing pixel
checks and add focused checks for new measurable invariants when appropriate;
automated checks do not prove visual cohesion. Neither reference replaces the
required complete populated source or constitutes artistic approval.

After composing and preserving the complete populated artwork, build a small,
clearly labeled feasibility prototype derived from it, separate from the
default runtime path. Include clean ground beneath moving pieces, a
representative reusable scenery piece with clean alpha, contact pivot and
appropriate back/front depth, and a relevant terrain or landmark transition.
Show the shared piece in at least two affected map contexts when available,
beside the actual rendered snake at 1×. Check ground contact, seams, silhouette,
scale and a long snake passing on both sides; keep per-section clipping where
required. If layers cannot be reliably extracted from a flattened source,
author or repaint clean layers and underlying ground without altering the
preserved original. Record source-to-layer ownership, pivots, dependencies,
build steps and limitations. A still or proposed layer diagram alone is not
proof of runtime behavior; mark unavailable rendering and motion checks
unverified. Do not equate this prototype with the primary full-map source or
with user approval to integrate the pilot.

Design the surroundings and landmark continuations as part of the populated
composition for the supported portrait and landscape camera-visible areas.
Identify the agreed viewport range and camera limits, and review the full
visible area at those limits and while moving. Any repeated or extended
scenery must match the source's materials, lighting and landmark transitions;
do not hide gaps with unrelated floor, distort artwork, or make outside
scenery walkable. Report unspecified viewport targets and unavailable motion
or device checks as open rather than asserting complete coverage.

For every affected map, preserve the clean populated source and prepare a
separate annotated review of that same composition. Register a square 62
native-pixel grid from the actual board origin and layout, showing cell
centers, walkable and blocked cells, exit approach, portal and pickup anchors,
and relevant obstacle footprints and clearances. Use the actual session layout
and positions, including a recorded representative run for randomized
pickups; authored map rows are not the only source of board geometry. Record
the map, origin, scale, crop and run or seed so the overlay can be checked
against the scene. The grid guides gameplay placement, not a requirement to
snap every decorative feature to a cell.

Show the actual in-game dashed playable boundary on a registered review view,
including interior edges and exit clearance as applicable. Prefer a capture of
the game's boundary; if recreating it for a preview, compare it against a
matching live capture and label it unverified until matched. Do not equate the
rounded, inset dashed guide with the exact collision edges or paint it into
static terrain: the game renders it separately. Keep the grid and annotations
out of runtime art. Review both clean and annotated views at 1×, and correct
misplaced terrain and features in the source rather than warping the artwork.

Generated depictions of Charlie, food and other protected moving assets in the
populated source are illustrative, not proof of runtime fidelity. Preserve that
source and its prompt unchanged; also provide a separately labeled review
using actual game assets and effects, preferably rendered by Godot. A texture
cutout or flattened capture alone may omit runtime outlines, shadows or
animation; identify any such limitations. Compare the same pose, scale, camera
and relevant scene state against a fresh 1× game capture. Inspect the complete
head-to-tail silhouette, including a tapered tail, continuous head/body join,
head, body, bandana and food outlines, and their contact and cast shadows. Do
not mistake a cropped body or unexplained occlusion for a valid tail; where
scenery intentionally hides part of the snake, include an unobstructed
companion view. Review turns and motion as well as stills. If a matching render
or reference is unavailable, mark fidelity unverified, not approved.

For each populated-map review, compare outline thickness, color and visual
weight across Charlie's head and body, bandana, representative food and the
key. Provide labeled side-by-side details from actual game renders at 1×;
if an asset is absent from that map, capture it in a representative scene
at the same native scale. Inspect comparable straight edges as well as curved
silhouettes, noting the visible inner and outer ink bands where distinguishable.
Record observed native-pixel widths when measurable, the scene and renderer,
and any missing evidence. Compare the generated depictions separately with
these references: identify whether a mismatch is in the concept or already
exists in the runtime. Do not infer rendered thickness from shader settings
alone or rescale the details independently.

Require a coherent outline treatment and flag unexplained differences for
review; consistency does not require every asset to have the same measured
width when shape, contrast or legibility justifies a difference. If the
current runtime is inconsistent, present the finding and a proposed treatment
for user review rather than silently changing protected assets. An unavailable
or inconclusive comparison is unverified, not a passed consistency check.

Treat a thinner outline as a separate, explicitly labeled A/B experiment, not
permission to change protected runtime assets. Compare current and candidate
at 1× and in motion, including joins, turns, bandana, food, key, scenery depth
and portal states. Keep the existing runtime appearance until the user
approves an intentional change.

For pickups that move between runs, show a representative playable layout
and keep the bake clean under each exchangeable prop. For integrated gates,
register the closed and open art to the same approach centerline and sill.
For raised altars and plates, check Charlie and his shadow moving across them
on both axes. Use the [verification guide](../../../VERIFICATION.md) for
motion, overlap and renderer checks.

For campaign map style work, start with a single art board containing the
affected maps together with First Bites, The Key, Portal Crossing, and
Vortex Riff. Use the board as the shared design reference before refining
individual full-map sources. Compare material shading, shadow depth, and
the amount of detail beside Charlie at the same 62-pixel cell pitch.
For Forest redesign, also follow the [Forest design skill](../foxtrot-forest-design/SKILL.md):
review First Bites and Portal Crossing as a pair, including riverbanks,
ground contact, repetition, depth and gameplay readability. Get the user's
approval of both complete populated pilot compositions before migrating
either to the default runtime path. A bake or pixel check is not approval.
