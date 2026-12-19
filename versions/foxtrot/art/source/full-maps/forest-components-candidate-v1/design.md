# Copper maple · design and construction

## Three levels

1. **Primitives.** The manifest gives the physical pixel size, source region, pivot, local sockets, material, motion owner, scope, and consuming map or prefab. Packed production sheets are referenced at native resolution. The stage step crops the exact source region without resampling. See the [native atlas](atlas.html), [selected sprites at 1×](review/native-selections.png) and [full manifest](manifest.json).
2. **Components.** Each file under [prefabs](prefabs) opens as an editable Godot scene when staged. There are 38 prefab files. A stone socket, pressure insert, shutter, crown, root or receiver remains a separate child. The hero gate's panel owns its ring through an attachment node. Other pressure plates and both portal phases can change independently. [Labeled hierarchy](hierarchy.md)
3. **Assemblies.** [First Bites](assemblies/first-bites.tscn) reconstructs the full native scene. Three additional landmark layouts bind pieces in board space. A fifth fixture shows one river interface. The large named verges in the First Bites scene are Node2Ds with editable contents. The only map-sized image in the candidate scene is prop-free earth. [Coverage](coverage.md)

## Palette, light and material

| Role | Working colors | Construction |
|---|---|---|
| Crown and fern | scarlet #DA201C, copper #F85404, plum #820A1A, olive #7B4708 | Large fans of connected pixels. Preserve the dark rear bough where another crown passes in front. Keep thin highlights on tips facing the upper-left light. |
| Maple bark and roots | #611816, #C63B14 | Lift one ridge toward the light; broaden the root where it meets clay. The planted point stays fixed under foliage motion. |
| Earth and direct light | #5F2211, shaded contact #38120C | The quiet clay grade belongs to the terrain. Nine separate ground-motif sprites recover the broad diagonal light, shelves and flecks. The native texture is continuous beneath removable scenery. |
| Stone, clay and bronze | #79452E, #AE5830, #D98243, bright rim #F19B4D | Use a bright top plane, one darker face, and a short contact confined to its receiver. Preserve the existing key, lock and painted vortex art. |
| Water and ravine | water #365953, reflected light #86B1A0, ravine #32252C | Shoreline reflection follows the interface. Deep shadow sits behind the shelf; a remote ledge carries fewer, darker planes. The stream thread moves independently. |

Work on a two-pixel rhythm with hard steps and broad connected color clusters. Retain the approved painting’s finer existing edges, and retain the source coverage alpha on protected glow and portal surfaces. Add no global outline. Each visible edge belongs to a single material. Native landscape rendering uses integer translations, nearest filtering and one source texel per output pixel. The portrait fit from the earlier gameplay proof was 0.434× and is excluded from all native evidence.

## Assembly and movement

A placement is its registered pivot in parent space. A Sprite2D offset equals its negative texture-space pivot. A socket resolves in local coordinates by subtracting the pivot from its authored texture position. A child mounted there moves with the parent. Preserve absolute paint order even where an attached branch lies behind its own trunk. For the numbered Sprite2D order and each component’s contact see the manifest and scene files. Collision belongs to the game layout.

The First Bites hero maple uses two large boles, rear branches, roots, crowns, separate jambs, arch stones, lintel, bosses, recess and sliding door leaves. The aperture shader clips each moving panel and inherited ring to the opening. Three offering assemblies have local roots, fitted bedding, face, cap and planted grass. The cap supplies the forage socket. The canopy socket on the shared upright accepts either authored crown. The dry and wet faces of a bank section meet their own substrate so hiding a water reflection exposes water and hiding a fern exposes terrain.

Call `set_progress(0…1)` on the gate, lock, plate or portal. Progress exercises panel travel, source shutter frames, plate inserts or eight aperture phases per endpoint. Only Foxtrot’s session should decide when progress changes. Call `set_breeze(seconds, enabled)` on a supported planting assembly to apply Foxtrot’s stepped two-frequency bend to eligible tips. Roots, hardware, detached leaf litter and contacts stay fixed. First Bites retains its localized contact/shade receivers. The 103 receivers are map-fitted components. Count them separately from portable primitive silhouettes.

## Source limits

The full static picture is exactly reproducible in its original registration. A completed underlap or a foliage cluster clipped by the painting’s outer edge has no approved appearance away from its neighbors. The atlas marks these fitted or unverified. Whole-tree swaps and the bank and shelf joins are demonstrated; arbitrary relocation of all 207 painting-derived components has not been established. Twenty-two parts are fully covered or visually redundant in the closed, still frame; lifting their cover or opening the gate is necessary to inspect them. [Individual removal results](review/lift-tests.json) · [Native lift examples](review/lift-examples.png)
