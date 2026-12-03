# Loading screen and player journey concepts

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-19-belly-jaw-runtime-v18.md) · [Next change](r23-01-magical-portal-centers.md)

Explore a cohesive loading screen and eleven solo, settings and recovery views, with a documented player journey and later campaign and duel branches.

Status: review pending. Change date: 2026-11-28.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

A standalone portrait loading proposal carries Charlie, the coral bandana and Twilight Forest plum masonry into a calm first-launch illustration. An eight-screen board explores Loading, Home, Bandana, Arena, Ready, Play, Pause and Results. A companion board shows Settings, Controls and Loading failed. All were created with the built-in image-generation tool using the retained arena, portrait and interface references.

The first journey board copied the extra blueberry and amber slug from the fixed arena reference. A targeted second version removes those foods from its four arena panels. Both original outputs and all four exact prompts are preserved. Scores, progress percentages, slider values and selected settings are illustrative.

The new player-journey guide defines first and return visits, Back navigation, saved bandanas, one-action replay, explicit resume, settings caller context, language selection, loading recovery and storage fallback. Campaign, local duel and install/update views remain later journey extensions at their existing milestones. The roadmap, game design, art guide and documentation index link the proposal.

Visual inspection checks the layout, readable labels, shared palette, one food per arena panel in v2 and settings/recovery coverage. The Ready concept omits full rule and input hints and the bandana view omits its small gameplay preview; those remain requirements in the guide. Generated anatomy, pixel scale and exact control sizing still need production fitting. These flattened concepts do not change gameplay or prove artistic approval, native rendering, accessibility or real-device behavior.

## Verification

Visual inspection completed for all four generated outputs. The optional Pillow verification attempt could not run because PIL is absent; macOS sips successfully identified all four PNGs: loading 1024 x 1536, both journey versions and settings/recovery 1448 x 1086. An initial related-link metadata format error was corrected before the successful history build. Owned-scope history checks pass for hashes, links, media inclusion and current source coverage. The factory gate confirms history integrity but remains blocked by six documentation links in concurrently updated shared guides to the absent epsilon/art/previews/round-19-preproduction/README.md; those art-preparation files belong to other work and were preserved. Shared-checkout work outside this task is excluded from current-file coverage, while documentation links remain global. No engine scripts or exports changed, so no Godot test or native capture was required. Visual approval, interactive implementation and desktop/phone acceptance remain pending.

```sh
python3 -c 'from pathlib import Path; from PIL import Image; files=sorted(Path("epsilon/art/previews/round-22-player-journey").glob("*.png")); assert len(files)==4; [(print(str(p), Image.open(p).size), Image.open(p).verify()) for p in files]'
sips -g pixelWidth -g pixelHeight -g format epsilon/art/previews/round-22-player-journey/loading-screen-v1.png epsilon/art/previews/round-22-player-journey/journey-board-v1.png epsilon/art/previews/round-22-player-journey/journey-board-v2.png epsilon/art/previews/round-22-player-journey/settings-recovery-v1.png
python3 history/tools/history.py build
python3 history/tools/history.py check --coverage-scope 'epsilon/art/previews/round-22-player-journey/**' --coverage-scope 'epsilon/art/source/round-22-player-journey/**'
python3 tools/factory.py verify --session epsilon-player-journey-concepts
```

## Images and artwork

### journey-board-v1.png

![journey-board-v1.png](../assets/7c/7cca971e12ed3c5dc32e8767907c8de12a9c22da76ecca6b81fdda75deae0061.png)

Live source: [versions/epsilon/art/previews/round-22-player-journey/journey-board-v1.png](../../versions/epsilon/art/previews/round-22-player-journey/journey-board-v1.png)

### journey-board-v2.png

![journey-board-v2.png](../assets/bc/bcc639adfdcd6845d477a527707419a5d534cba7c80826a5c59230ff2e6d6cd7.png)

