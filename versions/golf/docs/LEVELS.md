# Authoring Golf puzzles

Each biome has eight puzzles. Origins introduces movement and individual mechanics through Borrowed Time. Forest adds Patrol and combines growth, portals and plates in Two Places. Circuit opens with a patrol in Pulse, adds timed spikes to Relay, Loopback and Parallel, and ends with Synapse. Reef combines portals and gates with fruit and key collection. Glacier closes with longer routes through tighter spaces. The authored routes total 105, 135, 153, 352 and 433 steps respectively. Treat route length and the number of mechanics as design checks. Playtest the transitions with new players.

Preserve titles when moving puzzles so existing clears follow them. Keep the [previous catalog and compositions](../art/archive/before-balanced-campaigns/) for comparison. Run the campaign and flow tests after reordering to verify legacy positions, routes and unlocks.

Append a dictionary to `DATA` in [the catalog](../levels/catalog.gd). Use a unique title, a short hint and equal-width strings. Each shipped map uses 13 columns and 9 rows. The first character in the first row is cell (0, 0). Coordinates increase right and down. Keep the field order and double quotes used by the catalog so [the composition tool](../art/compose.py) can read it.

Omit `biome` for the plum Origins board. For other campaigns, add `"biome": "forest",` after the title using the appropriate ID (`forest`, `circuit`, `reef` or `glacier`). Circuit draws `f` as a charge. The biome determines campaign membership. Entries in `CAMPAIGNS` define unlock order. Keep titles unique across campaigns because saved clears and replays use them. All five styles use the same collision and growth rules. See [biome artwork](ART.md#biomes).

```gdscript
{
    "title": "Step Up",
    "hint": "Take the key, then turn north.",
    "rows": [
        ".............",
        ".............",
        "........E....",
        ".............",
        ".............",
        "..ooH...k....",
        ".............",
        ".............",
        "............."
    ],
    "dir": Vector2i.RIGHT,
    "solution": "R...U.."
},
```

| Cell | Meaning |
| --- | --- |
| `.` and `#` | Floor and solid wall. The outside edge is solid. |
| `H` and `o` | Head and body. Extend a single unambiguous chain behind the head, starting opposite `dir`. |
| `E`, `k`, `f` | One exit, keys and growth food. Collect every key. Set `"require_food": true` to require every fruit too. |
| `A` and `B` | Enter either end of the pair to arrive at the other on that tick. Use C and F for an optional second pair. |
| `S`, `P`, `D` | One shared circuit per level. Latch every switch and hold every plate to power all gates. |
| `b` | Boulder. Provide space behind it to push and space to turn away after positioning it. |
| `>`, `<`, `^`, `v` | Only enter while moving in the arrow direction. Departure is unrestricted. |
| `~` | Bridge that collapses when the tail leaves. A head following its own tail cannot reuse the bridge on that tick. Keep patrols off bridges and stones off both types of crossing. |
| `!` | Shield fruit. Counts as food, holds the tail and disables all spikes for this attempt before checking body hazards. Requires a spike tile. |
| `T` | Spikes. Safe at ticks 0–1, warning at 2–3, active at 4–5, repeating every six ticks. |

For a moving enemy, add a `"patrol"` array of `Vector2i(x, y)` cells. Start at index zero and advance one index per tick. Adjacent positions including the wrap must be identical or one cardinal step apart. Repeat cells to slow the enemy. See Patrol for a route that doubles back.

Each character in `solution` represents one movement tick. Start with an explicit direction. Use `U`, `D`, `L` and `R` for turns, and `.` to continue. End on the winning tick. The example moves four steps right and three up.

From the repository root, run `python3 versions/golf/art/compose.py` and review the populated composition before deriving any new runtime art. Run `versions/golf/tools/golf --headless --script res://tests/campaign.gd` to validate layouts and play the solutions through the session input queue and normal clock. Then steer the route in the actual game. Check approach space, turn cues, hazard warnings, alternate routes and quick retries. The automated run proves a legal route exists but cannot rate how it feels.

## Campaign checks

The winning routes exercise all 40 boards. The tests also check that a tight return in Crossroads hits the body, and that rushing straight into Borrowed Time or Patrol fails. Counterweight ends with a stone on each plate.

In Two Places the head starts at length three. Only the two fruit can extend it. The plate at (3, 4) is five steps from the gate at (10, 4), counting the jump from (4, 4) to (7, 4) as one step. Gate entry reads the plate before movement, so a five-cell snake can just enter as its tail releases the plate. The catalog flag `growth_food` tells the camera to point out the necessary fruit before the plate. It has no effect on the exit lock or game rules. Leave it unset for optional fruit. The winning replay reaches the plate on tick 11, crosses the portal on tick 13 and enters the gate on tick 16. Attempts with zero fruit, one fruit or a detour after eating both fail at the gate.

The test independently searches the board while ignoring heading and body collisions. Even with these extra freedoms the shortest plate-to-gate distance is five, the gate cannot be bypassed and the portal is necessary. No stone can hold the plate. This rules out a shorter snake taking a different route.

An early Lock & Key replay crossed the interior wall. An early Two Places replay turned south inside the gate. When revising a route, check the entire sequence through the exit, including the cell beyond each gate. The campaign check prints the failing tick, head position and impact cell.

### Exit direction

The original exit used one right-facing glyph on every board. Set `exit_dir` in the catalog to the snake’s heading on the winning step of the authored solution. This is a visual hint only. Approaching from any passable side still works. The campaign replay checks the final heading even when the solution ends with several straight steps. After changing the approach, regenerate the populated compositions and check the [open exits in campaign order](../art/review/exit-audit.png).
