# Golf rules

[World](../simulation/world.gd) owns one attempt. Construct a fresh world from a validated [level](LEVELS.md) to restart. The session controls when to advance it. Waiting for the first direction, pausing, drawing and playing sounds never advance the board.

## Classic

The [12 × 10 arena](../art/classic.svg) starts with a three-cell snake facing one fruit. After every pickup the world chooses uniformly from unoccupied cells using the run seed. The final pickup fills the board and wins without spawning another fruit. Body and edge collisions end the run. The score is total length, including the initial three cells. [Classic speed](../levels/classic.gd) is `base + 0.02 × clamp(length − 3, 0, 30)`. Campaign keeps its 285 ms step in every biome.

| Biome | Starting speed | Speed at length 33 and above |
| --- | ---: | ---: |
| Origins | 1.00× | 1.60× |
| Forest | 1.15× | 1.75× |
| Circuit | 1.30× | 1.90× |

Changing biomes on Home applies the new base when you resume Classic. Your growth bonus, progress through the current step, body and food positions stay intact. The best length is shared. All pickups remain edible.

## One Campaign movement tick

1. Ignore calls after a win or loss. Clear the previous events, increment the tick and accept one cardinal direction. Continue straight on a missing, malformed or reverse command.
2. Inspect the adjacent entry cell and its portal destination, if any. Determine growth from the destination. Check walls and bounds, gate power, raised spikes, exit requirements, both cells against the retained body, then the push destination. A blocked move ends the attempt at the previous pose. Adjacent blockers, including the snake’s own body, mark the shared edge. A blocked destination across a portal marks the far mouth itself. No rock, pickup or patrol moves on that failed attempt.
3. Move a pushed stone, prepend the new head and shift the portal breaks. Eating one fruit adds one segment by keeping the old tail. Otherwise drop the tail, allowing the head or pushed stone to enter its vacated cell. Collect food and keys.
4. Latch switches, compare old and new plate occupancy and update power for the next entry. Occupancy changes are simultaneous. A stone leaving a plate as the head takes its place causes no flicker.
5. Resolve the patrol against the movement, then spikes against the resulting body. A hazard hit records the resulting logical state. The renderer stops at first contact. A fatal move onto an open exit still loses.
6. Award victory on surviving head entry into the exit. All keys are required. A level with `require_food` also requires every fruit.

The ordered `events` list records changes as they happen. Each entry carries a type and a cell. A portal event identifies the destination and a push event identifies the stone's new cell. A loss records `reason` and `impact`. Final events stay available with the terminal pose, so consume them only once per tick.

## Portals

Entering either mouth spends one step and lands directly on its partner with heading unchanged. Only a new step **into** a mouth triggers travel. The player can turn on the very next step. A quick return can hit a segment still occupying either mouth. Regular tail release applies at both ends.

Each outstanding break has a segment index and a source mouth. At index `i`, segment `i` sits on the destination side of the break and `i+1` approaches the source. Increment the index on each move and retire it when there is no longer a following segment. Growth keeps the tail, extending the crossing. The renderer can split the path at these indices without deriving jumps from distance. The campaign uses A and B. The simulation tests add C and F to exercise two simultaneous crossings. The extra mouths have distinct glyphs in the [crossing study](../art/portal-pair-study.svg).

## One circuit per board

Each control's cell identifies it. Head contact permanently latches a switch for that attempt. A plate responds to any segment or stone. Every switch must be latched and every plate covered for gates to admit the head. Gate entry samples **pre-move** power. If the tail releases a plate on that step, entry succeeds and the occupied gate waits for the body to clear. While unpowered it rejects new head entry, even on the step its last occupant would leave. This timing makes body length decisive in [Two Places](LEVELS.md#campaign-checks).

The head can push one stone one cell straight ahead onto free floor or a plate. Walls, edges, retained body, other stones, pickups, switches, gates, exits, portals, spikes and the entire patrol track block pushes. A blocked push ends the attempt. A stone can become stranded in a corner. Restart restores the initial arrangement.

## Hazards

The patrol occupies route index zero at spawn. Its new position is `route[tick % route.size()]`. Adjacent route indices, including the wrap, differ by at most one cardinal step. Repeated cells hold position. The track must avoid walls, gates, stones, switches and plates. The first position must be clear of the snake.

Contact with the resulting body, simultaneous arrival at a portal source or a head-on swap across a traversed edge kills the snake. Check each segment against the **previous** breaks so a trailing segment uses the local edge to the source mouth. Testing only final positions misses a swap with a one-cell snake and a patrol at the source. A patrol may enter a vacated tail cell without crossing the departing segment.

Spikes share a six-step cycle. Remainders 0 and 1 are safe, 2 and 3 warn, and 4 and 5 strike any occupying segment. The old sound followed the orange warning and the dots reset at each color change, two steps before activation. Count down 4, 3, 2, 1 through safe and warning, then 2, 1 while raised. Emit the spikes event on step 4 before any blocked move can return. It drives one red pulse per tile and one shared sound even when multiple traps rise. Reduced motion suppresses the pulse and leaves the dots and audio intact. Check the full cycle in Borrowed Time and verify the sound also plays on a fatal step 4 entry. The cycle begins at tick zero and advances with the snake.

## Verification

A previous exception forced every non-patrol loss to the end of its movement. Spikes rising under a retained segment could advance the head and tail a whole cell in one frame. All losses now start at the previous pose, with movement only when actors still need to approach each other. Keep the head facing its prior direction when a turn is blocked. For local contact, keep the ring and burst together on the shared edge. Never average positions from disconnected mouths.

Run [collision playback](../tests/collisions.gd) through `versions/golf/tools/check`. Check first and last frames as well as the logical result. For a manual tail hit in Borrowed Time, use `RU.RD.R...` (a dot continues forward). The earlier test route that went up twice from spawn hit a wall on tick 2. Start by moving right so the head can take the detour and leave the tail on the spike at tick 10.

Patrol losses used to force the final movement fraction to one, snapping the snake and patrol onto the same cell. Keep the logical impact cell for replay checks. For the player, interpolate the fatal step only until the centers are one cell apart and put the burst and marker at their midpoint. An adjacent swap or a hit on an occupied segment stops immediately. Check a direct run to the right in Patrol and the player scene fixtures for head-on, perpendicular, swap and tail hits.

Spikes originally checked the head only after advancing the body, so a fatal entry snapped the snake onto the tile. Run straight right in Borrowed Time and check that the entire snake stops on tick 4 with the ring and burst halfway between head and spikes. Keep testing strikes under the tail separately. Those mark the occupied cell.

Run `versions/golf/tools/golf --headless --script res://tests/rules.gd` from the repository root. [Rule tests](../tests/rules.gd) use small boards to isolate ordering, including simultaneous gate release and entry, portal growth, source-mouth patrol hits and a tail strike on exit. When changing plate behavior, leave a free destination beyond the stone in the release test. An earlier fixture put a gate there, so the blocked push ended the run before the plate could release.

To add a mechanism, define its symbol and constraints in [Layout](../simulation/layout.gd), expose its cell set in World and implement its rule in the appropriate tick phase. Add a small ordering test, a populated composition and a visible state in the board renderer. Use gameplay events for feedback. Finally exercise the interaction in a level and its winning replay.
