# Forest component candidate · visual review

[Open the component workbench](atlas.html) · [Assembly studies](review/assemblies.png) · [Approved painting beside the native Godot frame](review/comparison.png) · [Five-map coverage matrix](coverage.md)

The workbench opens locally in a browser. Select a prefab, expand its hierarchy and hide a branch, shutter, grass tuft or complete assembly. The atlas includes every source region at native size. Try the copper and honey trees, the shore and cliff cross-sections, the key shrine, portal endpoints and pressure plate. The Godot deliverable is a standalone art scene. The earlier populated game capture remains available for comparison.

## What is shared

The manifest records 301 texture entries including state frames, fitted receivers, and the map-specific soil. The staged project contains **38 editable prefabs and five assembly scenes**. Four assembly scenes cover First Bites and the landmark layouts for The Key, Vortex Riff and Threefold Gate. The fifth is a single river interface. The active Forest kit, source paintings and previous reviews remain in their original locations. [Audit of the active kit and revision 03](audit.md) · [Materials, pivots, sockets, layers and state owners](design.md) · [Editable scene hierarchy](hierarchy.md) · [Manifest](manifest.json)

Thirty-three new transition and mechanism textures provide bank contours and matching water/depth beds, ripples, ledges, carved sanctuary pieces and pressure-plate parts. Production supplies protected key, lock, portal and carving artwork as well as existing plants, rocks and roots. First Bites contributes the previously separated crowns, wood, masonry, altars, lighting and local contact receivers. Only the demonstrated stand assemblies, shared plinths and tested interfaces have cross-placement evidence. Full-map dressing and interaction reviews for the other maps remain open.

## First Bites fidelity

Captured at 1460 × 888, device scale factor one, from a fresh Godot web export in offscreen Chromium. Both comparison panels have the same size and origin. The new still contains scenery only. The source painting is on the left. The Godot capture is on the right.

| Region | Exact / eligible pixels | Source pixels excluded |
|---|---:|---:|
| Whole landscape | 1,261,383 / 1,261,383 | 35,097 |
| Gate and maple center | 177,800 / 177,800 | 0 |
| West bank | 191,235 / 191,235 | 0 |
| East bank | 192,000 / 192,000 | 0 |
| Near foreground | 97,820 / 97,820 | 0 |
| Board | 415,975 / 415,975 | 33,773 |

Across the **unmasked painting**, 1,261,383 of 1,296,480 pixels match (97.29290%). All 35,097 differences occur at painted elements removed for live gameplay: Charlie (21,109 pixels), berries (5,097), pear (4,342) and crabapple (4,549). The visible replacement underlays are the soil and empty plinths at those positions. The exclusion comes from the approved painting and the preserved independent empty reference; the candidate was not used to define it. The transparent background of each sprite and the static contact shadows were included. Underpainting that is covered in the closed scene has zero visible pixels to exclude. No HUD pixels were subtracted: this standalone art scene instantiates no HUD, and the clean painting has none. Regional rectangles can overlap.

[50% overlay](review/overlay.png) · [Binary per-pixel changes](review/difference.png) · [Absolute RGB differences](review/difference-rgb.png) · [Measured counts](review/native-verification.json) · [Previous populated runtime with labeled forage and anchors](../first-bites-copper-maple-phase2-proof/review/revision-04/review/registered.png)

## Visibility, seams and motion

The hide test removes each of the **207 First Bites components** in turn, including descendants for attached sprites. All exposed pixels remained opaque and all changes stayed inside the removed geometry. The all-hidden terrain is the prop-free clay base. Hiding only a crown reveals the rear bough or trunk, and hiding only a door exposes its passage. The test measures coverage and ownership. Visual quality of the unseen underpainting remains a review decision. [Before / hidden / soil](review/lift-examples.png) · [Individual results](review/lift-tests.json) · [Soil alone](assemblies/first-bites-soil.png)

The 36 bank/shelf combinations passed the native edge test. Godot instantiated all 43 assembly and prefab scenes, exercised closed/mid/open state ownership, checked wind eligibility, and confirmed the three plate trigger centers. Decorative stills use the same placement recipes as the editable scenes. [Engine checks](review/engine-tests.json) · [Join checks](review/joins.json) · [Browser environment](review/browser.json)

The isolated scene has no gameplay or performance sign-off. The earlier 13 FPS observation and failed frame-time test remain unresolved. Foxtrot’s existing pixel-art checker passed against the unchanged production project. [Previous timing evidence](../first-bites-copper-maple-phase2-proof/review/revision-02/performance.md)

## Reproduce

Run from the repository root with Foxtrot’s Python environment. Use a fresh temporary directory for the Godot project. The build reads source regions and prior components, writes only into this candidate, and keeps project imports and export output in the temporary directory.

```sh
R="$PWD/versions/foxtrot/art/source/full-maps/forest-components-candidate-v1"
PY="$PWD/versions/foxtrot/.venv/bin/python"
export PYTHONDONTWRITEBYTECODE=1
"$PY" "$R/review.py"
"$PY" "$R/catalog_notes.py"
W=$(mktemp -d /private/tmp/foxtrot-five-map.XXXXXX)
"$PY" "$R/stage.py" "$W/project"
export GODOT_BIN="$PWD/versions/epsilon/.tools/Godot.app/Contents/MacOS/Godot"
"$W/project/tools/Launch-foxtrot.command" --headless --editor --import --quit
"$W/project/tools/Launch-foxtrot.command" --headless --script res://verify.gd
mkdir "$W/web"
"$W/project/tools/Launch-foxtrot.command" --headless --export-release Review "$W/web/index.html"
"$PY" -u "$R/../first-bites-copper-maple-phase2-proof/review/revision-02/serve.py" "$W/web" > "$W/origin" &
while [ ! -s "$W/origin" ]; do sleep 0.1; done
export PLAYWRIGHT_MODULE=/Users/axoune/Projects/axoon/bookloop/node_modules/.pnpm/playwright@1.64.0/node_modules/playwright
node "$R/capture.cjs" "$(head -1 "$W/origin")" "$R/review"
"$PY" "$R/finish.py"
node "$R/check-atlas.cjs"
```

[Procedural two-pixel art source](materials.py) · [Composition and PackedScene builder](build.py) · [Standalone stager](stage.py) · [Mechanism controller](mechanism.gd) · [Gate masking and travel](hero.gd) · [Planted wind](foliage.gd)
