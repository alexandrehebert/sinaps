---
name: foxtrot-campaign-design
description: Design or substantially rework a playable Foxtrot campaign level, including mechanic progression, layouts, portal routes, and growth or exit puzzles. Validate the layout before commissioning final artwork.
---

# Foxtrot campaign design

Read the [campaign progression](../../../README.md#current-godot-build) and the [scene catalog](../../../game/sluice/sluice_scene_flow.gd). Find what the player has already learned, then state what this level asks them to notice, decide, and do. Tie difficulty to the layout or mechanic. For example, introduce a required vortex with a visible destination before combining vortex travel with a scrolling camera and a longer snake.

1. **Lay out the decisions on the grid.** Mark the spawn and heading, blocked cells, pickups, mechanism triggers, portal endpoints and permitted entry directions, and the exit approach. Trace the whole body through tight turns and thresholds. For a growth puzzle, count the occupied cells along the route and account for growth arriving over successive moves.
2. **Play a greybox using the live movement and objective code.** Keep a reproducible winning route with its starting state and seed if it uses randomized placements. Verify through the exit or victory handoff. Play at least one likely mistake, such as missing a key, approaching a portal from the wrong side, or reaching the plates without enough length. Check what the player sees and how they can recover or restart. Script the winning route in the relevant [campaign check](../../../VERIFICATION.md#pick-checks-for-the-change) when adding a level or changing a core objective.
3. **Check what the player can infer while moving.** Review the level through the player launch path. Where the camera scrolls, check that the next decision is readable and that the minimap or terrain makes an off-screen destination or body segment understandable. Review phone framing and touch steering when route timing or available space matters. Record one adjustment or unresolved playtest observation with the route evidence.
4. **Hand the playable footprint to art.** Apply the [full-map art skill](../foxtrot-full-map-art/SKILL.md) before designing new in-map assets. Include the actual anchors and clearance in the populated composition. Re-run the winning route and the mistake after integration because the final composition can obscure a cue the greybox made obvious.

**Threefold Gate example.** Prove that Charlie can grow enough for his body to occupy all three plates together and still turn into the exit. Try crossing the plates while short. The shutter should stay shut and the player should be able to see which plates are active. Check the visual cue and opportunity to recover alongside the [scripted puzzle assertions](../../../tests/check_biome_campaign.gd).
