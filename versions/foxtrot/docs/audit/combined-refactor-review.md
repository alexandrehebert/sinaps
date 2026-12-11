# Foxtrot snake and map review

> Historical snapshot. See the [stabilization record](stabilization-2026-12-10.md)
> for current ownership, dependency checks and verification limits.

## What moved

- The [vortex rail pose sampler](../../game/sluice/presentation/body/sluice_vortex_rail_pose.gd)
  applies the visible floor-vortex coil and tangent. The head and body use
  that sampler. The session supplies the uncurled rail, portal mouth and
  crossing distances. The extraction leaves the movement and collision rail
  in the session.
- The [map layout reader](../../game/sluice/play/sluice_map_layout.gd) owns
  authored row geometry and marker lookup. Built-in map definitions, route
  timing, steering, growth, objectives, and mutable portal state still live
  in the session. The [portal pools](../../game/sluice/play/sluice_portal_pools.gd)
  calculate aperture motion. The controller still applies those values to
  the session, floor, portal shaders and shadows.
- [Session body](../../game/sluice/play/session_body.gd) still reads live
  gameplay state for lift, taper, clipping, and shadow mesh generation.
  [Session snake](../../game/sluice/play/session_snake.gd) still orchestrates
  face animation, the body, ink, cloth, key carry, shadow and occlusion
  materials. Portal tether, stretch, flank pull and door presentation queries
  still cross the gameplay/presentation boundary.

## Confirmed gap and fix

The bake checked that the channel texture was mentioned in a map scene. It
accepted both a disabled `has_floor_channel` and a Floor node wired to a
different material. Either would leave the candidate channel in storage
while the repeatable shader rendered plain floor through the gap. The new
test mutates the existing Portal Crossing scene text in memory, reproduces
both failures, and requires the validator to check the enabled channel
binding in the material actually assigned to Floor. Runtime scenes and
artwork were left as supplied.

## Automated verification

Commands were run from the repository root. The output directory below
contains the original per-command logs. Shell variables shorten the paths.

```sh
foxtrot=versions/foxtrot
py="$foxtrot/.venv/bin/python"
launch="$foxtrot/tools/Launch-foxtrot.command"
out=/tmp/foxtrot-combined-review.JYJJBv

"$py" -m unittest discover -s "$foxtrot/tests" -p 'test_forest_kit_bake.py'
"$py" "$foxtrot/tools/art_pipeline/prepare_forest_kit.py" --all --check
"$py" "$foxtrot/tools/art_pipeline/check_map_registration.py"
"$py" "$foxtrot/tools/art_pipeline/check_sluice_pixel_art.py"
"$py" "$foxtrot/tools/verify.py" --headless-only --output "$out/headless"

"$launch" --headless --export-pack "Foxtrot Player" "$out/native/index.pck"
"$launch" --headless --export-release "Foxtrot Web" "$out/web/index.html"
"$launch" --headless --export-release "Foxtrot Mobile Web" "$out/mobile/index.html"
for mode in native web mobile; do
  "$launch" --headless --path "$out/isolated" --main-pack "$out/$mode/index.pck" \
    --script "$PWD/$foxtrot/tests/check_player_pack.gd"
done
```

| Check | Result |
| --- | --- |
| Forest bake tests and staged output comparison | 11 tests passed. The read-only build reproduced 24 outputs for all five Forest maps. |
| Map registration and gameplay pixel checks | Passed. Uniform bakes, runtime registration and the existing eight-biome art checks agreed. |
| Headless Godot runner | Import and all 12 scripted checks passed. These cover quick glide, steering and turns, growth, pause, bite and cloth motion, split snake and shadow topology, travel and tail clearance, anchor registration, all 240 First Bites layouts, Forest and retained map routes, and Debug navigation. |
| Actual native, Web and mobile Web exports | All three built successfully. Each isolated pack loaded all five Forest maps and excluded Debug and inactive maps. These smoke checks were headless. |

## Rendered verification

The disposable project was exported from the same runtime code with the
review and regression fixtures as temporary startup options. The browser
runner used a fresh windowless Chrome profile and WebGL Compatibility.

```sh
"$launch" --path "$out/project" --headless --editor --import --quit
"$launch" --path "$out/project" --headless --export-release "Foxtrot Web" "$out/fixture-web/index.html"
for fixture in forest portal foliage jade; do
  node "$out/render.mjs" "$out/fixture-web" "$out/frames" "$fixture"
done
"$launch" --path "$out/project" --headless --editor --import --quit
"$launch" --path "$out/project" --headless --export-release "Foxtrot Web" "$out/final-fixture-web/index.html"
node "$out/render.mjs" "$out/final-fixture-web" "$out/final-art-frames" review
"$py" "$foxtrot/art/source/full-maps/forest-pilot-v1/review-v2/build-plates.py" \
  "$out/final-art-frames" "$foxtrot/art/source/full-maps/forest-pilot-v1/review-v2"
```

- **First Bites oak:** 3,352 far contacts and 1,225 near contacts, with zero
  wrong pixels. The comparison restored the original rendering after
  removing the temporary depth cover. First Bites wind and foreground
  overlap passed independently.
- **Portal Crossing:** At 1106 × 876, 1340 × 760, and 980 × 1100, both
  banks contained rendered actor or shadow pixels while the sampled
  midriver contained zero. The blue and amber cores were visible during
  emergence and amber sealed after tail clearance. The current-render
  644 × 180 crops covering the two mouths matched the pre-snake-refactor
  intake, emergence and reseal checkpoints pixel for pixel.
- **Jade Galleries:** The forage and snake occlusion checks passed,
  including wide and tall views and the exposed near pillar faces.
- **Proposal captures:** The render included the real dashed guide, current
  snake and forage outlines, current shadows, and real portal and key art.
  The shadow-off comparisons changed 4,590 pixels in First Bites and
  1,875 in Portal Crossing. Compare the stills and measured origin data
  in the [registered proposal review](../../art/source/full-maps/forest-pilot-v1/review-v2/README.md).

Native windowless OpenGL was unavailable on this host. Native rendered
player input, mobile touch, continuous motion with the proposed depth
layers, candidate gate animation and physical-device timing remain
unverified. The next decision is visual approval or revision of each
proposal's terrain clearance, before extracting scenery or fitting gates.
