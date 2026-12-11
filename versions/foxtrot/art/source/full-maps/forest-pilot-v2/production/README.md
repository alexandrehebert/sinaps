# Forest production feasibility

This small prototype uses the [preserved populated map pair](../README.md)
and the [expanded surroundings](../viewport/README.md). It keeps the
complete paintings as the art direction source. First Bites and Portal
Crossing retain their authored clearings, exit and river silhouettes,
and the original playable layouts. The game supplies the snake, bandana,
vortexes, key, food, boundary and existing effects in the review renders.

The [native style board, asset atlas and continuous camera review](references/README.md)
add the restrained fern palette, updated layer captures, and replay evidence.
The plates below retain the original feasibility comparison.

| Plate | What to inspect at 1× |
| --- | --- |
| [Paired full-map renders](plates/map-pair.webp) | The authored fern at the two west edges beside the same game-rendered Charlie. |
| [Registered maps](plates/registered-pair.webp) | The actual dashed guide, 62 px grid, anchors and marked fern root. |
| [Depth comparison](plates/depth-ab.webp) | Matched pose with whole plant behind, whole plant in front, the existing snake mask, and the scenery-only split. |
| [Movement checkpoints](plates/moving-pair.webp) | Three successive rendered positions on each map, with Charlie passing on both sides. |
| [Layer ownership](plates/source-layers.webp) | The separate fern images and the Portal Crossing soil / river / reassembly. |
| [Portal and banks](plates/portal-bank-motion.webp) | Intake, split body on emergence, and the bank once the tail is clear. |
| [Wide and tall comparisons](plates/wide-and-tall.webp) | 1440 × 900 and 980 × 1100 views with the same registered plant and surroundings. |

## What can become shared

| Source element | Owner and intended reuse |
| --- | --- |
| Worn brown soil, low moss, scattered leaf litter and muted understory | Share the palette, texture density and source brushes. Keep the painted ground unique to each map so it can respond to routes, light and tree roots. The maps use continuous paintings and have actor-free ground beneath the moving pieces. |
| Fan fern | A small shared family is feasible. The [authored source](fan-fern-authored.png) takes its silhouette and lighting from the complete First Bites and Portal Crossing reviews. One instance per map tests scale and contact together. A larger kit would need asymmetric variants and contact treatments that fit each placement. |
| Portal Crossing wet soil, roots, sedges, slate and river | A unique authored transition. The bake splits the river together with both banks, including their gradation back into quiet soil. It recomposes the layer into the single existing floor texture so the live portal shader keeps the same input and board origin. The shoreline itself is never tiled. |
| Timber gate and threshold | Map-specific. Root tangles and highlights overlap the frame and floor. The painted leaf is illustrative, and the fitted frame, shutter cels, keyhole and open interior still need clean layers with a shared sill. |
| Outer oak canopies and foreground tree shadows | Leave integrated into the paintings unless motion or a real occlusion case needs separation. The hidden sections of stems, leafy overlap, cast shadows across other plants and backlit twig holes are difficult to recover from a flat image. A poseable tree needs repainted stems with overlap beneath the crown and ground beneath the shadow. |

## Layer and depth contract

The fern is **188 × 123 native pixels** including the contact margin.
Its rooted contact pivot is **(83, 109)**. The same four images are built
for both maps. The rear fronds and forward fronds partition the
authored alpha. The contact is a separate warm, asymmetric, localized
ground shadow. The composite alpha covers the same plant outline as both
color layers. The bright forward leaflet is approachable artwork and
adds zero collision cells.

The west-edge placements are (−12, 275) in First Bites and (−12, 337)
in Portal Crossing, in board-space pixels. Terrain is behind the actor
and all contact shadows. The plant surface may appear behind Charlie
near the contact or in front of far body sections along the same plant.
The renderer samples the existing body rail around the fern to decide
which plant texels to draw in front for that pose. The review also
rasterizes the submitted near body triangles locally so a turn's near
skin takes precedence over a nearby far rail sample. The same plant
texel is drawn once. The scenery-only shader leaves Charlie's native
paint, outline, bandana, ground shadow and animations untouched.

The existing one-pivot mask is also captured for comparison. It can clip
the skin but leave the rim in thin fern gaps, because the outline pass
doesn't have the body paint's per-fragment ground depth. The review
therefore retains per-section depth, and tests its application in a local
scenery draw pass. The existing game and its masks are unchanged.

