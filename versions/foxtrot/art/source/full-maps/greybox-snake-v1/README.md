# Diagnostic snake study

These are full, populated **greybox** maps, not replacement campaign artwork.
The green tapered snake is based on the shape and palette of the
[frost ring motion study](../../../../../../output/visualizations/frost-ring-motion.gif)
and its [source](../../../../../../output/visualizations/frost-ring-motion.html).
No image-generation prompt was used. The existing player snake and map art
are unchanged.

| Map | Candidate | Grid review | Previous greybox |
| --- | --- | --- | --- |
| First Bites | [Composition](first-bites.png) | [Grid](first-bites-grid.png) | [Baseline](baseline-first-bites.png) |
| The Key | [Composition](the-key.png) | [Grid](the-key-grid.png) | [Baseline](baseline-the-key.png) |
| Portal Crossing | [Composition](portal-crossing.png) | [Grid](portal-crossing-grid.png) | [Baseline](baseline-portal-crossing.png) |
| Vortex Riff | [Composition](vortex-riff.png) | [Grid](vortex-riff-grid.png) | [Baseline](baseline-vortex-riff.png) |
| Threefold Gate | [Composition](threefold-gate.png) | [Grid](threefold-gate-grid.png) | [Baseline](baseline-threefold-gate.png) |

The compositions were rendered with Godot's Compatibility renderer at the
native 62-pixel cell pitch, with 100 pixels of horizontal and 150 pixels of
vertical margin around the board. First Bites uses random seed 42. The grid
is a diagnostic guide, not static map scenery; the production dashed boundary
is not shown. Baselines include the HUD and were recorded before the new
silhouette. Portal motion and visual approval are not established by stills.

The candidate was composed before changing the diagnostic runtime renderer.
To reproduce the candidate compositions from the repository root, with an
approved visible render:

```sh
versions/foxtrot/tools/Launch-foxtrot.command --script res://art/source/full-maps/greybox-snake-v1/capture.gd
```

The retained [candidate renderer](candidate.gd) specifies the shape used in
the compositions. These references should not be confused with the
[production map references](../live/README.md).
