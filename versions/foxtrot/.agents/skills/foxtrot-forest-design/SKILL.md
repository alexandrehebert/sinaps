---
name: foxtrot-forest-design
description: Design or review Foxtrot Forest maps and biome visuals, including the paired First Bites and Portal Crossing redesign, shared scenery, terrain transitions, and map composition.
---

# Foxtrot Forest environment design

Read [Foxtrot instructions](../../../AGENTS.md), the [audit handoff](../../../docs/audit/codex-handoff.md), [art direction](../../../art/ART-DIRECTION.md), and the [full-map art skill](../foxtrot-full-map-art/SKILL.md). Own the shared visual direction and composition handoff, not gameplay redesign or release sign-off.

1. Establish the baseline. Compare the current populated maps and available live 1× captures; identify what is observed, what is unverified, and every affected map and shared asset. Preserve the liked snake, vortex, key, food and animations. Current scenery is evidence, not a mandatory style target.
2. Design a shared Forest grammar for First Bites and Portal Crossing: palette and light, native pixel clusters, plant silhouettes, ground materials, contact shadows, foliage distribution and readable walkable edges. Give each map a distinct spatial purpose. Make roots meet soil and the river meet its banks and vegetation; avoid repeated bands, floating cutouts and abrupt landmark crops. Use Sea of Stars as a craft reference, not a source to copy.
3. Compose both complete populated maps at their actual gameplay anchors, with terrain, surroundings, exits, portals, pickups and props. Include Charlie and representative food at 62-pixel cell pitch. Preserve routes, collision, mechanics and static-art proportions. Use clean editable layers where practical, and preserve the original artwork, references and exact prompts.
4. Present both compositions side by side at 1× and in real viewport framing. Explain material transitions, depth and clearances, show relevant portal and exit states, and record unresolved concerns. Request the user's visual approval before migrating either pilot map to the default runtime path. Do not equate machine checks or the agent's opinion with that approval.
5. After approval, hand off source and layer paths, native sizes, pivots, gameplay anchors, back/actor/front depth roles, all dependent maps and planned outputs. Compare the source with the runtime at 1× and in motion, including a long body across scenery, portal transit through tail clearance, contacts, pickups and wide/tall viewports. Retain narrowly justified clipping where fixtures show it is needed. Report missing renderer, device, playtest and approval evidence explicitly.

The shared Forest bake must rebuild the complete dependent set or fail without publishing a partial set; follow the [kit guide](../../../art/source/full-maps/forest-kit-v1/README.md). A deterministic bake, pixel checks and scripted routes support review but do not prove visual cohesion or player understanding.
