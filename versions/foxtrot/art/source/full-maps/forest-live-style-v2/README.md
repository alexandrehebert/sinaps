# Forest prototype v2 · live Portal Crossing style

The live Portal Crossing river is the visual reference for this prototype.
It retains its existing river, rocks, key, gate, vortexes, and scenery.
The other four Forest campaign maps use the same restrained earth and
olive palette, stepped native pixel clusters, and low-contrast contacts
around obstacles and entrances. Each keeps its own landscape and routes.

[Four-map overview at 1×](review/four-maps-at-1x.webp) ·
[Current and prototype comparisons](review/current-and-v2-at-1x.webp)

| Map | Design in the populated prototype | Review |
| --- | --- | --- |
| First Bites | A quiet open clearing around the altars, with moss gathering under the trees and around the perimeter. | [Full map](review/first_bites-populated.webp) · [Registered grid](review/first_bites-registered.webp) |
| The Key | A warmer pocket from spawn through the key, with a rooted north approach and small slate patches to either side. | [Full map](review/the_key-populated.webp) · [Registered grid](review/the_key-registered.webp) |
| Portal Crossing | The live river, bank and palette reference at the original scale. | [Live reference](review/portal_crossing-populated.webp) · [Registered grid](review/portal_crossing-registered.webp) |
| Vortex Riff | The existing ravine remains distinct from Portal Crossing's shallow river. Dark rock and soil blend around its banks while the two portal shelves keep their original lanes. | [Complete corridor](review/vortex_riff-populated.webp) · [Registered grid](review/vortex_riff-registered.webp) · [Intake and emergence](review/riff-transit-at-1x.webp) |
| Threefold Gate | A lower-contrast clearing with clusters around the perimeter and open soil between the pressure plates. | [Full map](review/threefold_gate-populated.webp) · [Registered grid](review/threefold_gate-registered.webp) |

## Art and gameplay ownership

The [live-rendered style board](../forest-pilot-v2/production/references/plates/style-board.webp)
and [material atlas](../forest-pilot-v2/production/references/plates/atlas-materials.webp)
are the style inputs. The [existing populated kit compositions](../forest-kit-v1/README.md)
remain the source for layout, scenery and landmarks. The new full populated
proofs use actual rendered Charlie, forage, portals, pressure plates and
gates. There is no generated replacement for any actor or animation.

[layouts.json](layouts.json) authors each map's glades, soft moss regions
and low slab accents in existing board pixels. The stage draws the broad
earth clusters on the two-native-pixel terrain grid and expands each
authored block into four identical pixels. Game cells stay 62 × 62 px.
The tree contact paint uses the existing kit pivots. Gates, plants, keys
and portals keep their native geometry and draw order. New ground marks
are visual only and the original collision boundaries draw over them.
The Riff bank transition consumes the existing channel alpha to keep wet
soil beside the cliff; its original channel texture and position stay
bound to the same shader inputs. The terrain uses the existing floor
sampler and the original forage, portal and exit passes.

Both textures can be compared during the same run. The disposable player
starts on v2 and **F2** switches to the current floor. Portal Crossing
always shows its live terrain. The default player and the previous
Forest prototypes continue to use their own assets.

## Verify and rebuild

The Godot Web review recorded complete maps with actual game-drawn
borders before and after the surface switch. It checked the gameplay
anchors, walkable cells, channel binding, restored texture, unchanged
Riff landing and authored coverage for [two viewport shapes](review/viewport-checks.webp).
The [registration records](review/registrations.json) carry the real
food and pressure-plate locations. Seed 42 provides the First Bites
forage. The floor bake validates every 2 × 2 terrain block and requires
all five scene dependencies before staging. The existing pixel-art,
Forest campaign and portal-traversal checks also pass.

The exported player opened all five maps through the real selector in
windowless Chrome. F2 switched the visible floor on each of the four
revised maps. The four floor files matched byte-for-byte between the
capture and player bakes. A missing scene test stopped before creating
the prototype output. The staging catalog loads art when a map opens so
the player autoload can initialize before Godot imports the new textures.

This first playable pass concentrates on terrain and contacts. Vortex
Riff's cliff still carries more fine detail than the surrounding floor,
and the rocky accents and uneven moss should be judged in the playable
paths. Windowless WebGL is the rendered evidence. Physical-device
readability and performance, native rendering and exhaustive viewport
coverage remain unverified.

Use two disposable copies with the current game and the
[prototype export preset](prototype-export.cfg) copied to each scratch
`export_presets.cfg`. The stage adds the local terrain binding only to
that copy. Use the documented Foxtrot launcher outside the sandbox for
Godot imports and exports.

```sh
study=versions/foxtrot/art/source/full-maps/forest-live-style-v2
foxtrot_python=versions/foxtrot/.venv/bin/python
launcher=versions/foxtrot/tools/Launch-foxtrot.command

"$foxtrot_python" "$study/stage.py" "$capture/project" --capture
"$foxtrot_python" "$study/stage.py" "$player/project"
"$launcher" --path "$capture/project" --headless --editor --import --quit
"$launcher" --path "$capture/project" --headless --export-release "Foxtrot Web" "$capture/web/index.html"
"$launcher" --path "$player/project" --headless --editor --import --quit
"$launcher" --path "$player/project" --headless --export-release "Foxtrot Web" "$player/web/index.html"
node "$study/../forest-pilot-v2/viewport/capture-web.mjs" "$capture/web" "$capture/frames" "$chrome" \
  "PASS: Forest live-style v2" "Forest live-style v2 failed"
"$foxtrot_python" "$study/build-review.py" "$capture/frames" "$study/review"
```

`$capture` and `$player` identify separate scratch directories.
`$chrome` is the local Chrome executable. Place [serve.py](serve.py)
beside the exported `web` folder to launch it locally. No deployment
is needed.
