# Motion v6: body follows the grid

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r18-05-motion-v5.md) · [Next change](legacy-zeta.md)

Replace measured illustration coordinates with cell-center straight runs and rounded turns.

Status: review pending. Change date: 2026-11-28.

Date follows the recorded implementation session. Motion studies remain separate from artistic approval of the fixed arena.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

The moving body reused fractional positions from the first illustration, leaving long sections off the cell centers even after food and head placement were corrected.

The new route follows cells (2,8), (3,8), (3,4), (6,4), (6,6), then east to the head. Straight sections use exact center axes on the 48 px grid, with 20 px radius rounding inside the four turn cells.

The guide displays the sampled centerline and route cell centers. Dense path and rendered-body checks cover movement and growth. The twelve Godot suites and native checks passed for this change; the fixed approved v10 pose remains separate.

The saved screenshot formerly named “ChatGPT Image Nov 28, 2026, 10_43_44 PM.png” is byte-identical to the v6 initial guide capture. Both original paths share one immutable snapshot.

```mermaid
flowchart LR
  Tail["Tail: cell 2,8"] --> A["Turn: cell 3,8"]
  A --> B["Turn: cell 3,4"]
  B --> C["Turn: cell 6,4"]
  C --> D["Turn: cell 6,6"]
  D --> Head[East-facing head]
```

## Videos

### motion-v6.mp4

<video controls preload="metadata" src="../assets/d3/d3a0b243296d3b9ec9f9949d02f4a3ae48936b926b991d2abd87f3e8d3352580.mp4" poster="../assets/25/25db9c3f5134cd48bda816f2e1c7f0f0ee8b038c47892a566380060a869d7429.png"></video>

[Open video](../assets/d3/d3a0b243296d3b9ec9f9949d02f4a3ae48936b926b991d2abd87f3e8d3352580.mp4)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-v6.mp4](../../versions/epsilon/art/previews/round-18-motion/motion-v6.mp4)

## Images and artwork

### motion-complete-v6.png

![motion-complete-v6.png](../assets/e1/e13564907e0ec15be21de219802cee3bbe2c0f6d2aefe6a7f87d13350d487c4c.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-complete-v6.png](../../versions/epsilon/art/previews/round-18-motion/motion-complete-v6.png)

### motion-contact-v6.png

![motion-contact-v6.png](../assets/86/86ec250d8262a5a1966b4b53025e1dad7bff1bd624df55640d58b2fb7c384a23.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-contact-v6.png](../../versions/epsilon/art/previews/round-18-motion/motion-contact-v6.png)

### motion-digestion-v6.png

![motion-digestion-v6.png](../assets/ff/ffc75f6a2d6d8f9a8a491bde836bee39d8700dca0908b647c091de2e6aa28b5c.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-digestion-v6.png](../../versions/epsilon/art/previews/round-18-motion/motion-digestion-v6.png)

### motion-growth-early-v6.png

![motion-growth-early-v6.png](../assets/a4/a48883b418482bbedff0df8d5cdd5c728497f816fb667e6420f1b7affd8e4abb.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-growth-early-v6.png](../../versions/epsilon/art/previews/round-18-motion/motion-growth-early-v6.png)

### motion-growth-late-v6.png

![motion-growth-late-v6.png](../assets/c3/c3d66c5ff73cb488dbfe8d19bfa26276069f7d98cd9acf49a424acdab2887621.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-growth-late-v6.png](../../versions/epsilon/art/previews/round-18-motion/motion-growth-late-v6.png)

### motion-resumed-v6.png

![motion-resumed-v6.png](../assets/ac/ac984f18077c61f070d32dd94af0627cba232170e6e9df2912fc528dd2226448.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-resumed-v6.png](../../versions/epsilon/art/previews/round-18-motion/motion-resumed-v6.png)

### motion-start-guides-v6.png

![motion-start-guides-v6.png](../assets/e0/e018e05815b737709109cab8aa7b6cb6d2166e824595f83c77a7831154edbd21.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-start-guides-v6.png](../../versions/epsilon/art/previews/round-18-motion/motion-start-guides-v6.png) · [history/inbox/motion-grid-guide-v6-user-saved.png](../inbox/motion-grid-guide-v6-user-saved.png)

### motion-start-v6.png

![motion-start-v6.png](../assets/e5/e5d2e5a33ac35e9044027a60b5dc5b4f297d119151a032bdfe2225b109edabc1.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-start-v6.png](../../versions/epsilon/art/previews/round-18-motion/motion-start-v6.png)

### motion-travel-end-v6.png

