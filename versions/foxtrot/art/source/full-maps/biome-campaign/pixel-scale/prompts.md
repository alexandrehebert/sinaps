# Foxtrot pixel-art pass

The built-in ImageGen tool restyled the full [architectural paintings](../world/prompts.md), including their locked gates, pickups and Tidebreak's whirlpools. The open paintings supply clean backing. The runtime bake uses the prior layout registration, updates the shutter apertures, and shares a non-dithered palette across the lock states on a 2 × 2 native-pixel grid.

## Switchyard

[Target painting](../world/switchyard-closed.png) · [Exact gameplay style reference](desert-style.png) · [Closed source](switchyard-closed.png) · [Open source](switchyard-open.png)

### Closed painting

```text
Use case: style-transfer. Repaint IMAGE 1 (the target full map) using the authentic deliberately low-detail hand-clustered pixel art vocabulary of IMAGE 2 (the Foxtrot gameplay reference). This must look built for the same 2D game when both are viewed at 1×. Lock IMAGE 1's camera, canvas, streets/paths/dock footprints, scenery silhouettes, gate socket, sample forage, key and all mechanisms in their exact positions and scale. Image 2 is a style reference only. Visual target: bold connected pixel clusters, large mostly flat surfaces, short shade ramps with hard steps between colors, clean and mostly quiet floor areas, solid midtones, a few masses of texture rather than allover texture. Make the floor very quiet for a strong silhouette for Charlie and small pickups. Per large object or material use roughly 4–6 large flat shade shapes. Restrict the whole scene to a coherent muted range of about 35–45 colors. Keep dark corners without peppering them. Avoid stipple, dither, micro-detail, speckling, film grain, microscopic warm highlights, sharpened details, photorealistic lighting and blurry gradients. A sparse scatter of occasional deliberate individual larger accents is welcome. Think hand-clustered 1990s console environmental art, reduced at source, bold facets like the reference. Use low effective resolution and visibly crisp pixel steps. Draw the complete scene in one image without labels, HUD or characters.

Keep the brick district and the integrated pumping station gate. Group cobbles into mostly unbroken medium-brown street planes. Draw only a few selected abrasion patches, curb clusters and short paver seams close to corners. Blocks read through large roof planes, eaves, walls and grouped darkest window recesses. Omit most individual bricks and roof tiles; use broad muted rusty red and gray slate groups. Use long flat ripples in the canal. Keep the gate, gold key and sample forage visible as in IMAGE 1.
```

### Open painting

```text
Use case: precise-object-edit. Prepare the open gameplay backing of this exact deliberately low-detail pixel-art map. Remove the apple in the southern street and the key in the southeast. Continue the same flat street colors and sparse patches. Remove only the shutter and keyhole within the existing pump-station arch in the northwest. Show a simple near-black interior and small threshold, keeping the wheel, frame, opening size, walls, roof and paving exactly in place. Make only those changes. Lock the camera, buildings, streets, silhouette, terrain, palette, pixel pitch, scale, and aspect ratio. Keep the large flat color clusters and clean hard edges. Do not add grain, objects, HUD, characters, or texture. Output one full-bleed painting.
```

## Tidebreak

[Target painting](../world/tidebreak-closed.png) · [Exact gameplay style reference](snow-style.png) · [Closed source](tidebreak-closed.png) · [Open source](tidebreak-open.png)

### Closed painting

```text
Use case: style-transfer. Repaint IMAGE 1 (the target full map) using the authentic deliberately low-detail hand-clustered pixel art vocabulary of IMAGE 2 (the Foxtrot gameplay reference). This must look built for the same 2D game when both are viewed at 1×. Lock IMAGE 1's camera, canvas, streets/paths/dock footprints, scenery silhouettes, gate socket, sample forage, key and all mechanisms in their exact positions and scale. Image 2 is a style reference only. Visual target: bold connected pixel clusters, large mostly flat surfaces, short shade ramps with hard steps between colors, clean and mostly quiet floor areas, solid midtones, a few masses of texture rather than allover texture. Make the floor very quiet for a strong silhouette for Charlie and small pickups. Per large object or material use roughly 4–6 large flat shade shapes. Restrict the whole scene to a coherent muted range of about 35–45 colors. Keep dark corners without peppering them. Avoid stipple, dither, micro-detail, speckling, film grain, microscopic warm highlights, sharpened details, photorealistic lighting and blurry gradients. A sparse scatter of occasional deliberate individual larger accents is welcome. Think hand-clustered 1990s console environmental art, reduced at source, bold facets like the reference. Use low effective resolution and visibly crisp pixel steps. Draw the complete scene in one image without labels, HUD or characters.

Match the reference's broad shadow facets and clean surfaces. Use calm large slate-teal stepped bands for water and very sparse foam only near large features. Retain a few longer timber plank seams on the docks, compact broad quay stone faces and simple piles of deep shadow rather than small wet reflections. Keep the shell-crested gate and both distinctly blue and amber portal collars, key and sample forage in their exact existing locations.
```

### Open painting

