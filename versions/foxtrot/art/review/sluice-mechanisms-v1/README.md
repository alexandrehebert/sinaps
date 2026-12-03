# Sluice mechanisms v1

Forty-eight native-pixel frames across 24 families and props, prepared from
four original ImageGen sheets for Foxtrot. The [art direction](../../ART-DIRECTION.md)
records the visual rules and influences from the other SINAPS versions.

| Native view | Contents |
| --- | --- |
| [Showcase with the snake](board-native.png) | Portal pair, warning spike grate, steam, open gate, deployed bridge, switches and props on one board. |
| [Trap poses](traps-native.png) | Spike grate, snapping briar and steam vent in idle, warning, active and retreat. Each row runs left to right. |
| [Buttons and gate](buttons-native.png) | Pressure plate, diamond switch and diamond-linked gate, left to right in paired states. |
| [Crossings and lock](crossings-native.png) | Folded and extended bridge, empty rolling groove and boulder, shut and open water lock. |
| [Scenery](scenery-native.png) | Barrier, wall, lantern, drain, corner post, reed planter, rubble, basin, marker, checkpoint, key and chest. |
| [Dormant](arches-dormant-native.png) · [Charging](arches-charging-native.png) · [Open](arches-open-native.png) · [Alternate](arches-alternate-native.png) | Teal circle and ember triangle on the same fixed thresholds, with the campaign exit beneath them. |

## Source and packing

- [Traps](../../source/sluice-mechanisms-v1/traps.png) · [Exact prompt](../../source/sluice-mechanisms-v1/traps.prompt.txt)
- [Portals](../../source/sluice-mechanisms-v1/portals.png) · [Exact prompt](../../source/sluice-mechanisms-v1/portals.prompt.txt)
- [Controls](../../source/sluice-mechanisms-v1/controls.png) · [Exact prompt](../../source/sluice-mechanisms-v1/controls.prompt.txt)
- [Scenery](../../source/sluice-mechanisms-v1/scenery.png) · [Exact prompt](../../source/sluice-mechanisms-v1/scenery.prompt.txt)

Run [the atlas packer](../../../tools/art_pipeline/prepare_sluice_mechanisms.py)
with Python and Pillow. It thresholds source alpha, scales with nearest
neighbor, registers each source to the grid, and writes the
[PNG atlas](../../../debug/sluice/art/mechanisms-v1/mechanisms.png) and
[placement manifest](../../../debug/sluice/art/mechanisms-v1/manifest.json).
The arch packer widens the opening while retaining the side pillars and
registers the threshold across states. The manifest records sprite bounds,
anchor, suggested placement footprint and foreground lip region. It measures
the dormant portal and open exit art along the threshold, plus the transparent
opening of the open diamond gate.

## Godot review

Open [the mechanism gallery](../../../debug/sluice/mechanisms/sluice_mechanism_art.tscn)
with **F6**, or use the Foxtrot launcher from the repository root.

```sh
versions/foxtrot/tools/Launch-foxtrot.command res://debug/sluice/mechanisms/sluice_mechanism_art.tscn
```

Use **Left / Right** to change pages, **Home** to return to the showcase, and
**F1** to return to Debug. To regenerate the nine native captures, invoke
the [gallery capture tool](../../../tools/capture/capture_sluice_mechanism_art.gd)
with the same launcher.

```sh
versions/foxtrot/tools/Launch-foxtrot.command --script res://tools/capture/capture_sluice_mechanism_art.gd -- /tmp/foxtrot-mechanisms-native
```

Godot 4.6.3 captured all nine pages at 528 × 568 and verified page
navigation and the return to Debug. The eight ordinary Debug routes,
the Game transition, and the isolated Foxtrot Player pack passed as well.
The gallery is development artwork. Portal traversal and mechanism gameplay
can be reviewed when they are implemented in Foxtrot.