![motion-travel-end-v6.png](../assets/69/69ae00a6d65472df6ef4d3290904b0f62f5146ce4ab7c57a3f12230770a2270c.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-travel-end-v6.png](../../versions/epsilon/art/previews/round-18-motion/motion-travel-end-v6.png)

### motion-turn-guides-v6.png

![motion-turn-guides-v6.png](../assets/62/627add92b4cd54c88c5aa40ac19c7fefefccc16f6133438644c857bdb8c70b39.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-turn-guides-v6.png](../../versions/epsilon/art/previews/round-18-motion/motion-turn-guides-v6.png)

### motion-turn-v6.png

![motion-turn-v6.png](../assets/52/52f9f5df8567718c97e2a0b7e17435e0ded86c451a50188f4ff977cada25b568.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-turn-v6.png](../../versions/epsilon/art/previews/round-18-motion/motion-turn-v6.png)

### motion-v6.proof.png

![motion-v6.proof.png](../assets/25/25db9c3f5134cd48bda816f2e1c7f0f0ee8b038c47892a566380060a869d7429.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-v6.proof.png](../../versions/epsilon/art/previews/round-18-motion/motion-v6.proof.png)

## Sources, prompts and reports

- [test_arena_motion_path.txt](../assets/0e/0ed1e49f88ca159e6918fe763aa222377ae851aa5aba3e3e3b4d01ee5b4d328a.txt) — [versions/epsilon/art/exports/engine-validation/test_arena_motion_path.txt](../../versions/epsilon/art/exports/engine-validation/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/ec/ec82fc82a17e2c667c56cf9c2fb235910c6e8a2207cef53c048c10768de46f3c.txt) — [versions/epsilon/art/exports/engine-validation/test_arena_motion_review.txt](../../versions/epsilon/art/exports/engine-validation/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/92/92d73b5d57a197cf18a1a6d2892410e54d318db0a6e77d7e2848bbf55dd533a3.txt) — [versions/epsilon/art/exports/engine-validation/test_arena_review.txt](../../versions/epsilon/art/exports/engine-validation/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/a6/a658e7a5676d316e30c2afbf4d9decc4056440f90b2860f1ec9eca970008f2f7.txt) — [versions/epsilon/art/exports/engine-validation/test_arena_review_v2.txt](../../versions/epsilon/art/exports/engine-validation/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/ec/ec27c8c8c8b56198cccd70e562e0891fcf07e29a94cd9620d413886e95c7e5fe.txt) — [versions/epsilon/art/exports/engine-validation/test_arena_review_v3.txt](../../versions/epsilon/art/exports/engine-validation/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/de/dea1dcc9b222d4164af9377164acd612c11eb4d3ae4d2d41ba3a38c11448d49a.txt) — [versions/epsilon/art/exports/engine-validation/test_arena_review_v4.txt](../../versions/epsilon/art/exports/engine-validation/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/86/861d6dfaa689d06ce0b8673ffc6c547ed13c6d494d5c96919e8b82cc42f9bc90.txt) — [versions/epsilon/art/exports/engine-validation/test_coordinated_head.txt](../../versions/epsilon/art/exports/engine-validation/test_coordinated_head.txt)
- [test_coordination.txt](../assets/a0/a00543d27afaf08846559dcd53b32b49e29f6766660c9d0dd76349f03727b04d.txt) — [versions/epsilon/art/exports/engine-validation/test_coordination.txt](../../versions/epsilon/art/exports/engine-validation/test_coordination.txt)
- [test_directional_review.txt](../assets/52/52b9d3bc08ddde38831bb2c330d9b0d65993d7cdbf7958bf6c562ff1d6ddddec.txt) — [versions/epsilon/art/exports/engine-validation/test_directional_review.txt](../../versions/epsilon/art/exports/engine-validation/test_directional_review.txt)
- [test_food_library.txt](../assets/41/41ee7f984e7e4ffb8d9287bced95b30441fe90fe7b147f9b92ed507c3762d9a6.txt) — [versions/epsilon/art/exports/engine-validation/test_food_library.txt](../../versions/epsilon/art/exports/engine-validation/test_food_library.txt)
- [test_reference_scene.txt](../assets/eb/eb9ffc4348bb50226e0fc0d6e497404deca3aebb5d012b43b9afe36346462fb9.txt) — [versions/epsilon/art/exports/engine-validation/test_reference_scene.txt](../../versions/epsilon/art/exports/engine-validation/test_reference_scene.txt)
- [test_sprite_lab.txt](../assets/cf/cf581bba307f822550eb7522b3d18838aff859b7591b2c4434118f1cebc13c97.txt) — [versions/epsilon/art/exports/engine-validation/test_sprite_lab.txt](../../versions/epsilon/art/exports/engine-validation/test_sprite_lab.txt)
- [motion-neck-checks-v6.json](../assets/8a/8abe5a10eee7dd0d0364da6214795af2d80ac7c514ad60d400909b76ccf8909a.json) — [versions/epsilon/art/previews/round-18-motion/motion-neck-checks-v6.json](../../versions/epsilon/art/previews/round-18-motion/motion-neck-checks-v6.json)
- [motion-v6.json](../assets/e7/e7f28928616518dde6f87dbc1a72d720f7bd81bbd90ee3b2ce11ec7043c7ff97.json) — [versions/epsilon/art/previews/round-18-motion/motion-v6.json](../../versions/epsilon/art/previews/round-18-motion/motion-v6.json)
- [arena_motion_body.gd](../assets/d8/d81c2a942af86a9e9b952208ac946f001397359117da7440612c904415316f42.gd) — [versions/epsilon/presentation/arena_motion_body.gd](../../versions/epsilon/presentation/arena_motion_body.gd)
- [arena_motion_body.gdshader](../assets/a4/a47c3d64356754b90d1b93f730b8d12c93baa629abaf56bedc9cc870345529a4.gdshader) — [versions/epsilon/presentation/arena_motion_body.gdshader](../../versions/epsilon/presentation/arena_motion_body.gdshader)
- [arena_motion_composite.gdshader](../assets/31/3173ac400e8959378a3c65acbff36649553483086f7c2ca4f90e15862786f800.gdshader) — [versions/epsilon/presentation/arena_motion_composite.gdshader](../../versions/epsilon/presentation/arena_motion_composite.gdshader)
- [arena_motion_neck.gdshader](../assets/ae/ae7114453d484b3a50e423818475991f9e9e1acf8270531c89cca2d4e0b57e93.gdshader) — [versions/epsilon/presentation/arena_motion_neck.gdshader](../../versions/epsilon/presentation/arena_motion_neck.gdshader)
- [arena_motion_path.gd](../assets/af/af182f9f8dd11779be9005705f3ee958b46c733482ce22cee532311ad6dbbb22.gd) — [versions/epsilon/presentation/arena_motion_path.gd](../../versions/epsilon/presentation/arena_motion_path.gd)
- [arena_motion_review.gd](../assets/48/480302bc52e6e6a2d606fe8383c0ff92a850bd52b24692be28cc1a9bf24df98f.gd) — [versions/epsilon/presentation/arena_motion_review.gd](../../versions/epsilon/presentation/arena_motion_review.gd)
- [arena_motion_review.tscn](../assets/23/23fc56a6fcbec05db98d941dc0c24bbbe15f775b3160b25918eb1c5afcaf3d6f.tscn) — [versions/epsilon/presentation/arena_motion_review.tscn](../../versions/epsilon/presentation/arena_motion_review.tscn)
- [capture_arena_motion.gd](../assets/fe/fe8e9a5e77c9b97099b93a11dcd57b8bc14292c1beafe4688f9eac66ee6e55c4.gd) — [versions/epsilon/tests/capture_arena_motion.gd](../../versions/epsilon/tests/capture_arena_motion.gd)
- [test_arena_motion_path.gd](../assets/6f/6fe601da353b55fb3728fba3385f3ed59ff83fc019093dabd5c9de26ce7ca2d3.gd) — [versions/epsilon/tests/test_arena_motion_path.gd](../../versions/epsilon/tests/test_arena_motion_path.gd)
- [test_arena_motion_review.gd](../assets/88/88c7ad3990e3311837cee977cf6939ea7ec8907233e60ec40e488aa29bef31c3.gd) — [versions/epsilon/tests/test_arena_motion_review.gd](../../versions/epsilon/tests/test_arena_motion_review.gd)
- [check_godot.sh](../assets/2c/2cee9cc4eb56df8dc46bd5cb1857901411ba8b32688da257d43fa4b30c536067.sh) — [versions/epsilon/tools/check_godot.sh](../../versions/epsilon/tools/check_godot.sh)
- [Launch-motion-study.command](../assets/76/76ed2c3845e152162b0138f11d22a1fd53ecb6e2775e47698eca69fc2cc1727d.command) — [versions/epsilon/tools/launchers/Launch-motion-study.command](../../versions/epsilon/tools/launchers/Launch-motion-study.command)

## Related documentation

- [Motion study and reproduction](../../versions/epsilon/art/previews/round-18-motion/README.md)
- [Coordination rules](../../versions/epsilon/COORDINATION.md)

## Archive record

40 source files, 39 distinct file contents. [Entry metadata](../entries/r18-06-motion-v6.json) · [Snapshot hashes and provenance](../index.json)