```text
Use case: precise-object-edit. Create the clean open-state backing of this exact intentionally low-detail Foxtrot pixel art. Make only these individual changes: remove the apple from the west dock and the key from the west pier finger and continue the exact muted planks underneath. Remove the blue and amber water swirls and their colored energy only inside their existing metal-braced circular rims. Continue the existing broad deck planks flush inside the rings, in darker muted brown. Keep both rings, the locations and size and the colors of their original stone and wood. At the Harbor house at the top right, remove the gray shutter from INSIDE the existing shell gate only. Preserve its entire architectural surround, opening dimensions and threshold, showing a flat shaded near-black interior. All other details must be exactly as the input, same positions, same colors and broad color shapes, same crop and camera. No added details, gradients, or texture. Full bleed.
```

## Canopy Bends

[Target painting](../world/canopy_bends-closed.png) · [Exact gameplay style reference](forest-style.png) · [Closed source](canopy_bends-closed.png) · [Open source](canopy_bends-open.png)

### Closed painting

```text
Use case: style-transfer. Repaint IMAGE 1 (the target full map) using the authentic deliberately low-detail hand-clustered pixel art vocabulary of IMAGE 2 (the Foxtrot gameplay reference). This must look built for the same 2D game when both are viewed at 1×. Lock IMAGE 1's camera, canvas, streets/paths/dock footprints, scenery silhouettes, gate socket, sample forage, key and all mechanisms in their exact positions and scale. Image 2 is a style reference only. Visual target: bold connected pixel clusters, large mostly flat surfaces, short shade ramps with hard steps between colors, clean and mostly quiet floor areas, solid midtones, a few masses of texture rather than allover texture. Make the floor very quiet for a strong silhouette for Charlie and small pickups. Per large object or material use roughly 4–6 large flat shade shapes. Restrict the whole scene to a coherent muted range of about 35–45 colors. Keep dark corners without peppering them. Avoid stipple, dither, micro-detail, speckling, film grain, microscopic warm highlights, sharpened details, photorealistic lighting and blurry gradients. A sparse scatter of occasional deliberate individual larger accents is welcome. Think hand-clustered 1990s console environmental art, reduced at source, bold facets like the reference. Use low effective resolution and visibly crisp pixel steps. Draw the complete scene in one image without labels, HUD or characters.

Match the reference's flat clay and olive shapes. Reduce the path to subdued broad clay and moss patches with only a few leaves and weathering clusters. Canopy, roots and fern beds are built with great clusters of larger silhouettes in muted yellow olive and dark green. Group the rock banks in big dark planes. Keep one restrained dappled lighting pass across the same area, without glitter or little bright circles. Retain the existing root arch, key and sample forage.
```

### Open painting

```text
Use case: precise-object-edit. Make only these small edits to this exact low-detail Foxtrot pixel-art game map. Remove the red apple at the lower right and the key on the upper left. Continue the same flat brown soil and simple moss shapes underneath. Slide the green shutter and its keyhole at the upper right completely up inside the same root doorway. Render a near-black flat shaded recess inside the same doorway. Preserve the arch, threshold, terrain, shadows, color clusters, framing, crop, and every other pixel as closely as possible. No grain or added detail. This is the clean backing for the live gate and pickups. One full-bleed image.
```

## Jade Galleries

[Target painting](../world/jade_galleries-closed.png) · [Exact gameplay style reference](desert-style.png) · [Closed source](jade_galleries-closed.png) · [Open source](jade_galleries-open.png)

### Closed painting

```text
Use case: style-transfer. Repaint IMAGE 1 (the target full map) using the authentic deliberately low-detail hand-clustered pixel art vocabulary of IMAGE 2 (the Foxtrot gameplay reference). This must look built for the same 2D game when both are viewed at 1×. Lock IMAGE 1's camera, canvas, streets/paths/dock footprints, scenery silhouettes, gate socket, sample forage, key and all mechanisms in their exact positions and scale. Image 2 is a style reference only. Visual target: bold connected pixel clusters, large mostly flat surfaces, short shade ramps with hard steps between colors, clean and mostly quiet floor areas, solid midtones, a few masses of texture rather than allover texture. Make the floor very quiet for a strong silhouette for Charlie and small pickups. Per large object or material use roughly 4–6 large flat shade shapes. Restrict the whole scene to a coherent muted range of about 35–45 colors. Keep dark corners without peppering them. Avoid stipple, dither, micro-detail, speckling, film grain, microscopic warm highlights, sharpened details, photorealistic lighting and blurry gradients. A sparse scatter of occasional deliberate individual larger accents is welcome. Think hand-clustered 1990s console environmental art, reduced at source, bold facets like the reference. Use low effective resolution and visibly crisp pixel steps. Draw the complete scene in one image without labels, HUD or characters.

Match the reference's warm but subdued broad sandstone planes. Keep the existing raised galleries, supports, chambers and inlaid gate. Read height through a handful of strong broad faces, with sparse flag joints and pale jade bands on the floor. Simplify moss and cliff detail into blocky masses. The floor is quiet tan with broad flatter patches. Retain the key and sample forage at existing anchors.
```

### Open painting

```text
Use case: precise-object-edit. Keep this exact low-detail pixel-art Foxtrot map with the same image framing, positions, colors, polygon clusters, and shadows. Make only these tiny gameplay backing edits. Remove the apple in the central gallery and the gold key in the lower-right terrace and continue the flat stone colors smoothly underneath. Open the upper jade doorway by removing the green shutter and keyhole only from INSIDE the arch. The open interior is a simple three-tone dark recess and threshold in the existing style. Preserve the complete arch frame, stone, dimensions, decorative shapes, all plants, and the game layout. No other changes. One full-bleed image.
```
