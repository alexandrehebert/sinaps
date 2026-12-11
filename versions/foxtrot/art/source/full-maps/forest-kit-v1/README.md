# Forest kit v1

The Forest uses three pieces. The repeatable floor comes from an open
patch of the [approved First Bites clearing](../live/forest-repeat-floor-first-bites.webp).
Each level can add its own landmark artwork. Plants are independent
native-size sprites cut from the same First Bites painting.

| Map | Layout | Populated working artwork |
| --- | --- | --- |
| First Bites | [Placement and gameplay anchors](first-bites.json) | [Painted clearing with shared scenery, fruit altars, Charlie, and gate](first-bites-populated.webp) |
| The Key | [Placement and gameplay anchors](the-key.json) | [Clearing, Charlie, key, and gate](the-key-populated.webp) |
| Portal Crossing | [Placement and gameplay anchors](portal-crossing.json) | [River, portals, key, and gate](portal-crossing-populated.webp) |
| Vortex Riff | [Placement and gameplay anchors](vortex-riff.json) | [Precipice, portals, carvings, and gate](vortex-riff-populated.webp) |
| Threefold Gate | [Placement and gameplay anchors](threefold-gate.json) | [Sanctuary, fruit, pressure plates, and gate](threefold-gate-populated.webp) |

The layout files place everything in board pixels at a 62 px cell pitch.
Rivers and the ravine are cropped along their banks and keep their registered
origins. Gate surrounds sit in their own sprites above the floor. The river
and ravine continue vertically beyond the board.

The gameplay layout comes from `sluice_map_layout.gd` and the Forest
configuration in `sluice_forest_levels.gd`. The session owns the live run. The kit
JSON mirrors its board and gameplay anchors for authoring and adds planting
pivots, draw roles and landmark crops. The First Bites `preview_altars` are
illustrative placements in the existing proof. The live game samples its
own forage cells. [Foundation checks](../../../../docs/audit/forest-map-foundation.md)
compare the real anchors, collisions and art registrations.

The [kit manifest](kit.json) records the floor sample, plant silhouettes,
and planting pivots. The art bake trims painted dirt and cast shadows from
between the leaves. The live scene bends the plant tips while keeping the
roots fixed. Foreground plants draw over Charlie using their own alpha.

Earlier full-map paintings and the [First Bites kit study](first-bites-kit-study.webp)
remain available as source references. The runnable scenes load only the
shared floor and the placed pieces.

Single-map bakes previously wrote shared floor and plant textures while
leaving other proofs and scene offsets stale. The bake requires `--all`.
The kit manifest names the owning scene for every layout. Each scene declares
its floor, scenery and any channel resources. The bake stages all layouts,
checks scene-local references and native channel origins, and rejects links
to missing staged resources or unregistered consumers in the active
`game/` and `debug/` trees. Use literal Godot resource paths for kit art so
the validator can find its owners. It also resolves imported kit texture UIDs
and checks scene inheritance and instancing of the registered maps.

The original First Bites overlay used to fail this guard because it instances
the existing board. `validate_preview` recognizes only the declared diagnostic
wrapper with an unchanged Game instance. Keep the wrapper test and the real
`--all --check` run together. A new board, property override, extra instance,
nested child or direct kit reference needs review. Never exempt all of Debug.

A reported file replacement error triggers rollback;
an interrupted process or a failed rollback can still require manual
recovery. Check for existing edits to generated proofs, scenes and textures
and preserve or integrate them before running the bake. Rebuild all maps
with the [Foxtrot Python environment](../../../../README.md#python-tooling),
then run the map registration check:

```sh
(
set -eu
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/art_pipeline/prepare_forest_kit.py --all
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/art_pipeline/check_map_registration.py
)
```

Append `--check` to `--all` to build in memory and compare the staged scenes
and decoded artwork with the current files. That path preserves the original
files on disk. Exercise the guard with:

```sh
versions/foxtrot/.venv/bin/python -m unittest discover -s versions/foxtrot/tests -p 'test_forest_kit_bake.py'
```

Changing the food, snake, portal, gate or other artwork included in populated
proofs can also require regenerating affected proofs. Those inputs have
separate source pipelines and may serve maps or biomes outside this kit.
Before rebuilding,
review the dependencies and existing working-tree changes; these commands
write generated files. The check detects bake drift, not visual quality:
review all affected compositions and live scenes as described in the
[verification guide](../../../../VERIFICATION.md).
