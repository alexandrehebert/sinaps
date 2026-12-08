# Foxtrot animation factory

This page documents the archived twelve-pose replay. Use the
[five-turn capture procedure](../README.md#capture-and-review-the-current-artwork)
for current Foxtrot changes.

The factory takes a twelve-key signed quarter turn from its grid plan through
registered art, sprite playback, the native Godot viewport and validation.
The [local skill](../.agents/skills/foxtrot-animation/SKILL.md) and
[agent roles](../.codex/agents/) describe the artwork, registration, integration
and independent QA handoffs. The coordinator owns the manifest and assembled
evidence.

Use the original Sluice B pose sheet for the approved design, palette, camera
and scale. For pixel clusters, readable silhouettes and consistent top-down
projection, see [Sabotage Studio's Sea of Stars press kit](https://sabotagestudio.com/presskits/sea-of-stars/).

## Start with a full-snake sheet

For new turns, plan the numbered poses first. Generate the whole snake from
nose to tail against those guides before cutting any sprite. Use the same
board pitch, camera, head size, body width and length in every panel. Check
the neck join, belly, cloth attachment and shadow in the full composition.
Generate any missing yaw in another full-snake panel using the neighboring
panels as references. Use the same source panel when two turns share a pose.
Keep the original images and exact prompts in the project.

Use manifest schema 2 for this workflow. The `plan` command can run before
artwork is available. Before `register`, list the generated master sheets
and identify the full panel for every pose:

```json
{
  "schema_version": 2,
  "full_snake_sources": {
    "full-turn": {
      "image": "art/review/sluice-b-bandana-turn-concepts-v17/full-turn.png",
      "prompt": "art/review/sluice-b-bandana-turn-concepts-v17/full-turn-prompt.txt"
    }
  }
}
```

In each `turns[].poses[]`, set `full_snake` to a source ID and a whole-pixel
rectangle covering that panel:

```json
"full_snake": { "source": "full-turn", "crop": [9, 10, 496, 493] }
```

Use the selected panel to extract the head and cloth and to source the body
and tail treatment. The pose's `original` and `raster` describe the source
crop and prepared pixels for registration. For example, a sprite can use a
separate alpha mask to remove the board and keep the cloth silhouette.
Register at the planned socket, then compare the live turn to the complete
source panels. Registration preserves those panels under `full-snake/`
and records their sheet, crop and prompt in `registration.json`.
The tool checks the source references and crop bounds. Inspect the full
snake, yaw and artwork continuity during visual review. Historical schema 1
manifests remain reproducible with their original pipeline.

## Current crown outline

The [v6 comparison](east-to-south-crown-rim-v6-review.md) shows how the
same crown stroke reads on turn and straight poses. The factory removes
the baked dark crown band before Godot applies the shared outline.
Every cel keeps its original silhouette and the validation measures
crown movement from that silhouette.

## Shared outline v5

The [v5 comparison](east-to-south-shared-outline-v5-review.md) shows the head
and body drawn into one silhouette before outlining. The same two-pixel
edge continues around bends and the tail tip. The seven held drawings and
their travel timing remain the basis of the comparison.

## Heavier outline v4

The [v4 comparison](east-to-south-outline-v4-review.md) shows a heavier
edge at the same viewport scale. The [manifest](east-to-south-outline-v4.json)
uses `outer_ink_rgb` to add one native pixel outside each head cel.
The body carries a 2 px dark rim inside its mesh. The default still holds
seven drawn poses per turn.

## Outline and shorter pose sequence v3

The [v3 review](east-to-south-ink-v3-review.md) compares the current seven-pose
playback to the previous held sequence. Use
[east-to-south-ink-v3.json](east-to-south-ink-v3.json) to reproduce it.
`interior_edge_luma_cap` darkens the existing outer pixel of each interior
sprite during registration. This keeps the silhouette and shared endpoint
drawings exact. `omit_poses` sets the drawings used for playback.

## Held-cel v2

The [held v2 scene](../archive/turn_studies/sluice_twelve_pose_turns_held_v2.tscn) introduced the held artwork. The [v2 review](east-to-south-held-v2-review.md)
has the native comparison, cadence measurements, and west pose 11 finding.
For a fresh held capture, use [east-to-south-held-v2.json](east-to-south-held-v2.json)
with the commands below.

After capturing two revisions, compare their native PNG timelines.

```sh
python3 versions/foxtrot/tools/animation/animation_factory.py compare "$manifest" "$output"   --previous-capture /tmp/foxtrot-east-to-south-v1   --focus-frame 198 --focus-frame 200 --focus-frame 205
```

The comparison records socket deltas and pairs frames by timestamp. Held
playback checks visible pixels against the registered cels and records how
many frames each drawing stays on screen. A manifest can set
`turns[].playback` to `held` and mark interior keys with `omit_poses`. The
native scene selects from the remaining yaw keys. The sprite review still
shows all source keys.

## Reproduce the morphed v1 pilot

From the repository root, use the [Foxtrot Python environment](../README.md#python-tooling),
Godot 4.6 and FFmpeg with libx264. The launcher uses `GODOT_BIN` when set. The Python encoder also
accepts `FFMPEG` or the `imageio-ffmpeg` package. Open Foxtrot once in the
Godot editor to import textures, or run
`versions/foxtrot/tools/Launch-foxtrot.command --headless --editor --import --quit`.

```sh
versions/foxtrot/.venv/bin/python -m pip install imageio-ffmpeg
manifest=versions/foxtrot/animation/east-to-south-v1.json
output=/tmp/foxtrot-east-to-south-v1
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/animation/animation_factory.py run "$manifest" "$output" \
  --previous versions/foxtrot/animation/east-to-south-previous.json
```

Use a fresh output directory for each revision. Individual commands accept the
same manifest and output arguments. Run `plan`, `register`, `review`, `capture`,
and `validate` in order. The first three can run without a desktop. Native
capture needs a graphical Godot window. For a session where Godot must be
launched directly, create the directories, capture, and assemble in two steps.

```sh
mkdir -p "$output"/native "$output"/runtime "$output"/frames/clean "$output"/frames/guided
versions/foxtrot/tools/Launch-foxtrot.command --resolution 528x568 --max-fps 120 \
  --script res://tools/animation/capture_animation_factory.gd -- capture "$PWD/$manifest" "$output"
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/animation/animation_factory.py capture "$manifest" "$output" --native-ready
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/animation/animation_factory.py validate "$manifest" "$output"
```

Use `--fail-on-findings` for a nonzero exit when a metric flags a defect. The
existing south → west follow-up carries one artwork finding into the pilot.
The [visual report](east-to-south-v1-review.md) records what the reviewers saw.
Artistic approval is pending.

## Pilot evidence

| Stage | Files |
| --- | --- |
| Grid planning | [East → south guides](../art/review/animation-factory-east-to-south-v1/corner-01-guides.png), [south → west guides](../art/review/animation-factory-east-to-south-v1/corner-02-guides.png), [native panel coordinates](../art/review/animation-factory-east-to-south-v1/plan.json) |
| Artwork | [Original source crops](../art/review/animation-factory-east-to-south-v1/originals/), [original sheet](../art/review/animation-factory-east-to-south-v1/corner-01-originals.png), [guided contact sheet](../art/review/animation-factory-east-to-south-v1/corner-01-guided.png), [clean sheet](../art/review/animation-factory-east-to-south-v1/corner-01-clean.png) |
| Registration | [Transparent PNGs](../art/review/animation-factory-east-to-south-v1/sprites/), [authored atlases](../art/review/animation-factory-east-to-south-v1/registered/), [landmarks at 2×](../art/review/animation-factory-east-to-south-v1/corner-01-landmarks.png), [runtime atlases and endpoint cels](../art/review/animation-factory-east-to-south-v1/runtime/), [generated in-betweens](../art/review/animation-factory-east-to-south-v1/corner-01-in-betweens.png) |
| Sprite playback | [Exact source PNG frames](../art/review/animation-factory-east-to-south-v1/flipbook/), [4 fps flipbook](../art/review/animation-factory-east-to-south-v1/corner-01-flipbook.mp4), [prior and reordered side by side](../art/review/animation-factory-east-to-south-v1/corner-01-before-after.mp4) |
| Redraw trial | [Raw pose 11 output](../art/source/sluice-b-east-factory-pose-11-redraw-v1.png), [exact prompt](../art/source/sluice-b-east-factory-pose-11-redraw-v1-prompt.txt), [registered comparison](../art/review/animation-factory-east-to-south-pose-11-v1/corner-01-before-after.mp4), [late-key details](../art/review/animation-factory-east-to-south-pose-11-v1/late-poses-detail.png) |
| Native pairs | [East → south](../art/review/animation-factory-east-to-south-v1/corner-01-godot-pairs.png), [south → west](../art/review/animation-factory-east-to-south-v1/corner-02-godot-pairs.png), [selected sprite and time index](../art/review/animation-factory-east-to-south-v1/native-index.json), [east neck and corner](../art/review/animation-factory-east-to-south-v1/corner-01-neck-corner.png), [west neck and corner](../art/review/animation-factory-east-to-south-v1/corner-02-neck-corner.png) |
| Native two-turn motion | [Clean at 60 fps](../art/review/animation-factory-east-to-south-v1/native-clean-60fps.mp4), [guided at 60 fps](../art/review/animation-factory-east-to-south-v1/native-guided-60fps.mp4), [clean quarter speed](../art/review/animation-factory-east-to-south-v1/native-clean-quarter-speed.mp4), [guided quarter speed](../art/review/animation-factory-east-to-south-v1/native-guided-quarter-speed.mp4) |
| Validation | [Automated findings and measurements](../art/review/animation-factory-east-to-south-v1/validation.json) and [independent visual review](east-to-south-v1-review.md) |

The twelve authored drawings per corner are the source for 154 generated
in-betweens per corner at 15 steps per key interval. The footage was captured
from the graphical Godot viewport at one sample every 1/60 second. The 60 fps
videos include both endpoints, giving 313 samples per guide mode over the
5.2-second route. The 60 fps slow versions encode four copies of each sample.
FFmpeg decodes the files back to verify frame counts. The PNGs retain the
source pixels for the flipbook and selected native evidence.

The original twelve-pose launch setup is reviewable in
[the archived scene](../archive/turn_studies/sluice_twelve_pose_turns_before_factory.tscn). The [morphed v1 scene](../archive/turn_studies/sluice_twelve_pose_turns_morphed_v1.tscn) uses the
registered east atlas and the existing west strip. It eases into the first turn so the opening
frame draws the exact east cel.

## Plan and register the next corner

1. Start a new manifest and output directory. For the next bend from west,
   use west → north or west → south. Set an orthogonal route that starts
   far enough before the first corner to fit the full 312 px body and the
   planned gaze lead. The pilot uses a 64 px tile pitch and the 495 × 495
   board at viewport offset `[16, 38]`.
2. Use the following layout for an opposite-sense route example. Every interior
   waypoint is a corner. Set corner arcs within half of a tile. Use
   `plan` before any art is registered and pass the numbered guide cards
   to the artwork role.

   ```json
   {
     "schema_version": 1,
     "id": "east-south-east-example",
     "layout": {
       "tile_pitch": 64, "body_length": 312,
       "panel_size": [495, 495], "panel_origin": [16, 38],
       "travel_px_per_second": 115
     },
     "route": {
       "waypoints": [[27, 99], [411, 99], [411, 227], [475, 227]],
       "radius": 22, "lookahead": 24
     },
     "native": { "generated_route": true, "viewport": [528, 568] }
   }
   ```

3. At each of the 12 keys record a distinct artwork ID, signed gaze and the
   visible state of each cloth anchor. Use the exact outgoing source and
   artwork ID for the next turn's first pose. The generated route shares
   the socket, body path, station, and gaze at the middle of the connecting
   straight. Both rotational senses use the same art registration rules.
4. Register and inspect the drawings at native pitch. Revise a single pose
   by replacing its `original` and `raster` specs or changing its whole-pixel
   translation. Retain the raw images and prompts. A superseded pose keeps
   its cited source and review outputs. Use `--previous` to regenerate
   matched comparisons.
5. The generic route scene loads the generated atlases and warp points
   directly through the capture command. Move a checked strip into the
   intended gameplay scene only after native review. Review a new facing's
   neck and projected shadow explicitly. The generic north previews use the
   south shadow because the approved sheet has no north shadow artwork.

### Manifest fields

- `approved_source` points to the Neutral B master. Asset paths are relative to
  Foxtrot. The pilot obtains its guide data from the actual default scene.
  Its `native.turns` records each signed angle interval and scene node.
  A generic route uses the `layout`, `route` and `native.generated_route`
  fields above.
- `turns[].poses[]` lists one-based key numbers, unwrapped signed
  `gaze_degrees`, source provenance, the registered sprite recipe, landmarks
  and warp vertices. `original.crop` and `raster.crop` are
  `[x, y, width, height]` in the source image. `raster.socket`,
  `landmarks`, and `warp_points` use coordinates relative to that crop.
  `turns[].socket` is the whole-pixel target inside the cel. A
  single `raster.scale` applies to both axes with nearest-neighbor sampling.
  An optional crop-sized grayscale `alpha_mask` or `alpha_cutoff` prepares
  transparent paint. An `underlay` can carry the shared knot layer.
- The `landmarks` are visual observations. Use null for a covered landmark
  and record whether the nose point represents one nostril or the midpoint.
  Ordered `warp_points` define morph topology separately. Keep intentional
  occlusion and left/right physical cloth attachments in the manifest.
- `gaze_check` selects a calibrated signed projection interval and axis.
  It measures the painted nose relative to the crown, with an optional
  measured raster crown band. Apply it where the markers have the same
  visual meaning across poses. The measurements indicate progression in
  this camera projection. Independent visual QA still checks the face,
  proportions, silhouette, bandana, body texture and shadow.
- `runtime`, `thresholds`, `evidence` and `capture_command` identify the
  promoted assets and reproducible checks. Stage output stores original
  crops and authored sprites separately from generated frames.

Run the regression tests from the repository root.

```sh
python3 -m unittest discover -s versions/foxtrot/tools/animation -p 'test_animation_*.py'
```

For the reproduced opposite-sense example, pass
[east-south-east-native-fixture-v1.json](east-south-east-native-fixture-v1.json)
to `run`. It reverses the authored east → south sequence for the south →
east sweep. The [native 60 fps capture](../art/review/animation-factory-east-south-east-fixture-v1/native-guided-60fps.mp4)
and [validation](../art/review/animation-factory-east-south-east-fixture-v1/validation.json)
verify the renderer and handoff. This route has its own lighting and body
fit review pending.

The factory verifies signed gaze, landmark jumps, palette shifts, socket
alignment, morph triangle areas and identical turn endpoints. The tests
exercise all eight directed turns and both same-sense and opposite-sense
handoffs. Review examples for body and cloth defects are in the [visual
review](east-to-south-v1-review.md).
