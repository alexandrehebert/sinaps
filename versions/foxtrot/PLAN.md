# Foxtrot plan

Foxtrot's current playable build is the five-level Forest campaign. The
[README](README.md#current-godot-build) is the reference for the level order,
controls and launch paths. The [scene catalog](game/sluice/sluice_scene_flow.gd)
owns campaign order and navigation.

## Open work

| Area | What remains |
| --- | --- |
| Mobile and low-power performance | Foxtrot Visual QA verifies 60 FPS release evidence on the oldest supported Android phone, iPhone, and low-power computer. Include the portal routes and portrait gameplay. [Frame-budget check](VERIFICATION.md#60-fps-release-check) |
| Gameplay art review | Check new or changed art in its full map, then review the registered states at 1× and in motion. For shared snake layers, also review the affected Debug turns. [Art direction](art/ART-DIRECTION.md) · [Native turn captures](README.md#capture-and-review-the-current-artwork) |

## Campaign maps

First Bites, The Key, Portal Crossing, Vortex Riff, and Threefold Gate form
the Forest group. The existing route geometry, keys, portals, and pressure
plates use their original cells. The [populated Forest paintings](art/source/full-maps/forest-campaign-painted-v1/README.md)
supply the distinct landmarks. The Key, Portal Crossing, Vortex Riff, and
Threefold Gate use standalone scenery from the
[Forest kit](art/source/full-maps/forest-kit-v1/README.md).
Portal Crossing spans a woodland river. Vortex Riff traverses
two shelves separated by a precipice. Threefold Gate is a woodland sanctuary with three pressure plates.
The current First Bites Forest kit uses rooted foliage sway.

Switchyard, Tidebreak, Canopy Bends, and Jade Galleries are parked for later
biome groups. Their scenes and artwork stay in Foxtrot for direct development
checks. The sandstone, ice, lava, and Temple art remains in the
[full-map artwork index](art/source/full-maps/README.md).

## Prototype history

The [milestone record](archive/MILESTONES.md) covers Moonwell, the turn
studies, the animation factory and the first ambience brief. Archived scenes
and their launch commands are in the [prototype archive](archive/README.md).
