# Magical portal centers v1

Active blue and orange portals now contain a visible magical warp: a dark receding core, a luminous oval boundary and curved inner ripples. This restores the energy-window treatment from the lower-middle panel of the [first mechanism canvas](../round-06-mecanismes/mechanisms-v1.png). The stone surrounds and their circle/triangle identity glyphs remain exact. The new artwork is a static proposal for review; energy animation will follow during game development.

![Blue and orange magical warp centers, at 3×](portal-pair-v1.png)

[Native mechanism gallery](native-mechanisms-clean-v1.png) · [Native guide view](native-mechanisms-guides-v1.png) · [Export manifest](../../exports/portal-warp-v1/manifest.json)

## Assets and composition

Built-in ImageGen generated [one untouched two-field master](../../source/round-23-portal-warp/source-v1.png) using [this exact prompt](../../source/round-23-portal-warp/prompt-v1.txt), with the existing portal frames and first mechanism canvas as references. The [Swift exporter](../../source/round-23-portal-warp/pack.swift) only crops, uniformly fits, thresholds alpha, clips to the existing opening and composes retained pixels. The two fields fit to 53 × 69 px within the existing 144 × 128 px canvas, sharing anchor and threshold [72,110]. The transparent area between the inset oval and the arch remains available; the magical center itself is painted dark, not transparent.

| Active portal | Energy layer | Aperture mask | Review composite |
| --- | --- | --- | --- |
| Blue / circle | [Energy](../../exports/portal-warp-v1/portal_blue_active-energy.png) | [Mask](../../exports/portal-warp-v1/portal_blue_active-aperture.png) | [Composite](../../exports/portal-warp-v1/portal_blue_active-composite.png) |
| Orange / triangle | [Energy](../../exports/portal-warp-v1/portal_orange_active-energy.png) | [Mask](../../exports/portal-warp-v1/portal_orange_active-aperture.png) | [Composite](../../exports/portal-warp-v1/portal_orange_active-composite.png) |

Existing [stone exports and transit masks](../../exports/mechanisms-v1/manifest.json) remain untouched. Their transparent apertures still define placement measurements; filled review composites do not replace collision or mask data. Inactive portals retain their original dim stone rim and empty opening. Only the two active states select the new composites in the dedicated Godot gallery.

For later transit rendering, compose rear stone → energy field → identically masked Charlie, bandana, bulge and shadow → foreground stone/lip. Energy never overlaps a stone pixel or extends below the existing threshold. The effect is confined to its own layer; no floor light or cast shadow is baked into it.

## Animation preparation

Each manifest entry exposes one registered energy frame and the unchanged threshold. During game development, vary inner ripple flow, swirl phase and restrained rim flicker while keeping the stone, anchor, aperture and clipping plane fixed. Pause freezes the phase, and reduced motion uses a still field. The current delivery has one static key pose per color. It does not implement animated loops, opening/closing, portal traversal or a destination view. Both travel directions, long bodies, cloth, digestion bulges, shadows and first turns still require actual transit review.

## Actual verification

From `versions/epsilon/`:

```sh
swift -module-cache-path /tmp/sinaps-portal-warp art/source/round-23-portal-warp/pack.swift
```

From the repository root:

```sh
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --quit-after 600 --script res://tests/test_portal_warp.gd
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --quit-after 600 --script res://tests/test_preproduction.gd
versions/epsilon/tools/godot.sh --path versions/epsilon --quit-after 600 --script res://tests/test_portal_warp.gd --audio-driver Dummy -- --capture
SINAPS_CHECK_REPORT_DIR=versions/epsilon/art/previews/round-23-portal-warp/engine-final versions/epsilon/tools/check_godot.sh
```

The focused check passes filled dark centers, binary alpha, aperture containment, unchanged anchor/threshold, exact stone-or-energy composition, active selection and dormant inactive states. There are 2,810 blue and 2,811 orange energy pixels. Independent PNG decoding and [source-baseline SHA checks](stone-preservation-v1.json) confirm all 114 existing mechanism files, including stone PNGs and transit masks, remain unchanged. The existing 72-food/20-mechanism integration check passes. Native clean/guide captures were made with Godot 4.6.3 on macOS at 48 px logical cell scale. The first full-suite attempt reached twelve passes, then encountered the concurrently edited Web scene/test between revisions. The rerun passed fourteen suites, including the updated Web check and directional motion path, but the in-progress snake rig refactor removed `cloth_mesh` while its test still accessed it. The runner was interrupted after those repeated errors; that fifteenth suite remains incomplete for this portal delivery. The portal change does not modify the rig or its tests.

[Packing report](../../exports/portal-warp-v1/pack-report.txt) · [Focused check](portal-checks-v1.txt) · [Existing asset integration](preproduction-checks-v1.txt) · [Native capture](native-capture-v1.txt) · [Latest regression attempt](engine-checks-final-v1.txt) · [Concurrent rig errors](engine-final/test_snake_rig.txt) · [Earlier regression report](engine-checks-v1.txt)

Artistic approval, energy animation, portal gameplay, other painted directions, packaged Web and real-device verification remain pending.
