# Working in Epsilon

These rules apply to the retained Epsilon project and supplement the
[repository instructions](../../AGENTS.md). See the [Epsilon roadmap](PLAN.md)
for its remaining work.

## Visual and gameplay contracts

- **Twilight Forest v10 is the approved appearance reference.** Keep its camera scale, materials and rendering as the visual baseline. Current arena placement is authoritative on the grid: center food by its edible volume and build Charlie from the shared cell-centered path. Original illustration coordinates belong only to historical comparisons; do not restore them to the current implementation. Fixed art, moving studies, game rules, artistic approval and platform verification remain separate milestones. [Approved reference](art/previews/round-17-arena/reference-pose/README.md)
- The world is 2D with a grid and dynamic joystick. Customization changes the bandana. Clearing and Twilight Forest are separate biomes. [Game design](GAME-DESIGN.md)
- Follow the first illustration for Charlie's anatomy and the approved Godot scene for rendering. Fit head, neck, bandana, body and tail on a shared master before separating layers. Check the joins in motion and midway through turns. [Coordination](COORDINATION.md)
- Center food by the bounding rectangle of its main volume. Leaves, feelers, outlines and shadows are excluded. Allow visual overflow. Ordinary food occupies one logical cell, scores one point and grows one segment. Keep eight appearances per produced biome. [Food and biomes](FOOD-AND-BIOMES.md)
- Use the project image-generation workflow for new bitmap artwork and retouching. Preserve exact prompts and original outputs. Use export scripts for crops, calibration, packing and comparisons. [Art direction](ART-DIRECTION.md) · [Art archive](art/README.md)

## Keep the guides current

- Review the relevant Markdown guides before closing a gameplay, animation, controls or visual change. Update any rules, examples, diagrams or review evidence the change makes stale.
- Use [Game design](GAME-DESIGN.md) for rules and controls, [Coordination](COORDINATION.md) for movement and animation, and [Art direction](ART-DIRECTION.md) for visual conventions. Update [the plan](PLAN.md) or [production notes](PRODUCTION.md) when milestone status or verification changes.
- Include updated guides in the same history entry. If the guides still accurately describe the result, leave them as they are.

## Verification

- Run `versions/epsilon/tools/check_godot.sh` from the repository root after changing Epsilon scripts or exports. Record new native captures for rendering changes and include them in the change entry.
- Follow the [shared Godot launch rule](../../AGENTS.md#version-specific-verification) for graphical and headless work, including `check_godot.sh`. Use the launcher's project log directory. [Production notes](PRODUCTION.md#verification)
- Engine checks do not prove artistic approval or phone behavior. Report the actual scene, captures and platform checked.

## Epsilon delivery workflow

For substantive Epsilon work, use the [delivery skill](.agents/skills/sinaps-delivery/SKILL.md) and [factory guide](docs/engineering/FACTORY.md). Start a session from the repository root with `python3 versions/epsilon/tools/factory.py start <task-id>`. Record significant changes in the shared immutable history and finish with `python3 versions/epsilon/tools/factory.py verify --session <task-id>`. The factory does not apply to other versions.

Run Epsilon factory tests with `python3 -m unittest discover -s versions/epsilon/tools -p 'test_factory.py'`; shared history checks remain at `history/tools/`.
