# First Bites layer and motion prototype

First Bites Phase 2 feasibility review. The [approved First Bites composition](../first-bites-copper-maple-phase1-v2/first-bites-clean.png) sets the art direction. This prototype tests separating a handful of its forest and gameplay elements. Portal Crossing is out of scope and unapproved.

## Play and inspect

[Play the isolated local Web build](http://127.0.0.1:58942/) while its review server is running. Focus the canvas. Arrow keys or WASD steer Charlie and R restarts. G toggles the environment and actors to expose the uninterrupted soil. C toggles the left amber crown while its trunk stays planted.

[Full native frame](review/ready.png) · [Bare ground](review/soil-only.png) · [Forest, altar and depth comparison](review/layer-evidence.png)

[Charlie turning and collecting berries](review/forage-motion.webp) · [Gate travel](review/gate-motion.webp). Both animations contain native-size crops of a rendered run, with longer holds at the endpoints. The forage sequence samples eight simulation ticks per frame and the gate samples three, at 60 simulation ticks per second.

## What the prototype demonstrates

- A separate soil surface extends beneath every sample prop. Crown, trunk, fern and stone have separate silhouettes. Crown and fern motion use local attachment points. Procedural contact shapes stay anchored at ground level.
- The new berry sits on an independent empty plinth. Collecting the berry advances the game score. The [unobstructed plinth after collection](review/altar-empty-clear.png) stays at the same anchor as the [occupied altar](review/altar-full.png).
- The arch, recessed passage and two sliding panels respond to the actual exit state. The review route collects three items and crosses the open threshold. The gate uses no frame swaps.
- The 13 × 9 board uses a 62 px cell pitch. Gold Charlie uses Foxtrot’s live motion, eyes, body and bandana. The berry is the representative revised forage. The other two pickups use their existing art.
- In a separate staged depth test, a 25-segment Charlie bends past one stone at two depths simultaneously. The body cover is evaluated by segment. Charlie’s cast shadow is hidden for this diagnostic so its pixels cannot affect the comparison.

## Verification

Run `python3 verify.py` in this folder with Pillow and NumPy installed. It compares three native screenshot regions against the clean ground and checks the [state trace](review/trace.json) for berry removal, partial and full panel travel, three pickups and the exit at cell (6, −1). It also compares the [registered stone](review/depth-registered.png) against controls with [cover disabled](review/depth-unmasked.png), [the actor hidden](review/depth-rock.png) and [both hidden](review/depth-bare.png). All 1,674 eligible far-body pixels and 2,330 near-body pixels matched their expected surface within six RGB levels per channel. Native review aperture was 1460 × 888.

## Reproduce the isolated project

Run `python3 stage.py /private/tmp/foxtrot-first-bites-review/project` with Pillow and a fresh destination. The stager copies the local Foxtrot baseline and installs the prototype and samples in that disposable project. Launch the copied project using its own `tools/Launch-foxtrot.command`. The original project’s art-source directory is excluded from Godot import. The standalone Web build includes the First Bites scene and its dependencies.

[Layer setup and motion](prototype.gd) · [Isolated project builder](stage.py) · [Sample extraction](prepare.py) · [Original generated sheets and prompts](sources/) · [Prepared sample parts](kit/)

## Limits for review

One tree silhouette and a palette variation are repeated to exercise assembly. This is a mechanical and visual sample. It does not establish final forest density, the complete source composition’s silhouettes, every snake profile or pose, or arbitrary prop overlap. Depth evidence covers one stone and one staged body configuration. The native landscape aperture was tested. Cross-map reuse and other viewport sizes have not been evaluated. The prototype is awaiting visual approval.
