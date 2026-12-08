# SINAPS Epsilon

Epsilon is the retained Godot design, art and movement-review project.
[Foxtrot](../foxtrot/README.md) is the current SINAPS version. For work
specifically on Epsilon, use its [roadmap](PLAN.md) and scoped
[instructions](AGENTS.md).

**Twilight Forest v10 is Epsilon's approved fixed visual reference.**
The approval covers the arena, Charlie's bent profile pose, and the
rendered materials and shadows. The integrated moving build still needs
artistic acceptance, playable solo integration, and WebGL and real-phone
verification. [Approved comparison](art/previews/round-17-arena/reference-pose/comparison-v10.png)

**Bandana v6 was rejected and further bandana work is on hold.** The
retained review still includes the folded fabric and its engine evidence.
[Bandana v6 review](art/previews/round-62-bandana-game/README.md) ·
[User feedback](art/previews/round-62-bandana-game/REVIEW.md)

## Open the review

From the repository root, run the [macOS arena launcher](Launch-arena.command)
or open [the Epsilon project](project.godot) in Godot 4.6.3 and run it.

```sh
versions/epsilon/Launch-arena.command
```

**Charlie · 2D** replays the head-led rig on the Twilight Forest board.
**Arena** freezes the same renderer. Choose from three routes and five
lengths, scrub the timeline, or toggle subtle motion. **B** toggles the
bandana, **D** guides, **G** grid, **O** shadows, and **V** the 2× detail
view. Use **Space** to pause and **.** to step a frame. The board shows
food in place for review. Earlier turn, feeding and motion studies are
available from the [review launchers](tools/launchers/).
[Integrated map review](art/previews/round-52-charlie-map/README.md)

## Browser proof

Epsilon's Web preset packages the integrated map. Install the
[pinned export template](tools/web-toolchain.json) and run
`python3 versions/epsilon/tools/export_web.py` from the repository root
following the [shared Godot launch rules](../../AGENTS.md#version-specific-verification).
Serve the output over HTTP locally or HTTPS for device review. The
[earlier browser proof](art/previews/round-19-web-proof/README.md) records
desktop Chromium checks of the East-only study and the bilingual loader.

## Documentation

| Topic | Guides |
| --- | --- |
| Design and remaining work | [Roadmap](PLAN.md) · [Game design](GAME-DESIGN.md) · [Player journey](USER-JOURNEY.md) |
| Art and animation | [Art direction](ART-DIRECTION.md) · [Food and biomes](FOOD-AND-BIOMES.md) · [Coordination](COORDINATION.md) |
| Build and delivery | [Technical stack](STACK.md) · [Production and verification](PRODUCTION.md) · [Epsilon factory](docs/engineering/FACTORY.md) |
| Earlier studies | [Visual review history](docs/REVIEW-HISTORY.md) · [Animation retrospective](ANIMATION-RETROSPECTIVE.md) · [Art archive](art/README.md) · [Shared changelog](../../CHANGELOG.md) |