Live source: [versions/epsilon/art/previews/round-22-player-journey/journey-board-v2.png](../../versions/epsilon/art/previews/round-22-player-journey/journey-board-v2.png)

### loading-screen-v1.png

![loading-screen-v1.png](../assets/f6/f693233546049eead61185f0396425cb07b1342ac4b134d9de641e95bac27a7f.png)

Live source: [versions/epsilon/art/previews/round-22-player-journey/loading-screen-v1.png](../../versions/epsilon/art/previews/round-22-player-journey/loading-screen-v1.png)

### settings-recovery-v1.png

![settings-recovery-v1.png](../assets/bc/bcb68db5e7ac4e6b6eebbbd5a7023a98e7ccb51a589dcffdb4177fe2663ff76b.png)

Live source: [versions/epsilon/art/previews/round-22-player-journey/settings-recovery-v1.png](../../versions/epsilon/art/previews/round-22-player-journey/settings-recovery-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/61/617d9eedad3fbe90635ab6e1ae87c4da7f09075a424f34a5ec4413d91f037f85.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [GAME-DESIGN.md](../assets/8f/8f9159f486d975ad45a27bc4c561989e8b82451480bd42761a45a21cb3efe3d4.md.txt) — [versions/epsilon/GAME-DESIGN.md](../../versions/epsilon/GAME-DESIGN.md)
- [PLAN.md](../assets/e6/e663aaa92438add0bf9de78992ad0c330e3dc03fea21fe032e991d08f9bc5f38.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/6f/6f7d09f6969ab0e9589ea75e18cd893baafb639e1ce10c5678a763422d33026a.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [USER-JOURNEY.md](../assets/c6/c6bffd896268d0f5678902b317342961062de7dc6707ecbd9cb9a049e386d5a1.md.txt) — [versions/epsilon/USER-JOURNEY.md](../../versions/epsilon/USER-JOURNEY.md)
- [README.md](../assets/ed/ed2ec047e62641fa824ab162aef73f52d6974419f366a98a6fdc192f91da891f.md.txt) — [versions/epsilon/art/previews/round-22-player-journey/README.md](../../versions/epsilon/art/previews/round-22-player-journey/README.md)
- [prompt-v1.txt](../assets/c4/c46fb92de5a6bdc23ea94e8348c81b6ec4cf62e94f2513fbee47774a59c15529.txt) — [versions/epsilon/art/source/round-22-player-journey/journey-board/prompt-v1.txt](../../versions/epsilon/art/source/round-22-player-journey/journey-board/prompt-v1.txt)
- [prompt-v2.txt](../assets/29/296abca9f26b3bf6c305bc05c2058df961f4590834d649d27d545195473427aa.txt) — [versions/epsilon/art/source/round-22-player-journey/journey-board/prompt-v2.txt](../../versions/epsilon/art/source/round-22-player-journey/journey-board/prompt-v2.txt)
- [prompt-v1.txt](../assets/1c/1c70165bdbdadc7b65b002218cb6ae375d64a1f4cc6a682e640a6dd252a9bdad.txt) — [versions/epsilon/art/source/round-22-player-journey/loading-screen/prompt-v1.txt](../../versions/epsilon/art/source/round-22-player-journey/loading-screen/prompt-v1.txt)
- [prompt-v1.txt](../assets/27/2768fc984a72ee6cb7775966d98354bf379ad92aae3edb49f989a5632cbac42d.txt) — [versions/epsilon/art/source/round-22-player-journey/settings-recovery/prompt-v1.txt](../../versions/epsilon/art/source/round-22-player-journey/settings-recovery/prompt-v1.txt)

## Related documentation

- [Player journey and screen responsibilities](../../versions/epsilon/USER-JOURNEY.md)
- [Versioned concepts, prompts and review notes](../../versions/epsilon/art/previews/round-22-player-journey/README.md)

## Archive record

14 source files, 14 distinct file contents. [Entry metadata](../entries/r22-01-player-journey-concepts.json) · [Snapshot hashes and provenance](../index.json)
