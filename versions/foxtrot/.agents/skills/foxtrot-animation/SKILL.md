---
name: foxtrot-animation
description: Plan, draw, register, revise, and verify SINAPS Foxtrot snake turns, including exact sprite playback and native Godot handoffs between consecutive quarter turns.
---

# Foxtrot animation

Read [Foxtrot's instructions](../../../AGENTS.md) and [plan](../../../PLAN.md).
For the current five-turn build, start from its
[native Godot captures](../../../README.md#capture-and-review-the-current-artwork).
Match its body width, head-to-body proportions, diamond paint, separate cream
layer, head socket, camera, and grid. Use Sea of Stars as a reference for
pixel-art craft and camera readability. Preserve each source image, prompt,
and earlier review revision. Verify the turn through tail clearance and
publish the guided artwork, static, live, and pixel-difference comparisons.

## Archived twelve-pose workflow

Use the [factory reference](../../../animation/README.md) for explicit work
on the archived replay.

From the repository root, use the same versioned manifest and output directory for each stage.

```sh
manifest=versions/foxtrot/animation/east-to-south-ink-v3.json
output=/tmp/foxtrot-east-to-south-review
python3 versions/foxtrot/tools/animation/animation_factory.py plan "$manifest" "$output"
python3 versions/foxtrot/tools/animation/animation_factory.py register "$manifest" "$output"
python3 versions/foxtrot/tools/animation/animation_factory.py review "$manifest" "$output"
python3 versions/foxtrot/tools/animation/animation_factory.py capture "$manifest" "$output"
python3 versions/foxtrot/tools/animation/animation_factory.py validate "$manifest" "$output"
```

Use `run` to execute the sequence in one command. Use `compare` with
`--previous-capture <output>` to line up two native sequences at the same
timestamps. Use repeated `--focus-frame <number>` for enlarged review pairs. Use `--previous <manifest>` with `review` or `run` for a matched before-and-after flipbook. Use `--fail-on-findings` with `validate` or `run` when automated findings should fail the command.

1. **Plan.** Specify the entry and exit, five-cell body path, socket, travel tangent, and intended gaze. Use 12 authored keys spanning the full signed 90° turn. Place gaze ahead of the travel tangent during approach. Use the same indexed coordinates for guide cards and engine comparisons. Review the numbered guide sheet at the native scale before drawing.
2. **Generate the full snake.** Make a full-board source sheet before extracting sprites. Show the whole snake in every pose at the same scale, with consistent head, body, tail, and bandana. Use neighboring full-snake poses to generate missing angles. Put the saffron wrap behind the raised jaw and keep the triangle and knot attached to the same physical sides as they pass behind the neck. Check the lower silhouette, belly, cloth, and shadow while each pose is still a whole composition. Keep the raw sheets and exact prompts. Reuse the same source panel and registered drawing at a shared endpoint. Record the sheet and panel crop for every pose with [manifest schema 2](../../../animation/README.md#start-with-a-full-snake-sheet).
3. **Register and review.** Use whole-pixel placement and nearest-neighbor uniform scaling. Record observed nose, crown, eyes, jaw, and cloth anchors along with socket and occlusion. Keep the guide on a separate layer. Compare outline weight on the same authored pose at native pitch. Check whether an apparent change already exists in the registered edge pixels. Inspect the clean and guided sheets and the exact-sprite flipbook. Read the painted muzzle, jaw and eyes as the head moves, particularly when the face nears the exit direction. Fix a bad angle or anatomy in artwork. Reorder or translate cels only when the painted features support that correction.
4. **Integrate and capture.** Open Foxtrot's current F5 scene and verify the integrated default. Capture matched artwork and live Godot panels with identical board, crop, socket and scale for each key. Record the selected sprite, engine gaze and capture time. Review held cels and body motion independently. If testing morphed playback, inspect the generated frames for folded geometry, doubled features, cloth popping, and head jumps. Check neck seating and width, scale spacing, belly geometry and grounded contact shadow through each bend. Capture the complete route with guides on and off at 60 fps. Slow playback by holding frames.
5. **Report.** Share each completed stage with an evidence link and review note. For a defect, record the turn, pose or frame, timestamp where applicable, expected and observed behavior, originating stage, and screenshot or clip. Report automated findings, visual review, and the user's artistic approval independently. Keep failed or prior views available when they explain a revision.

## Assign roles

Foxtrot's [agent definitions](../../../.codex/agents/) cover artwork, sprite registration, Godot integration, and independent visual QA. Give each worker the pinned input version, assigned output paths and the relevant stage evidence. The coordinator owns the shared manifest and checks the combined result. When running a chat from the repository root, the same role files can be read and passed to workers explicitly.
