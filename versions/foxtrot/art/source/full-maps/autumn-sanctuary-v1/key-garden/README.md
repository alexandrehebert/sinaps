# The Key · Lantern Garden

[Populated painting](lantern-garden.png) · [Live 1×](review/clean.png) · [Boundary](review/boundary.png) · [Grid](review/grid.png) · [New sprites](review/gallery.png) · [Shared kit](../maple-kit/README.md)

Open [Launch-the-key-debug.command](../../../../../tools/Launch-the-key-debug.command) or select The Key in Foxtrot Debug. The new art applies to the root Debug level. The embedded comparison, greybox and player export retain their existing paths.

## Source and registration

The [original generation prompt](prompt.txt) used the [live key layout](key_level_clean.png) and [First Bites style reference](../maple-kit/review/first_bites_clean.png), in that order. The [baseline with guide](key_level_current.png) establishes the crossing. The original 1407 × 1118 painting is preserved above. Its illustrated actors are reference only.

The live [9 × 8 board](key_level.json) has 62 px cells, with the origin at (425, 311) in the 1408 × 1118 review. The generated painting put the sill lower and the key slightly higher than their gameplay anchors. The [editable scene](../../../../../debug/sluice/autumn/maple/key_garden/the_key.tscn) places the actual gate at (704, 311), the key at (766, 652), and Charlie at cell (2, 5). The gate is uniformly scaled to 80% and its bronze lock meets the existing insertion marker. The front of the passage uses the same soil as the clearing.

## Assembly

The [extractor](extract.gd) cuts 13 native pieces from the populated design. Opposite halves of the recovered bronze seal ride the two sliding panels. Two lanterns instance the same cap and base, each with its own light. The wall segments, leaning trunk, fallen pillar and sandstone blocks have separate anchors and contact shadows. The crown of the arch, moss and attached ivy are static architectural ornament. The tree cut is intended for the outer edge with its ends beneath canopy.

The soil, groves, crowns, ground leaves, grasses, sunlight, gate motion and wind come from the Maple kit. Ground props sort together by their feet. The two light pools brighten on pickup and the light under the key disappears. The [scenery-hidden capture](review/soil.png) keeps the original actors, dashed guide and weather. The [gallery scene script](gallery.gd) shows the extra pieces without their surroundings.

Rebuild from Foxtrot with the documented headless launcher.

```sh
tools/Launch-foxtrot.command --headless --script res://art/source/full-maps/autumn-sanctuary-v1/key-garden/extract.gd
tools/Launch-foxtrot.command --headless --editor --import --quit
tools/Launch-foxtrot.command --headless --script res://tests/check_portal_traversal.gd
```

## Key lighting

The original stacked circles obscured the soil grain. The floor shader now applies warm channel gains to the existing soil after cloud shading, with a gradual falloff across a 104 × 48 px radius. The key and other sprites render separately. Compare the same patch [illuminated](review/key-light.png) and [unlit](review/key-unlit.png). Verify the light clears on pickup and returns on restart in the traversal test.

## Review

Approach the gate without the key to see the [warning](review/warning.png). Restart and move right three cells, up one, left one and up five. Check [carry](review/carried.png), [insertion](review/insert.png), [separation](review/opening.png) and [open passage](review/open.png). Restart restores the key, light pool and closed panels.

Keep the lock at Charlie’s insertion height, 45 source pixels above the sill. The old circular wood repair mirrored two studs and the original lock shadow above the low seal. Continue whole planks from below the studs, reversing the grain direction at strip ends to avoid horizontal seams. Review the bare panels and closed door for phantom hardware. Keep backdrop groves outside the clearing and inspect the repaired planks with the seal moving. The rendered Maple check samples both wind phases, removes the floor leaves and tests the threshold against the underlying soil. Compare [wide](review/wide.png) and [portrait](review/portrait.png) in the Compatibility renderer. Desktop software-rendered captures do not establish device performance.
