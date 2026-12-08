---
name: foxtrot-animation
description: Draw, register, integrate, or review Foxtrot snake artwork and animation in the playable campaign, eight Sluice turn demos, or archived twelve-pose replay.
---

# Foxtrot animation

Read [Foxtrot's instructions](../../../AGENTS.md) and [plan](../../../PLAN.md).

## Playable campaign and Biome Court

Start with a native capture of the affected interaction in its live scene.
For artwork visible on a gameplay map, apply the required
[full-map art skill](../foxtrot-full-map-art/SKILL.md). Match the existing
facing, head socket, body paint and cloth attachment. Follow the motion from
the pose before the interaction through recovery or tail clearance. For
feeding or key carry, check the affected straight and turning facings and
the bare neck and cloth overlap. For portals, include any immediate handoff
to another crossing when the changed effect persists after emergence.
Use the [verification guide](../../../VERIFICATION.md) to choose the scene,
renderer and focused checks. Review shared layers in Debug when they affect
its turn demos.

## Current eight-turn build

Select the affected turn demo. Each demo runs a single quarter turn with
entry, early, diagonal, late and exit head drawings. Start from the matching
[native Godot capture](../../../README.md#capture-and-review-the-current-artwork)
at 1×. Match the board grid, camera, head socket, body width, head-to-body
proportions, diamond paint, and separate cream layer. Check the neck join
with and without the bandana. Preserve source images, exact prompts and
earlier review revisions. Use Sea of Stars as a reference for pixel-art
craft and camera readability.

Keep registered runtime assets in [game/sluice/art](../../../game/sluice/art/),
comparison plates in [debug/sluice/art](../../../debug/sluice/art/), and
originals and evidence in [art/source](../../../art/source/) and
[art/review](../../../art/review/). Check other turn demos that reuse any
changed facing or body layer.

Use F5 to open Debug and **1**, **3**, **2** for the entry, 45° and exit
comparisons. Check artwork, static, live and pixel-difference panels on the
same grid. Open **Game**, steer the turn through tail clearance, and verify
that **F1** returns to Debug on the same turn. Follow the README for the
native capture and the eight-turn flow check. Record the route ID, pose or
frame, layer settings, and evidence for each finding.

## Archived twelve-pose workflow

Use the [factory reference](../../../animation/README.md) for explicit work
on the archived replay.

From the repository root, use the same versioned manifest and output directory for each stage.

```sh
manifest=versions/foxtrot/animation/east-to-south-ink-v3.json
output=/tmp/foxtrot-east-to-south-review
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/animation/animation_factory.py plan "$manifest" "$output"
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/animation/animation_factory.py register "$manifest" "$output"
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/animation/animation_factory.py review "$manifest" "$output"
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/animation/animation_factory.py capture "$manifest" "$output"
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/animation/animation_factory.py validate "$manifest" "$output"
```

Use `run` to execute the sequence in one command. Use `compare` with
`--previous-capture <output>` to line up two native sequences at the same
timestamps. Use repeated `--focus-frame <number>` for enlarged review pairs. Use `--previous <manifest>` with `review` or `run` for a matched before-and-after flipbook. Use `--fail-on-findings` with `validate` or `run` when automated findings should fail the command.

1. **Plan.** Specify the entry and exit, five-cell body path, socket, travel tangent, and intended gaze. Use 12 authored keys spanning the full signed 90° turn. Place gaze ahead of the travel tangent during approach. Use the same indexed coordinates for guide cards and engine comparisons. Review the numbered guide sheet at the native scale before drawing.
2. **Generate the full snake.** Make a full-board source sheet before extracting sprites. Show the whole snake in every pose at the same scale, with consistent head, body, tail, and bandana. Use neighboring full-snake poses to generate missing angles. Put the saffron wrap behind the raised jaw and keep the triangle and knot attached to the same physical sides as they pass behind the neck. Check the lower silhouette, belly, cloth, and shadow while each pose is still a whole composition. Keep the raw sheets and exact prompts. Reuse the same source panel and registered drawing at a shared endpoint. Record the sheet and panel crop for every pose with [manifest schema 2](../../../animation/README.md#start-with-a-full-snake-sheet).
3. **Register and review.** Use whole-pixel placement and nearest-neighbor uniform scaling. Record observed nose, crown, eyes, jaw, and cloth anchors along with socket and occlusion. Keep the guide on a separate layer. Compare outline weight on the same authored pose at native pitch. Check whether an apparent change already exists in the registered edge pixels. Inspect the clean and guided sheets and the exact-sprite flipbook. Read the painted muzzle, jaw and eyes as the head moves, particularly when the face nears the exit direction. Fix a bad angle or anatomy in artwork. Reorder or translate cels only when the painted features support that correction.
4. **Integrate and capture.** Open the [archived replay](../../../archive/turn_studies/sluice_twelve_pose_turns.tscn) explicitly with F6 or the launcher. Capture matched artwork and live Godot panels with identical board, crop, socket and scale for each key. Record the selected sprite, engine gaze and capture time. Review held cels and body motion independently. If testing morphed playback, inspect the generated frames for folded geometry, doubled features, cloth popping, and head jumps. Check neck seating and width, scale spacing, belly geometry and grounded contact shadow through each bend. Capture the complete route with guides on and off at 60 fps. Slow playback by holding frames.
5. **Report.** Share each completed stage with an evidence link and review note. For a defect, record the turn, pose or frame, timestamp where applicable, expected and observed behavior, originating stage, and screenshot or clip. Report automated findings, visual review, and the user's artistic approval independently. Keep failed or prior views available when they explain a revision.

## Assign roles

Foxtrot's [agent definitions](../../../.codex/agents/) cover artwork, sprite registration, Godot integration, and independent visual QA. When delegating, give each worker the assigned turn demos, pinned inputs, output paths, and relevant evidence. For archive work, include the pinned manifest and have the coordinator own changes to it. From a repo-root chat, read the role files explicitly when assigning the work.