The stage uses authored alpha, modest alpha cleanup, one uniform scale
and nearest sampling. The rear/front fern partition recomposes to the
same plant pixels. It provides static ownership only. Animating separated
fronds would need full overlapping stems and foliage authored below the
cuts. The riverbank split is an exact, reversible pixel partition of the
registered art. It establishes ownership, not an interchangeable river
kit. The transparent strip under the fully opaque wet transition would
need separate ground painting if that interface were moved.
[Placement manifest](placements.json) · [Exact prompt](prompts.md) · [Rendered measurements](plates/layer-measurements.json)

## Verification and remaining limits

Godot 4.6.3 Compatibility rendered the disposable Web export in windowless
Chrome using WebGL 2. The fixture exercises the real scenes using seed 42.
The test feeds the original motion state a long-body growth budget, then
steers through adjacent rows. This makes both reaches visible in the
same rendered frame without modifying gameplay code or art. It compares
the exact pose across both whole-sprite orders and the depth versions,
including pixels outside the plant. The review also redraws at 1440 × 900
and 980 × 1100, checks the ground-pivot coordinates stay fixed, and
compares the visible guides and gameplay anchors with the registered v2
renders. The tall views use the prior expanded paintings.

| Native rendered comparison | First Bites | Portal Crossing |
| --- | ---: | ---: |
| Body cells in frame | 29 | 14 |
| Compared opaque far / near pixels on the straight reaches | 392 / 17 | 397 / 18 |
| Wrong pixels with the whole plant behind | 392 | 397 |
| Wrong pixels with the whole plant in front | 17 | 18 |
| Wrong pixels with the existing mask | 189 | 190 |
| Wrong straight-reach pixels with the scenery-only clip | 0 | 0 |
| Changed pixels outside the fern alpha with the scenery-only clip | 0 | 0 |

The inside of the bend was measured separately because a screen row does
not identify which rail section drew those pixels. Two bend pixels on
each map differ from the row-only expectation. Inspect those contacts
in the motion plate before treating the proposed method as a general
occlusion solution.

The existing snake-motion, portal-traversal and Foxtrot pixel-art checks
passed independently. Two clean builds generated byte-identical layer
PNGs. Removing Portal Crossing from a test copy rejected the shared bake
before creating the review output. The preserved v2 paintings and prompts
matched their SHA-256 hashes.

The scenery-only shader is limited to the one prototype fern and nearby
rail samples. It has not been tested with overlapping plants, extreme
depth turns, head/fern overlap throughout all facings, distortion from a
nearby portal, independent leaf motion, or the final animated gates.
The dense sections need renderer profiling before a production decision.
Native desktop, mobile touch, real-device frame pacing and continuous
player-driven play remain unverified. The rendered motion plates are
scripted checkpoints.

## Reproduce the isolated test

Use a disposable Foxtrot copy with a local all-resources Web preset named
`Foxtrot Web` and an empty include filter. The stage first validates both
map dependencies, then stages both outputs together. No published game
assets are involved. A missing scene or incomplete map list fails before
publishing the scratch output. The preview creates static ownership
layers and a reassembled texture so the same one-sampler floor contract
is preserved.

```sh
study=versions/foxtrot/art/source/full-maps/forest-pilot-v2/production
foxtrot_python=versions/foxtrot/.venv/bin/python
launcher=versions/foxtrot/tools/Launch-foxtrot.command

"$foxtrot_python" "$study/stage.py" "$scratch/project"
"$launcher" --path "$scratch/project" --headless --editor --import --quit
"$launcher" --path "$scratch/project" --headless --export-release "Foxtrot Web" "$scratch/web/index.html"
sed -e 's/PASS: responsive camera routes/PASS: Forest production/' \
    -e 's/Viewport review failed/Forest production failed/' \
    "$study/../viewport/capture-web.mjs" > "$scratch/capture-web.mjs"
node "$scratch/capture-web.mjs" "$scratch/web" "$scratch/frames" "$chrome"
"$foxtrot_python" "$study/build-review.py" "$scratch/frames" "$scratch/project/review/production" "$study/plates"
"$foxtrot_python" versions/foxtrot/tools/art_pipeline/check_sluice_pixel_art.py
```

`$scratch` is the disposable project area and `$chrome` is the local
Chrome executable. As specified in the [verification guide](../../../../../VERIFICATION.md),
run the launcher outside the restricted sandbox and use windowless
Chrome. The default game's references, scenes and exports remain the
baseline. This prototype is ready for review of the layer approach and
art direction before any integration.
