---
name: foxtrot-full-map-art
description: Required by Foxtrot AGENTS.md when adding or changing an asset visible on a Foxtrot gameplay map, including doors, portals, forage, characters, scenery, terrain, and effects. Design in the full map before cutting runtime assets.
---

# Foxtrot full-map art

Read [Art Direction](../../../art/ART-DIRECTION.md#full-map-art-workflow) and the [current map artwork index](../../../art/source/full-maps/README.md).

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
