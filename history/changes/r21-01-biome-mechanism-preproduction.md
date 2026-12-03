# Parallel biome food finish and mechanism asset preparation

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r20-06-grid-aligned-web-arena-v2.md) · [Next change](r21-01-directional-snake-feeding-v1.md)

Prepare 72 biome food appearances with measured pivots and separate shadows, plus 20 mechanism key poses with portal and exit lips and masks, independently of the ongoing snake animation.

Status: review pending. Change date: 2026-11-28.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

Carry the approved forest food conventions into all nine sets: larger clustered pixel shading, rich material-specific highlights, broken plum edges, 56 px transparent frames and a 49 px silhouette envelope. The approved blueberry, rosehip and amber slug are copied byte for byte; 69 other appearances are new finish studies. Measured edible-body rectangles define every pivot. Separate shadow PNGs reproduce the approved five-step plum recipe on a 3 px lattice, with final biome lighting still pending. Preserve the older catalogue bindings and add separate production_review references.

Prepare spike idle/warning/active/retreat, permanent switch and door, pressure plate, bridge, rolling boulder and crossable groove, blue-circle and orange-triangle portal pairs and campaign exit states. Eight arch states have exact rear/front recomposition and south-approach masks. Uniform calibration enlarges arches to 144 by 128 px so the measured threshold gaps reach 59–63 px for the full approved transverse silhouette. One-cell triggers are explicitly separate from painted placement clearance; level blocking geometry remains a future design check. Preserve original generations, exact prompts, the rejected opaque desert master, its transparency correction, the retreat correction and intermediate arch calibrations.

Independent biome and mechanism lots use disjoint files; the coordinator owns shared catalogue/manifest integration, the separate native Godot gallery, guides and immutable history. Thirteen existing Godot 4.6.3 suites pass, plus the new art integration and deterministic shadow checks. Native clean and guide pages were captured on macOS at 48 px cell scale and visually inspected. Independent food and mechanism contract reviews found no blocking issues. The initial restricted headless attempt stopped on macOS system CA access; the outside-sandbox launcher rerun passed. Existing regression tests emit raw-image export warnings; packaged export verification is not claimed.

New art remains review-pending. Idle loops, actual biome floors and all bandanas, final lighting, registered mechanism animation, collision/timing logic, level clearance, other painted arch directions, full-body/bulge/shadow portal transit, Web packaging and real phones are not delivered by this preparation. Preserve concurrent snake-motion source changes and unrelated work; no commit, push or deployment was performed.

## Verification

All nine food exporters and the mechanism exporter pass. Metadata checks confirm 72 bindings and exact approved forest PNG copies; native integration confirms alpha, gutters, pivots, atlas pixels, 20 states, eight lip/mask contracts and transparent opening gaps. All 72 separate shadows match the approved recipe byte for byte. All 13 existing Godot suites run for this lot and four native captures pass on macOS Godot 4.6.3. Independent reviews found no blocking issues. History build, immutable coverage and the scoped factory gate pass. Earlier gate attempts waited on missing documentation and encoding outputs from concurrent Web/snake work; those outputs are now present and the global links pass. Artistic approval, own-floor/bandana/light review, animation, gameplay/transit and packaged/platform checks remain pending.

```sh
cd epsilon && swift -module-cache-path /tmp/sinaps-food-initial tools/pack_food_production.swift clearing
cd epsilon && swift -module-cache-path /tmp/sinaps-food-initial tools/pack_food_production.swift twilight_forest
cd epsilon && swift -module-cache-path /tmp/sinaps-food-initial tools/pack_food_production.swift desert v2
cd epsilon && swift -module-cache-path /tmp/sinaps-food-initial tools/pack_food_production.swift ice
cd epsilon && swift -module-cache-path /tmp/sinaps-food-exploratory tools/pack_food_production.swift marsh
cd epsilon && swift -module-cache-path /tmp/sinaps-food-exploratory tools/pack_food_production.swift crystal_cave
cd epsilon && swift -module-cache-path /tmp/sinaps-food-exploratory tools/pack_food_production.swift volcano
cd epsilon && swift -module-cache-path /tmp/sinaps-food-exploratory tools/pack_food_production.swift sunken_ruins
cd epsilon && swift -module-cache-path /tmp/sinaps-food-exploratory tools/pack_food_production.swift tropical
cd epsilon && swift -module-cache-path /tmp/sinaps-mechanisms art/source/round-19-preproduction/mechanisms/pack.swift
python3 epsilon/tools/validate_preproduction.py
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-19-preproduction/checks/engine epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --headless --path epsilon --quit-after 600 --script res://tests/test_preproduction_shadows.gd -- --export-shadows
epsilon/tools/godot.sh --headless --path epsilon --quit-after 600 --script res://tests/test_preproduction_shadows.gd
epsilon/tools/godot.sh --headless --path epsilon --quit-after 600 --script res://tests/test_preproduction.gd
epsilon/tools/godot.sh --path epsilon --quit-after 600 --script res://tests/test_preproduction_capture.gd --audio-driver Dummy
python3 history/tools/history.py build
python3 tools/factory.py verify --session biome-mechanism-preproduction
```

## Images and artwork

### blackberry-shadow.png

![blackberry-shadow.png](../assets/62/62a3417ae72afb2b0a3a8d9c23b7c684d17a28310b9847234ce20c3213d75bc0.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/blackberry-shadow.png](../../versions/epsilon/art/exports/food-production-v1/clearing/blackberry-shadow.png)

### blackberry.png

![blackberry.png](../assets/c2/c29ddfda14d3cf8615e4b27b895d67dd6ecaefbe64bc8d3c90b74b904cf9d826.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/blackberry.png](../../versions/epsilon/art/exports/food-production-v1/clearing/blackberry.png)

### caterpillar_cream-shadow.png

![caterpillar_cream-shadow.png](../assets/94/940f1b1730d42e6bbb04697245b65e35550751a3642eade0e6a2b2dbac36a368.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/caterpillar_cream-shadow.png](../../versions/epsilon/art/exports/food-production-v1/clearing/caterpillar_cream-shadow.png)

### caterpillar_cream.png

![caterpillar_cream.png](../assets/57/57923841acedd699e01af6e4c248244d5a78e34c2a865cf8546eaff3afd503bc.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/caterpillar_cream.png](../../versions/epsilon/art/exports/food-production-v1/clearing/caterpillar_cream.png)

### chafer_green-shadow.png

![chafer_green-shadow.png](../assets/45/4547d6aee6ac1a916ceec8e6c27c71bc4624ba728a63d741d471e7bd0c2d96a8.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/chafer_green-shadow.png](../../versions/epsilon/art/exports/food-production-v1/clearing/chafer_green-shadow.png)

### chafer_green.png

![chafer_green.png](../assets/7c/7ccff4e81d35e8fe620503d78fab73c3591965ac12b25efe7a3e7631f6fb9263.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/chafer_green.png](../../versions/epsilon/art/exports/food-production-v1/clearing/chafer_green.png)

### cricket_gold-shadow.png

![cricket_gold-shadow.png](../assets/0b/0b14ebb844aeb82f86bcd29d4c34dcec214da8411384684b66aba890362ec2a2.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/cricket_gold-shadow.png](../../versions/epsilon/art/exports/food-production-v1/clearing/cricket_gold-shadow.png)

### cricket_gold.png

![cricket_gold.png](../assets/2d/2d609bb61ec36fa394c2d94329c984097bff4448f25336ccea0f01e20301ea7e.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/cricket_gold.png](../../versions/epsilon/art/exports/food-production-v1/clearing/cricket_gold.png)

### earthworm-shadow.png

![earthworm-shadow.png](../assets/7f/7fcd38047aeb9527db39b90b4d2e4f14bb6b6b9e1fd0465761364200839616f9.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/earthworm-shadow.png](../../versions/epsilon/art/exports/food-production-v1/clearing/earthworm-shadow.png)

### earthworm.png

![earthworm.png](../assets/fa/fad5c8afbe3168120d2e56639f31d582265cee0e6e53bddab0769c23c04dca53.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/earthworm.png](../../versions/epsilon/art/exports/food-production-v1/clearing/earthworm.png)

### food-atlas.png

![food-atlas.png](../assets/6d/6d046a76f6ff73038d928bf7eba9576e041c44323caa160d010e468487e336c2.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/food-atlas.png](../../versions/epsilon/art/exports/food-production-v1/clearing/food-atlas.png)

### mouse_brown-shadow.png

![mouse_brown-shadow.png](../assets/7c/7cbd3bb0292d79bbdc4f44a6ac60dc6a91129f97002e5c6d29ca5ef0b54fe311.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/mouse_brown-shadow.png](../../versions/epsilon/art/exports/food-production-v1/clearing/mouse_brown-shadow.png)

### mouse_brown.png

![mouse_brown.png](../assets/f4/f4e3f7dfe26f5b0ca583df18b09be141b3ebd4b4dec0f62042fd956e7cafb238.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/mouse_brown.png](../../versions/epsilon/art/exports/food-production-v1/clearing/mouse_brown.png)

### snail_hazel-shadow.png

![snail_hazel-shadow.png](../assets/a0/a099e4cfabef96dc4aa08cff682a1c57d3658222443b811c7733832dfde7c426.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/snail_hazel-shadow.png](../../versions/epsilon/art/exports/food-production-v1/clearing/snail_hazel-shadow.png)

### snail_hazel.png

![snail_hazel.png](../assets/9b/9b19a86dfbb27c778954cb4c1193a7eef7a2f1c90361f1fe449321e1c9ba57e3.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/snail_hazel.png](../../versions/epsilon/art/exports/food-production-v1/clearing/snail_hazel.png)

### wild_strawberry-shadow.png

![wild_strawberry-shadow.png](../assets/7d/7dad11e64b4e01a9ff6d089f176845ac81e2b765e9e292741bb459017e334c5d.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/wild_strawberry-shadow.png](../../versions/epsilon/art/exports/food-production-v1/clearing/wild_strawberry-shadow.png)

### wild_strawberry.png

![wild_strawberry.png](../assets/3b/3b1b324ba160d8fa5af88fec9e2c3bb6ff217d9e01fa63641a68a0abf924261e.png)

Live source: [versions/epsilon/art/exports/food-production-v1/clearing/wild_strawberry.png](../../versions/epsilon/art/exports/food-production-v1/clearing/wild_strawberry.png)

### beetle_amber-shadow.png

![beetle_amber-shadow.png](../assets/37/378a72bf5a5e98d12d0801b685da9830e95fe11db870398e8223d8404a5c7c68.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/beetle_amber-shadow.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/beetle_amber-shadow.png)

### beetle_amber.png

![beetle_amber.png](../assets/9f/9f4ead97d71f9742545ee3b55b9ab1908d53b88f6444097a95d46a9b76a7b60c.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/beetle_amber.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/beetle_amber.png)

### cricket_cave-shadow.png

![cricket_cave-shadow.png](../assets/5d/5d3199c8b9422c2cf6e9bdd7ecd1f5ad18eed5a43e1aa849a5ff45a7a7cf1abc.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/cricket_cave-shadow.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/cricket_cave-shadow.png)

### cricket_cave.png

![cricket_cave.png](../assets/31/311649cadefb55629e45787f0c93c70022a199f5603b7c64d7d616e6aafd5ae1.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/cricket_cave.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/cricket_cave.png)

### crystal_berry-shadow.png

![crystal_berry-shadow.png](../assets/19/19d1a7c8ae9734051734f3446b0c9ef70551a9aa31562a5bb14c535be41b2929.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/crystal_berry-shadow.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/crystal_berry-shadow.png)

### crystal_berry.png

![crystal_berry.png](../assets/d7/d7b4f19176f59ddeef3733f8d6431467d1a459aeaf0f00cf0519131b823f3c3b.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/crystal_berry.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/crystal_berry.png)

### food-atlas.png

![food-atlas.png](../assets/df/dfab4886d7c68c5365ba08817a4cb92c00f0ce4891869a7061b1c2fad3555de2.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/food-atlas.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/food-atlas.png)

### larva_cave-shadow.png

![larva_cave-shadow.png](../assets/c7/c7d893ef0f0b89aeb8543293807e37729319a76657b8fd73d94ed51c078c9a7e.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/larva_cave-shadow.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/larva_cave-shadow.png)

### larva_cave.png

![larva_cave.png](../assets/75/75aba6149619f1dfe6720ffe44ee2b25b0e7d76571a0ebc1ea65b8ce99eb07cd.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/larva_cave.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/larva_cave.png)

### moth_cave-shadow.png

![moth_cave-shadow.png](../assets/e5/e5848730c8e2745ae0d263ad7971c6f42415f10574660b39f2ea94ced66b4b20.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/moth_cave-shadow.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/moth_cave-shadow.png)

### moth_cave.png

![moth_cave.png](../assets/eb/eb72d2531df32eaea4898e8d0d0d8aa53603cfb46cec24b3aaba141d5de69224.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/moth_cave.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/moth_cave.png)

### mushroom_moon-shadow.png

![mushroom_moon-shadow.png](../assets/1c/1c89b17a964df9e5c439acb4e411dee7cdb5203a38fa6f590cc1d66f949762a2.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/mushroom_moon-shadow.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/mushroom_moon-shadow.png)

### mushroom_moon.png

![mushroom_moon.png](../assets/1a/1aec7b0ef4b0baf7da75e11add29215a7ecf7fa1f247046d511d684b1312f072.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/mushroom_moon.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/mushroom_moon.png)

### snail_pearl-shadow.png

![snail_pearl-shadow.png](../assets/b1/b10c22689ccbcd7798a494eae54ac008519af9cafe411887d41385c9de35a59c.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/snail_pearl-shadow.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/snail_pearl-shadow.png)

### snail_pearl.png

![snail_pearl.png](../assets/2a/2a56c502643284500be011ce3ec576f7d5493653c8e66c4f2d6a1aa53ed9ec27.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/snail_pearl.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/snail_pearl.png)

### worm_pale-shadow.png

![worm_pale-shadow.png](../assets/59/592a6debe1f70a8e92ef82c99a4c8dfa59a671c9c9d7c2583140870a85531de5.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/worm_pale-shadow.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/worm_pale-shadow.png)

### worm_pale.png

![worm_pale.png](../assets/c2/c2db9958008e1ef14e01473eee9d08dafaebcbf75ab654e66d912a13417bedb6.png)

Live source: [versions/epsilon/art/exports/food-production-v1/crystal_cave/worm_pale.png](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/worm_pale.png)

### beetle_copper-shadow.png

![beetle_copper-shadow.png](../assets/e7/e75dc6a7b1b4dddb3ff4f8b1022cdb6ad940e7c1f0fb728a3e1d91c75b46379b.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/beetle_copper-shadow.png](../../versions/epsilon/art/exports/food-production-v1/desert/beetle_copper-shadow.png)

### beetle_copper.png

![beetle_copper.png](../assets/2c/2cac6cceeaf252ff481ab24614c1d98bddecde9ebc3676102c46b9a8c2d26355.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/beetle_copper.png](../../versions/epsilon/art/exports/food-production-v1/desert/beetle_copper.png)

### date-shadow.png

![date-shadow.png](../assets/27/27bc6ce9d758eb87c1fd647c012f41899343101ff472e75cbb933686a095bf50.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/date-shadow.png](../../versions/epsilon/art/exports/food-production-v1/desert/date-shadow.png)

### date.png

![date.png](../assets/96/96f86bef37c03001c0214446276e5d7efbad9bb4015c3adeb5bd73b6f81a7016.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/date.png](../../versions/epsilon/art/exports/food-production-v1/desert/date.png)

### fig_desert-shadow.png

![fig_desert-shadow.png](../assets/e0/e08c344ec916b56a3dc04869164fe6670f6ce13b1ab4d2257f87fe4f407656cf.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/fig_desert-shadow.png](../../versions/epsilon/art/exports/food-production-v1/desert/fig_desert-shadow.png)

### fig_desert.png

![fig_desert.png](../assets/e5/e5ef6c22448d0f7fe2b248784982530dfc1540143d43184cee8f9771e0e4ef4d.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/fig_desert.png](../../versions/epsilon/art/exports/food-production-v1/desert/fig_desert.png)

### food-atlas.png

![food-atlas.png](../assets/d4/d4483c39a297f25bbbf8a524e876160f6015187c6897f1512debe35052522273.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/food-atlas.png](../../versions/epsilon/art/exports/food-production-v1/desert/food-atlas.png)

### gecko_dune-shadow.png

![gecko_dune-shadow.png](../assets/dc/dca9aec2b3ed62be589385a7f8b206468936ee4ccbf19263094fec3a2784be8c.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/gecko_dune-shadow.png](../../versions/epsilon/art/exports/food-production-v1/desert/gecko_dune-shadow.png)

### gecko_dune.png

![gecko_dune.png](../assets/81/81822aa63036ab727a6abc5d7004fc43326545fd086a819106059c7d8d710c2a.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/gecko_dune.png](../../versions/epsilon/art/exports/food-production-v1/desert/gecko_dune.png)

### locust_pale-shadow.png

![locust_pale-shadow.png](../assets/cf/cfaaf0d6b947e5ced0960c42b758f1c5f6347b6362c5015353614cd18f73e25e.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/locust_pale-shadow.png](../../versions/epsilon/art/exports/food-production-v1/desert/locust_pale-shadow.png)

### locust_pale.png

![locust_pale.png](../assets/26/267af39492259208ed4da085538cee28c762cb152804cfc607475eb4e7685d4c.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/locust_pale.png](../../versions/epsilon/art/exports/food-production-v1/desert/locust_pale.png)

### mealworm_sand-shadow.png

![mealworm_sand-shadow.png](../assets/ee/eee88278cb31d5ba2540445a92706583286edd5aa0e2e51fa396bb8b1b408ef6.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/mealworm_sand-shadow.png](../../versions/epsilon/art/exports/food-production-v1/desert/mealworm_sand-shadow.png)

### mealworm_sand.png

![mealworm_sand.png](../assets/4b/4b250f5439786ed4d11cc65d29ab190b4a338afe39436ad13f0daaa1f2505756.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/mealworm_sand.png](../../versions/epsilon/art/exports/food-production-v1/desert/mealworm_sand.png)

### mouse_sand-shadow.png

![mouse_sand-shadow.png](../assets/3d/3d3e794bad3ce2bd6a1fb0134226b746a7822a7e2c59a76c0d0b376ec645bc2b.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/mouse_sand-shadow.png](../../versions/epsilon/art/exports/food-production-v1/desert/mouse_sand-shadow.png)

### mouse_sand.png

![mouse_sand.png](../assets/fd/fd976afe4d62878ab9868b8e83477ddf8800cddcf6e7a8fea57190e86354ecf0.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/mouse_sand.png](../../versions/epsilon/art/exports/food-production-v1/desert/mouse_sand.png)

### prickly_pear-shadow.png

![prickly_pear-shadow.png](../assets/78/78602885c148d2d7b6ab809138b6c8de5b1ae45f65338cfe86670306e410f3ba.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/prickly_pear-shadow.png](../../versions/epsilon/art/exports/food-production-v1/desert/prickly_pear-shadow.png)

### prickly_pear.png

![prickly_pear.png](../assets/4f/4fa9722848b05d88834b157f4f904fb53f3685b621551a2a0b0d59915e247fba.png)

Live source: [versions/epsilon/art/exports/food-production-v1/desert/prickly_pear.png](../../versions/epsilon/art/exports/food-production-v1/desert/prickly_pear.png)

### cloudberry-shadow.png

![cloudberry-shadow.png](../assets/9f/9f78df8d2aa8ad29d72ebab824f3abd0de134e9d157d5a2fad6655b47d2bd3f4.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/cloudberry-shadow.png](../../versions/epsilon/art/exports/food-production-v1/ice/cloudberry-shadow.png)

### cloudberry.png

![cloudberry.png](../assets/e2/e24cdd59591a3c25adfbd9fc02c1565a5c02570c8691e63f27d77ea0daf91c4b.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/cloudberry.png](../../versions/epsilon/art/exports/food-production-v1/ice/cloudberry.png)

### crab_frost-shadow.png

![crab_frost-shadow.png](../assets/6d/6de1186ddd827326f75c8ceb0967d9930fb02389607a87fbbaeaa084aef2c208.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/crab_frost-shadow.png](../../versions/epsilon/art/exports/food-production-v1/ice/crab_frost-shadow.png)

### crab_frost.png

![crab_frost.png](../assets/c3/c388fe6997f28f8a457579bbd76bbe1c2ef60449e1323bc7726267912042aeaf.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/crab_frost.png](../../versions/epsilon/art/exports/food-production-v1/ice/crab_frost.png)

### fish_silver-shadow.png

![fish_silver-shadow.png](../assets/c5/c516ffe627f806f0f32466596971701a2b03d96aa699db646cd7feb5bd05c236.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/fish_silver-shadow.png](../../versions/epsilon/art/exports/food-production-v1/ice/fish_silver-shadow.png)

### fish_silver.png

![fish_silver.png](../assets/e4/e44cb2b746f56803a929e890d61ebb4f9123f13a03b2d4d48047bbfb44c8f0e0.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/fish_silver.png](../../versions/epsilon/art/exports/food-production-v1/ice/fish_silver.png)

### food-atlas.png

![food-atlas.png](../assets/04/041321cf903b7c0289b960ae69bd5c11267c532063c2ce241e4bc37ec4c402e0.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/food-atlas.png](../../versions/epsilon/art/exports/food-production-v1/ice/food-atlas.png)

### grub_white-shadow.png

![grub_white-shadow.png](../assets/9c/9cef1acfa96ee202072fb5317f5b81c2b26650185d7ef982ee3b22baaba58de1.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/grub_white-shadow.png](../../versions/epsilon/art/exports/food-production-v1/ice/grub_white-shadow.png)

### grub_white.png

![grub_white.png](../assets/eb/ebeeb0c43a680da319eb7ef8b51e68e95b1040bc7a8c94fe37a92bcdee72b2d3.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/grub_white.png](../../versions/epsilon/art/exports/food-production-v1/ice/grub_white.png)

### lingonberry-shadow.png

![lingonberry-shadow.png](../assets/45/45341065f4e94b5c9af470ac94f06b3af735fda7b754f9730e61bffd0c297453.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/lingonberry-shadow.png](../../versions/epsilon/art/exports/food-production-v1/ice/lingonberry-shadow.png)

### lingonberry.png

![lingonberry.png](../assets/d2/d2806b6baad0e82610cfdabca9c3d33facf0fee6e2b3f478c3ffa44fa7130840.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/lingonberry.png](../../versions/epsilon/art/exports/food-production-v1/ice/lingonberry.png)

### moth_frost-shadow.png

![moth_frost-shadow.png](../assets/67/67264a7a8eacb96c146dbd706e81dc12b52c203f910654594bda875271c0b2c9.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/moth_frost-shadow.png](../../versions/epsilon/art/exports/food-production-v1/ice/moth_frost-shadow.png)

### moth_frost.png

![moth_frost.png](../assets/a3/a32f171c3ded0e9c53cbcdbea76ad0eaf6ac6a16223ca420955989239724adfa.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/moth_frost.png](../../versions/epsilon/art/exports/food-production-v1/ice/moth_frost.png)

### shrimp_pink-shadow.png

![shrimp_pink-shadow.png](../assets/72/72cfbfebeaa5551e2ba3c51150b1dfa014847382e1e042994e82afd6f76b1223.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/shrimp_pink-shadow.png](../../versions/epsilon/art/exports/food-production-v1/ice/shrimp_pink-shadow.png)

### shrimp_pink.png

![shrimp_pink.png](../assets/d3/d34ea6703fab0475409ffb59e68fb892ea3f5129a06a6a65712b583f4ceb8728.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/shrimp_pink.png](../../versions/epsilon/art/exports/food-production-v1/ice/shrimp_pink.png)

### vole_tundra-shadow.png

![vole_tundra-shadow.png](../assets/02/0224a817cd0b4c6858fba97be4af2b7960d2ecd66150e1523ab727fa34a3b906.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/vole_tundra-shadow.png](../../versions/epsilon/art/exports/food-production-v1/ice/vole_tundra-shadow.png)

### vole_tundra.png

![vole_tundra.png](../assets/53/539b60954078aed0f17b7fe3febeaf8cb24a88c5949bf3656de417941c485bb2.png)

Live source: [versions/epsilon/art/exports/food-production-v1/ice/vole_tundra.png](../../versions/epsilon/art/exports/food-production-v1/ice/vole_tundra.png)

### crayfish_ochre-shadow.png

![crayfish_ochre-shadow.png](../assets/ca/caaafc2137c27e142b21f5a1824beebdbd90d634b43f258192a446f1b7825fb1.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/crayfish_ochre-shadow.png](../../versions/epsilon/art/exports/food-production-v1/marsh/crayfish_ochre-shadow.png)

### crayfish_ochre.png

![crayfish_ochre.png](../assets/e1/e1c7827defbc07057fd84357491c82d613f16b723a7f260eaad2cc63fd97e3f6.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/crayfish_ochre.png](../../versions/epsilon/art/exports/food-production-v1/marsh/crayfish_ochre.png)

### cricket_olive-shadow.png

![cricket_olive-shadow.png](../assets/9b/9b81678e6ee8821f601a9ef5357360da9cec4d6c1fea7c0db2bee614e9713e04.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/cricket_olive-shadow.png](../../versions/epsilon/art/exports/food-production-v1/marsh/cricket_olive-shadow.png)

### cricket_olive.png

![cricket_olive.png](../assets/cf/cf1ace09fda176bd9d956a8c89d33a4833e801092b71396febb740317663bde8.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/cricket_olive.png](../../versions/epsilon/art/exports/food-production-v1/marsh/cricket_olive.png)

### dragonfly_copper-shadow.png

![dragonfly_copper-shadow.png](../assets/9f/9fe80ca98e45f9c81e717fe12929d12667cca92825f34b2182f8aabce8e033f4.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/dragonfly_copper-shadow.png](../../versions/epsilon/art/exports/food-production-v1/marsh/dragonfly_copper-shadow.png)

### dragonfly_copper.png

![dragonfly_copper.png](../assets/43/43b1f3a09398628023ecc85d7052d86274dac70e5511e79418751b112b11f094.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/dragonfly_copper.png](../../versions/epsilon/art/exports/food-production-v1/marsh/dragonfly_copper.png)

### food-atlas.png

![food-atlas.png](../assets/24/24d30b13db7c8638f34f8dd58b85d3b66d8242b17a33131e4e6f02233e29792d.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/food-atlas.png](../../versions/epsilon/art/exports/food-production-v1/marsh/food-atlas.png)

### leech_plum-shadow.png

![leech_plum-shadow.png](../assets/82/82c932d27095bc8804478c7c98900eabe38a5c1a80d9be52e4536faf134f9d6c.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/leech_plum-shadow.png](../../versions/epsilon/art/exports/food-production-v1/marsh/leech_plum-shadow.png)

### leech_plum.png

![leech_plum.png](../assets/7a/7a214826f539074a966e9ff925a4e4e93cb7f85cf2a887ddf5c927a517122a00.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/leech_plum.png](../../versions/epsilon/art/exports/food-production-v1/marsh/leech_plum.png)

### marsh_berry-shadow.png

![marsh_berry-shadow.png](../assets/57/575be507d89bf6057401241dcc6171b046e91c7f9969e375cd6cdc694731940a.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/marsh_berry-shadow.png](../../versions/epsilon/art/exports/food-production-v1/marsh/marsh_berry-shadow.png)

### marsh_berry.png

![marsh_berry.png](../assets/d3/d3b4f57a8eb0bd54441435d39190ecc5a5c0085c4950b314498efeb7e28d2d9d.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/marsh_berry.png](../../versions/epsilon/art/exports/food-production-v1/marsh/marsh_berry.png)

### slug_reed-shadow.png

![slug_reed-shadow.png](../assets/48/4890b42f79e9ed68c0a23f7e62b76a6790b9239f09462ce0fbae240623f8d326.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/slug_reed-shadow.png](../../versions/epsilon/art/exports/food-production-v1/marsh/slug_reed-shadow.png)

### slug_reed.png

![slug_reed.png](../assets/60/607508e15d87761aac05f2054be15df81dcaa8f912089d2a04e2fe854aa90c25.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/slug_reed.png](../../versions/epsilon/art/exports/food-production-v1/marsh/slug_reed.png)

### snail_pond-shadow.png

![snail_pond-shadow.png](../assets/a2/a28448cecc29bb141bdd5711729cc341f5526e8f644c436f12e05e119f75ef91.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/snail_pond-shadow.png](../../versions/epsilon/art/exports/food-production-v1/marsh/snail_pond-shadow.png)

### snail_pond.png

![snail_pond.png](../assets/06/06d661d5c571b211332d287a97f6f928ea8b65b55df28e8675f17f1f6f04ffbc.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/snail_pond.png](../../versions/epsilon/art/exports/food-production-v1/marsh/snail_pond.png)

### water_beetle-shadow.png

![water_beetle-shadow.png](../assets/ab/abe150ec1152475076394e086a5f65b7880725d73d2105276005be6ac36d13b4.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/water_beetle-shadow.png](../../versions/epsilon/art/exports/food-production-v1/marsh/water_beetle-shadow.png)

### water_beetle.png

![water_beetle.png](../assets/19/193dc86c4e10fca089322c3d65fa5d093a69933f78f5a13fce4d33e7267d54f5.png)

Live source: [versions/epsilon/art/exports/food-production-v1/marsh/water_beetle.png](../../versions/epsilon/art/exports/food-production-v1/marsh/water_beetle.png)

### cockle_cream-shadow.png

![cockle_cream-shadow.png](../assets/1a/1a2eb9f2cbce99a3b9fa448d42380b511dfcc3cabae3176f37fdf2bc6ff2c451.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/cockle_cream-shadow.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/cockle_cream-shadow.png)

### cockle_cream.png

![cockle_cream.png](../assets/36/36dd23b19615f08a8a3fd9fc301da68d22cab2ef27f4def8d7a069c779db861b.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/cockle_cream.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/cockle_cream.png)

### crab_ochre-shadow.png

![crab_ochre-shadow.png](../assets/73/7352342385f1aeef6d10cfe685606211c557687ab2479abc8e8e5091cce31870.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/crab_ochre-shadow.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/crab_ochre-shadow.png)

### crab_ochre.png

![crab_ochre.png](../assets/41/41c5fae63db199f86ba7de8f48ba5e541e5cc5a12338d6e8ed803699916393a2.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/crab_ochre.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/crab_ochre.png)

### eel_ribbon-shadow.png

![eel_ribbon-shadow.png](../assets/23/23c07134056f570dc7fc2e97a5bbce20a0ce8870ea53b018d4cc4d6c8304d432.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/eel_ribbon-shadow.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/eel_ribbon-shadow.png)

### eel_ribbon.png

![eel_ribbon.png](../assets/b5/b55c378b11ef84ac2cd8a2a48e8d5e367817fa0bf6c6864aea0f5478bdcb818c.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/eel_ribbon.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/eel_ribbon.png)

### fish_turquoise-shadow.png

![fish_turquoise-shadow.png](../assets/1e/1e21ce51aa647400867c4c2b2c6b0ba154d112f786bf029285d7be3712f186fa.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/fish_turquoise-shadow.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/fish_turquoise-shadow.png)

### fish_turquoise.png

![fish_turquoise.png](../assets/7c/7c474e8486f90f98040f15765fc5aaf35907cf4512ed7f3fc7487eb5df2bf1fa.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/fish_turquoise.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/fish_turquoise.png)

### food-atlas.png

![food-atlas.png](../assets/af/aff857f567e8687f366b0cf3657c21610087b99f2e0ced21f4c6a423edf7ff11.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/food-atlas.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/food-atlas.png)

### hermit_crab-shadow.png

![hermit_crab-shadow.png](../assets/fd/fd5bd460f6debf1f6a47b660a785aa3ebf49985336803e8e0319a57e09d57af7.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/hermit_crab-shadow.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/hermit_crab-shadow.png)

### hermit_crab.png

![hermit_crab.png](../assets/60/60a2724ec18aea47a9e345df194bc897c0b3ae8f3a7fc4d3fbbf7fb4868e78b1.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/hermit_crab.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/hermit_crab.png)

### sea_grapes-shadow.png

![sea_grapes-shadow.png](../assets/67/6790740ba4b7bc5cda80b3c3f1b41ba71bfdd58963885204a1ac04264efb8d6e.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/sea_grapes-shadow.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/sea_grapes-shadow.png)

### sea_grapes.png

![sea_grapes.png](../assets/e9/e943092ab00e19dfca8e665abce4da67ce595c27f286d2780414a9d72fbdd6f5.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/sea_grapes.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/sea_grapes.png)

### sea_slug-shadow.png

![sea_slug-shadow.png](../assets/f2/f2b433069d51962d7e89a1d0c58709da296da29edfcb0e8c8ca95a9bcc1944d6.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/sea_slug-shadow.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/sea_slug-shadow.png)

### sea_slug.png

![sea_slug.png](../assets/b4/b4334a163c5927dad2c19b05adf1c542e5b9932acb34b783955d666f104596d7.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/sea_slug.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/sea_slug.png)

### shrimp_coral-shadow.png

![shrimp_coral-shadow.png](../assets/72/720784755e9a956c9d79a6e3c027c005dfe179fd131df2cb043c3cdfcb7b7dd5.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/shrimp_coral-shadow.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/shrimp_coral-shadow.png)

### shrimp_coral.png

![shrimp_coral.png](../assets/76/767ae9cef6261ea91083e52b8e4f761ce34550b2c5c9c72372fd000f1d13246a.png)

Live source: [versions/epsilon/art/exports/food-production-v1/sunken_ruins/shrimp_coral.png](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/shrimp_coral.png)

### banana-shadow.png

![banana-shadow.png](../assets/7a/7a66232ca1f91095e6b3ae28990cdcb554ec77b9ab444d0e38c5533c5908d8d8.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/banana-shadow.png](../../versions/epsilon/art/exports/food-production-v1/tropical/banana-shadow.png)

### banana.png

![banana.png](../assets/87/87ddd40e141264338434a1afc1ca581e255a05739623e4d0df918dc2ab7abbf1.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/banana.png](../../versions/epsilon/art/exports/food-production-v1/tropical/banana.png)

### beetle_tropical-shadow.png

![beetle_tropical-shadow.png](../assets/a4/a43930876c93466a43f60d2530284a59dc3844c20272e31263b7a3dfcc76912a.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/beetle_tropical-shadow.png](../../versions/epsilon/art/exports/food-production-v1/tropical/beetle_tropical-shadow.png)

### beetle_tropical.png

![beetle_tropical.png](../assets/ae/aed52babc42f2b3d581e12240009b6a68940825b0c40f5ff994700b74237e251.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/beetle_tropical.png](../../versions/epsilon/art/exports/food-production-v1/tropical/beetle_tropical.png)

### coconut-shadow.png

![coconut-shadow.png](../assets/9a/9a5d1d0ae8dc497b207a1a4214e2c185a38e316da21e91ae31932faef4e47b46.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/coconut-shadow.png](../../versions/epsilon/art/exports/food-production-v1/tropical/coconut-shadow.png)

### coconut.png

![coconut.png](../assets/db/db612e2b91f6997e3048674f391e1ee8266888d452dbe929a55e6a662db2ea2a.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/coconut.png](../../versions/epsilon/art/exports/food-production-v1/tropical/coconut.png)

### food-atlas.png

![food-atlas.png](../assets/fc/fc244b469726ad50a50304353f62f9c1de0ae9ce8d0e1e074c56b2bae4e2a96d.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/food-atlas.png](../../versions/epsilon/art/exports/food-production-v1/tropical/food-atlas.png)

### katydid_tropical-shadow.png

![katydid_tropical-shadow.png](../assets/40/4050d8148cadef9ddd9c5fe1eadeff6a9006c68673abe38ba46b61233cd5a7ec.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/katydid_tropical-shadow.png](../../versions/epsilon/art/exports/food-production-v1/tropical/katydid_tropical-shadow.png)

### katydid_tropical.png

![katydid_tropical.png](../assets/62/62438e077b37bfe2ace9cd014765e7fb592491aefa71c2108e6825a05bc82007.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/katydid_tropical.png](../../versions/epsilon/art/exports/food-production-v1/tropical/katydid_tropical.png)

### mango-shadow.png

![mango-shadow.png](../assets/97/97c20a4366f0b588ec17b91e5eb045d10beacd2ebe658d6ccfcf93b987a95ab4.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/mango-shadow.png](../../versions/epsilon/art/exports/food-production-v1/tropical/mango-shadow.png)

### mango.png

![mango.png](../assets/ee/ee69a00113a64391a0cc60d067bd76eb5f1ca8133966ef08b75778853f365efa.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/mango.png](../../versions/epsilon/art/exports/food-production-v1/tropical/mango.png)

### papaya-shadow.png

![papaya-shadow.png](../assets/15/15d3fad4fe52714efa264fa241e04cbbf0f23ba6f06c41b27b8200ee8c502175.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/papaya-shadow.png](../../versions/epsilon/art/exports/food-production-v1/tropical/papaya-shadow.png)

### papaya.png

![papaya.png](../assets/bf/bf7992000bd728d98f41161b2c3e2cb1cf09a30864aec7ffbeb25e7b35a242e3.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/papaya.png](../../versions/epsilon/art/exports/food-production-v1/tropical/papaya.png)

### passion_fruit-shadow.png

![passion_fruit-shadow.png](../assets/d3/d3cb9aaa8dc6e0759a15d66b6f15f9f4ee70f29e0119f64f9f6e195c4e163737.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/passion_fruit-shadow.png](../../versions/epsilon/art/exports/food-production-v1/tropical/passion_fruit-shadow.png)

### passion_fruit.png

![passion_fruit.png](../assets/2e/2ebd4dcd925b3422eef33ed9b0a94174a6748de0ae8cb19b0c38b3f1aa48ae35.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/passion_fruit.png](../../versions/epsilon/art/exports/food-production-v1/tropical/passion_fruit.png)

### pineapple-shadow.png

![pineapple-shadow.png](../assets/5a/5a68d6f4781e852dbdb0a9207e372f3490632344cae1007a8553028704ce2d2b.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/pineapple-shadow.png](../../versions/epsilon/art/exports/food-production-v1/tropical/pineapple-shadow.png)

### pineapple.png

![pineapple.png](../assets/c4/c45f5192e34740884f90cac1eaf044f900b394807e0c36d4e94c6a9f7e3d5462.png)

Live source: [versions/epsilon/art/exports/food-production-v1/tropical/pineapple.png](../../versions/epsilon/art/exports/food-production-v1/tropical/pineapple.png)

### blueberry-shadow.png

![blueberry-shadow.png](../assets/90/90fbcb48cfb7c5004bf9a2d05ff7e95d0c7b921857bc07fe55359904579c12c7.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/blueberry-shadow.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/blueberry-shadow.png)

### blueberry.png

![blueberry.png](../assets/45/45db9d38ee9d28e083517cfed995952e4008f46b32ebc323b2cd0569867982e3.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/blueberry.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/blueberry.png)

### cockchafer_bronze-shadow.png

![cockchafer_bronze-shadow.png](../assets/fa/fa5db60ff469add1fe2f6e9fec7a8dceebeaca66b11d24261d70b5d551e12d94.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/cockchafer_bronze-shadow.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/cockchafer_bronze-shadow.png)

### cockchafer_bronze.png

![cockchafer_bronze.png](../assets/46/46852ab1da48aa8fdb2d8f916830ce6da6c681bd445abfc1976ddebba2b14c52.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/cockchafer_bronze.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/cockchafer_bronze.png)

### food-atlas.png

![food-atlas.png](../assets/48/48b12234f6cb91c0547fb4df77e25279b32f394839e211272e89bccce63dfb97.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/food-atlas.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/food-atlas.png)

### moth_ivory-shadow.png

![moth_ivory-shadow.png](../assets/e4/e4ede50f570dc61b7896b573c7de5c838c35a1e4cf5c0ed3c727c20d53fef125.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/moth_ivory-shadow.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/moth_ivory-shadow.png)

### moth_ivory.png

![moth_ivory.png](../assets/a2/a204da44f392448ac189921381cbbe648264b253fa3c681df3d21d9f8309365f.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/moth_ivory.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/moth_ivory.png)

### mouse_chestnut-shadow.png

![mouse_chestnut-shadow.png](../assets/55/550947b2128118e6ac28cb6758726f59d4ef2d5d582222163fb6eb43d742c6bc.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/mouse_chestnut-shadow.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/mouse_chestnut-shadow.png)

### mouse_chestnut.png

![mouse_chestnut.png](../assets/dc/dc6ec6b9367862411779b9b472c4166f6228686082ff15a11267b6c3a49b2922.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/mouse_chestnut.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/mouse_chestnut.png)

### rosehip-shadow.png

![rosehip-shadow.png](../assets/76/76a6778ebc43f227b801dfa495890ba7881c84d73a3b022997bbf9bd1bae3836.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/rosehip-shadow.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/rosehip-shadow.png)

### rosehip.png

![rosehip.png](../assets/44/4428cc1a567f4ce4b91c46a6112420c60066d05fe1097e1d9e22a4e65d9154e1.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/rosehip.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/rosehip.png)

### shrew_russet-shadow.png

![shrew_russet-shadow.png](../assets/3c/3c07b009f198ba21925dc96fc352de851fc97614ac8e078f4a50f3f991d11407.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/shrew_russet-shadow.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/shrew_russet-shadow.png)

### shrew_russet.png

![shrew_russet.png](../assets/f7/f74afd51012a9b0fab0d7aa7d3a865fd676a72d3d6be79e88aa6e3abceb5f254.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/shrew_russet.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/shrew_russet.png)

### slug_amber-shadow.png

![slug_amber-shadow.png](../assets/29/295fece2051ba9cf434d1381ed783ad004d5b6d0b04e9a263799683c398d0f5e.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/slug_amber-shadow.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/slug_amber-shadow.png)

### slug_amber.png

![slug_amber.png](../assets/45/4566f7f22f5824d3b85cccf23982a987219ab7eac0aebfe540c7765e8dc3f103.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/slug_amber.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/slug_amber.png)

### woodlouse_slate-shadow.png

![woodlouse_slate-shadow.png](../assets/95/95f76924d08f3b9fee1695e54283d02d54a13a9670c826570f833fad5c60b44d.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/woodlouse_slate-shadow.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/woodlouse_slate-shadow.png)

### woodlouse_slate.png

![woodlouse_slate.png](../assets/b9/b922075d296e056e2ae45361c0f22f3e278038eb045bdf2ca0446ceafceffd57.png)

Live source: [versions/epsilon/art/exports/food-production-v1/twilight_forest/woodlouse_slate.png](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/woodlouse_slate.png)

### beetle_basalt-shadow.png

![beetle_basalt-shadow.png](../assets/03/03fe8490cd7e3e75700c8fdf2a1b7f18bd794e150d8da5ab90b9a62ba0ed50e7.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/beetle_basalt-shadow.png](../../versions/epsilon/art/exports/food-production-v1/volcano/beetle_basalt-shadow.png)

### beetle_basalt.png

![beetle_basalt.png](../assets/c5/c58a2048b49c32cdebcb322fecbba42c106f3897393990cd4b17820994cf3225.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/beetle_basalt.png](../../versions/epsilon/art/exports/food-production-v1/volcano/beetle_basalt.png)

### cricket_ash-shadow.png

![cricket_ash-shadow.png](../assets/3b/3b0d08eec35fb4e702a94516ae476709aefb0c13acc833770bc8190567787743.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/cricket_ash-shadow.png](../../versions/epsilon/art/exports/food-production-v1/volcano/cricket_ash-shadow.png)

### cricket_ash.png

![cricket_ash.png](../assets/af/af73a15f9c907294913917d333ba5762a7c4f83b8973ebebd7cd183c15578058.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/cricket_ash.png](../../versions/epsilon/art/exports/food-production-v1/volcano/cricket_ash.png)

### ember_berry-shadow.png

![ember_berry-shadow.png](../assets/52/5236d5485607c95d489a1a95707ae9cf4ecca91971ee117080ab62797c315496.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/ember_berry-shadow.png](../../versions/epsilon/art/exports/food-production-v1/volcano/ember_berry-shadow.png)

### ember_berry.png

![ember_berry.png](../assets/ec/ec723975631a62925e75a19b44dc5f3e37898cc3732952bfd3b091879301e87b.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/ember_berry.png](../../versions/epsilon/art/exports/food-production-v1/volcano/ember_berry.png)

### food-atlas.png

![food-atlas.png](../assets/e5/e5e722ab7b70feb3f2482990aae73594dc83dedd19c27f081c5259505f9da196.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/food-atlas.png](../../versions/epsilon/art/exports/food-production-v1/volcano/food-atlas.png)

### gecko_ash-shadow.png

![gecko_ash-shadow.png](../assets/05/055aa27c1e38486f2da6a369229078d8c1227354a9a13958dd4332e0c8785b6d.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/gecko_ash-shadow.png](../../versions/epsilon/art/exports/food-production-v1/volcano/gecko_ash-shadow.png)

### gecko_ash.png

![gecko_ash.png](../assets/6f/6f7f89b93cb97f2b21aa11e2901324727dbfa6d6d5b0f653924e7a3f97025515.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/gecko_ash.png](../../versions/epsilon/art/exports/food-production-v1/volcano/gecko_ash.png)

### larva_amber-shadow.png

![larva_amber-shadow.png](../assets/03/03223ea257497928d6cf6c935e70fa31a1fbc533161fba6bdbff02de01689e42.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/larva_amber-shadow.png](../../versions/epsilon/art/exports/food-production-v1/volcano/larva_amber-shadow.png)

### larva_amber.png

![larva_amber.png](../assets/b3/b30734f2e5a0f2f4fac3ee05a578a68393eca91aa330974cf0fe19350725081e.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/larva_amber.png](../../versions/epsilon/art/exports/food-production-v1/volcano/larva_amber.png)

### moth_obsidian-shadow.png

![moth_obsidian-shadow.png](../assets/a8/a8d0466c6d1de835e43378cb88bed7969a5ba4fc002240cbb2e8538cab6172a1.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/moth_obsidian-shadow.png](../../versions/epsilon/art/exports/food-production-v1/volcano/moth_obsidian-shadow.png)

### moth_obsidian.png

![moth_obsidian.png](../assets/e4/e4a7dcaf2f93c433a0a416ed1ad1e7dfd75e5fc71c91ce939ff6585e143bc230.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/moth_obsidian.png](../../versions/epsilon/art/exports/food-production-v1/volcano/moth_obsidian.png)

### smoke_fig-shadow.png

![smoke_fig-shadow.png](../assets/de/de1ba36d63ed801677edde60ae3148726c50abdf1423ab49c835e33dabff7c1c.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/smoke_fig-shadow.png](../../versions/epsilon/art/exports/food-production-v1/volcano/smoke_fig-shadow.png)

### smoke_fig.png

![smoke_fig.png](../assets/fd/fd804c1e5edc8da1f9e853d28b6ff6b68803b1f6e701079bdbffe9d58d6e5ec1.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/smoke_fig.png](../../versions/epsilon/art/exports/food-production-v1/volcano/smoke_fig.png)

### snail_rock-shadow.png

![snail_rock-shadow.png](../assets/fe/fe7be5a0be62e58cdc729dd61c02edd84043054cb1dfe167970ef26f353b1623.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/snail_rock-shadow.png](../../versions/epsilon/art/exports/food-production-v1/volcano/snail_rock-shadow.png)

### snail_rock.png

![snail_rock.png](../assets/76/76138b78ecb779c05112d3319eb7245f8cae16d6c2fbde9450548f506142d296.png)

Live source: [versions/epsilon/art/exports/food-production-v1/volcano/snail_rock.png](../../versions/epsilon/art/exports/food-production-v1/volcano/snail_rock.png)

### bridge_deployed.png

![bridge_deployed.png](../assets/14/149f6ed3b6122d2f4e7436d71fccf0f2d458bd8872ad663f7b8eff150f4159a5.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/bridge_deployed.png](../../versions/epsilon/art/exports/mechanisms-v1/bridge_deployed.png)

### bridge_retracted.png

![bridge_retracted.png](../assets/19/1933eefc76aaa936ccc2a9fca7ae09cb981668fc5f23b726e2e3eb9ad78e9e63.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/bridge_retracted.png](../../versions/epsilon/art/exports/mechanisms-v1/bridge_retracted.png)

### door_closed-back.png

![door_closed-back.png](../assets/5c/5ccda3769596569f0a019b1c11e7a826ca4d945e2ebc9f348a199d10af6f6e94.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_closed-back.png](../../versions/epsilon/art/exports/mechanisms-v1/door_closed-back.png)

### door_closed-front.png

![door_closed-front.png](../assets/5e/5e39c3e45b45b4c25132dc231ce0bb1b803d1f85b485f1417a651eb276181e2a.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_closed-front.png](../../versions/epsilon/art/exports/mechanisms-v1/door_closed-front.png)

### door_closed-keep-mask.png

![door_closed-keep-mask.png](../assets/c3/c39ed0d47a34199d20d4a38497e7528f454ae01a7cc6b4c64b287cf11e250990.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_closed-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/door_closed-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/door_open-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/door_open-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/exit_locked-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_locked-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/exit_open-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_open-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-keep-mask.png)

### door_closed-v2-back.png

![door_closed-v2-back.png](../assets/58/58bdf3c85e6f9061f3a3b0989ef040f3bafc4b2ddd3bc736ba9a5c7dec15ee35.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_closed-v2-back.png](../../versions/epsilon/art/exports/mechanisms-v1/door_closed-v2-back.png)

### door_closed-v2-front.png

![door_closed-v2-front.png](../assets/4e/4e8e671632099338ccd8b46ea736c79a8902f8e4625ef89f70a8605d49368b1a.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_closed-v2-front.png](../../versions/epsilon/art/exports/mechanisms-v1/door_closed-v2-front.png)

### door_closed-v2-keep-mask.png

![door_closed-v2-keep-mask.png](../assets/7c/7ce6ed13f2e36d8333f786150294ff99c60a6bdd8eb84d28ec586fc65847d44e.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_closed-v2-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/door_closed-v2-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/door_open-v2-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/door_open-v2-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/exit_locked-v2-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_locked-v2-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/exit_open-v2-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_open-v2-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v2-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v2-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v2-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v2-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v2-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v2-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v2-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v2-keep-mask.png)

### door_closed-v2.png

![door_closed-v2.png](../assets/b6/b62ed52aed4616df0b25b7959768f6de9439f50b7d810cacff1494db2be1c0ce.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_closed-v2.png](../../versions/epsilon/art/exports/mechanisms-v1/door_closed-v2.png)

### door_closed-v3-back.png

![door_closed-v3-back.png](../assets/3f/3f0a6b40c8492207ad3646e8c451c63d66b46d144d69aed5df5b34b78f629cc5.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_closed-v3-back.png](../../versions/epsilon/art/exports/mechanisms-v1/door_closed-v3-back.png)

### door_closed-v3-front.png

![door_closed-v3-front.png](../assets/00/0033407c4d3eeb14349fad1bd768230f5f3cdad48cd07528ed1c18d3c598d2bf.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_closed-v3-front.png](../../versions/epsilon/art/exports/mechanisms-v1/door_closed-v3-front.png)

### door_closed-v3-keep-mask.png

![door_closed-v3-keep-mask.png](../assets/13/131ba7b2d4ed33eab2eaa40d6d076cb13c4c73ab7a107914528fe4bb7093c2cc.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_closed-v3-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/door_closed-v3-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/door_open-v3-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/door_open-v3-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/exit_locked-v3-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_locked-v3-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/exit_open-v3-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_open-v3-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v3-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v3-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v3-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v3-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v3-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v3-keep-mask.png) · [versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v3-keep-mask.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v3-keep-mask.png)

### door_closed-v3.png

![door_closed-v3.png](../assets/0d/0d6ab02f81131fb6e0d4f8a9cb467c8da3f208a0edb5eb5003a7f179bc43e645.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_closed-v3.png](../../versions/epsilon/art/exports/mechanisms-v1/door_closed-v3.png)

### door_closed.png

![door_closed.png](../assets/35/3579a348055fab5686bfd4a473eb619dde1dcc40643bc7bcb9439ec8db1dfd12.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_closed.png](../../versions/epsilon/art/exports/mechanisms-v1/door_closed.png)

### door_open-back.png

![door_open-back.png](../assets/8d/8d4854a3788341c31a8426e53462b235047f3144a7d9388293bf32ca7b9d6ecc.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_open-back.png](../../versions/epsilon/art/exports/mechanisms-v1/door_open-back.png)

### door_open-front.png

![door_open-front.png](../assets/40/409047b6f3fe6d4223a2a4cfa1d759d9b779ec6b23f61a5c2adf782ecfdcd0d7.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_open-front.png](../../versions/epsilon/art/exports/mechanisms-v1/door_open-front.png)

### door_open-v2-back.png

![door_open-v2-back.png](../assets/94/9423dd1764717c17f9746361d30d596ef958305808643f156c9efd43a3d7e89b.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_open-v2-back.png](../../versions/epsilon/art/exports/mechanisms-v1/door_open-v2-back.png)

### door_open-v2-front.png

![door_open-v2-front.png](../assets/3d/3d7ea104683cea3ed4fbda3fedc4376c03142b44e28f35dce8c7b71c1c32bc79.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_open-v2-front.png](../../versions/epsilon/art/exports/mechanisms-v1/door_open-v2-front.png)

### door_open-v2.png

![door_open-v2.png](../assets/5b/5b00797d8cd2bd35943ecfede26b3df90c0c559da411cb9995fc3676676dce97.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_open-v2.png](../../versions/epsilon/art/exports/mechanisms-v1/door_open-v2.png)

### door_open-v3-back.png

![door_open-v3-back.png](../assets/9d/9d08d016475102b193027a614532771ca61f456625bb319568e597026dbc3d96.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_open-v3-back.png](../../versions/epsilon/art/exports/mechanisms-v1/door_open-v3-back.png)

### door_open-v3-front.png

![door_open-v3-front.png](../assets/4d/4d9e59a44e28f2f2fc992af0f4b9feb682ee316c82ac79a99e882f037a61c5f8.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_open-v3-front.png](../../versions/epsilon/art/exports/mechanisms-v1/door_open-v3-front.png)

### door_open-v3.png

![door_open-v3.png](../assets/70/707ab4bdf0e1991e5e6ab4135215d8fedca5590397ec199914425588a961fd27.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_open-v3.png](../../versions/epsilon/art/exports/mechanisms-v1/door_open-v3.png)

### door_open.png

![door_open.png](../assets/63/63f5ae0601e3e2da4da06e300eb4110d64ab838dbc4dcd5135b4b8a6cb47726c.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/door_open.png](../../versions/epsilon/art/exports/mechanisms-v1/door_open.png)

### exit_locked-back.png

![exit_locked-back.png](../assets/4e/4e0ea4fd92657d43ed3be066f65ec1ff80164744a9e3f53983f80430fa3abec8.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_locked-back.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_locked-back.png)

### exit_locked-front.png

![exit_locked-front.png](../assets/5d/5d578978a03d34d1d181312f26baca09008c20cc71cdaacee9336a70e0d736db.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_locked-front.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_locked-front.png)

### exit_locked-v2-back.png

![exit_locked-v2-back.png](../assets/33/33d024cf1f7459dcb6a553f1aa5816dab66d204d7f44b561fa0264a78be68deb.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_locked-v2-back.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_locked-v2-back.png)

### exit_locked-v2-front.png

![exit_locked-v2-front.png](../assets/27/2748d1fda70daa52c839d0bc589d110f62937e3ec955d11b8b2c5f2a20c0c630.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_locked-v2-front.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_locked-v2-front.png)

### exit_locked-v2.png

![exit_locked-v2.png](../assets/0f/0f22ab3ccaaa589db6bc7e48bd3fff4c4d56759968c26bc76f46cb7029a1bb29.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_locked-v2.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_locked-v2.png)

### exit_locked-v3-back.png

![exit_locked-v3-back.png](../assets/05/056d8a34666e62c9a688190d106530c3b947a0e84e2066ecd1308958b87318ec.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_locked-v3-back.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_locked-v3-back.png)

### exit_locked-v3-front.png

![exit_locked-v3-front.png](../assets/fa/fa20511e4760e8f62469215e3ba925dcd03fe1f1f9b02190645225cab4591d3e.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_locked-v3-front.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_locked-v3-front.png)

### exit_locked-v3.png

![exit_locked-v3.png](../assets/fc/fc6db6788cf0105829db94af6e2f210f2ce7d6472485c689d140fecdb4e2126c.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_locked-v3.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_locked-v3.png)

### exit_locked.png

![exit_locked.png](../assets/5b/5bf71a7e000fabb3153b12820edd2dff442ecca148298cc7d75da0731b276af7.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_locked.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_locked.png)

### exit_open-back.png

![exit_open-back.png](../assets/3d/3dd6f854a3bfab11066a5d0fa56ed8a0c40b40afdd6574abf3743c5fd1a2344c.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_open-back.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_open-back.png)

### exit_open-front.png

![exit_open-front.png](../assets/5f/5fadae88c050ef2fdb452625223f81158efdd18e9f126ecea1f4ffe6e0c3b7ea.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_open-front.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_open-front.png)

### exit_open-v2-back.png

![exit_open-v2-back.png](../assets/53/5305aa09b33341319919c1865249ec2c50833f6045581bc22224811f029ce079.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_open-v2-back.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_open-v2-back.png)

### exit_open-v2-front.png

![exit_open-v2-front.png](../assets/4f/4f11173bab3f19cf717465d75a5cf02e22789845627db89ef3a13e0216715666.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_open-v2-front.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_open-v2-front.png)

### exit_open-v2.png

![exit_open-v2.png](../assets/e4/e438b11d74ffd765dd28924facaf462b24018034e70d306c29d1011dfcccc4dc.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_open-v2.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_open-v2.png)

### exit_open-v3-back.png

![exit_open-v3-back.png](../assets/9a/9a34ca29e6e899cc6441f0848dd83aa2d71a336f17a07890e744f33a3a3811ae.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_open-v3-back.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_open-v3-back.png)

### exit_open-v3-front.png

![exit_open-v3-front.png](../assets/1b/1b4f5200c1442696c4677abee090c8fac22c998a3ad04ba4ead9b19fd2c15b93.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_open-v3-front.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_open-v3-front.png)

### exit_open-v3.png

![exit_open-v3.png](../assets/b3/b341f5fa977564aff4ae9d3a14e16ecb60ba2d9a321de62bc107ea6cbdc638f2.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_open-v3.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_open-v3.png)

### exit_open.png

![exit_open.png](../assets/d4/d45d5fbe59d10152519ea075273cba0aa8877f44ad60533a94954df187600fce.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/exit_open.png](../../versions/epsilon/art/exports/mechanisms-v1/exit_open.png)

### groove_crossing.png

![groove_crossing.png](../assets/69/69f9836b602913a50e1c5caec5d8e42bece23977a062524ddfba8ce4e54f3457.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/groove_crossing.png](../../versions/epsilon/art/exports/mechanisms-v1/groove_crossing.png)

### mechanism-atlas.png

![mechanism-atlas.png](../assets/1e/1edb2ef90c147bfccd9eedd1c81958cb90229787a715d9950b23b79f00213d0f.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/mechanism-atlas.png](../../versions/epsilon/art/exports/mechanisms-v1/mechanism-atlas.png)

### plate_held.png

![plate_held.png](../assets/45/45db92e2d7c54b2589b46b7654c571986960c5ea5a05be293bc1aa20e9f59ab1.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/plate_held.png](../../versions/epsilon/art/exports/mechanisms-v1/plate_held.png)

### plate_released.png

![plate_released.png](../assets/64/641086b80d6a06924e715c041e3c4bf065e234cb25ca96167921d37fc67b2987.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/plate_released.png](../../versions/epsilon/art/exports/mechanisms-v1/plate_released.png)

### portal_blue_active-back.png

![portal_blue_active-back.png](../assets/3b/3ba292f4782226c9a722885759ce26e20a4c9def5361f97095470de899cebad2.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-back.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-back.png)

### portal_blue_active-front.png

![portal_blue_active-front.png](../assets/02/02a53eb3091c0d5ef282656321b3950a5a90017c73f2074d2c60916abaacf63c.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-front.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-front.png)

### portal_blue_active-v2-back.png

![portal_blue_active-v2-back.png](../assets/51/518091108e7f89c6633e87646911711937359c854b2ab4b6a363a35c57906727.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v2-back.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v2-back.png)

### portal_blue_active-v2-front.png

![portal_blue_active-v2-front.png](../assets/06/06aebfc4629616ff2e17568cf17619638ae701372bbadcb1f8e4ff21816d9a1a.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v2-front.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v2-front.png)

### portal_blue_active-v2.png

![portal_blue_active-v2.png](../assets/34/34d9ce0dd35b5910a2853af09624e77ba5ae7510a4aaf22e7a3ce9df6a84a651.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v2.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v2.png)

### portal_blue_active-v3-back.png

![portal_blue_active-v3-back.png](../assets/92/92d55511361179076b310f86826934e8e3203ee2dd4335987973c143110e19dc.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v3-back.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v3-back.png)

### portal_blue_active-v3-front.png

![portal_blue_active-v3-front.png](../assets/a4/a47bfc0ee93080c7de09582f21f2aa16513479e4b81846ab3be4b06e56f2ce8a.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v3-front.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v3-front.png)

### portal_blue_active-v3.png

![portal_blue_active-v3.png](../assets/87/875473e1a5dd588d572b33169f96d273e28aea0c50cedcd458054b268cbf4c50.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v3.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_active-v3.png)

### portal_blue_active.png

![portal_blue_active.png](../assets/43/43e9043d19d92a03b0cfc9c1966c842e1861c2c4bc67b140772f12c86cd6ef20.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_active.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_active.png)

### portal_blue_inactive-back.png

![portal_blue_inactive-back.png](../assets/23/235f2cc0d36383dc233a26c92e4d1310e61223fd2809e37dcb0f4e2a8fa5bb56.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-back.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-back.png)

### portal_blue_inactive-front.png

![portal_blue_inactive-front.png](../assets/41/418665a999d43a86740bf82f1466e794764954d0b28c310c48279ae686ac0c2d.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-front.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-front.png)

### portal_blue_inactive-v2-back.png

![portal_blue_inactive-v2-back.png](../assets/57/57bf0ed30eb751e7354526358f165844d577c8a0cba9cd85659e7d92fd5d5ac0.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v2-back.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v2-back.png)

### portal_blue_inactive-v2-front.png

![portal_blue_inactive-v2-front.png](../assets/a7/a77f5ee90cd0c3a87dc65e37140afd3fbaf59894b68a742f77289f14f468d907.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v2-front.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v2-front.png)

### portal_blue_inactive-v2.png

![portal_blue_inactive-v2.png](../assets/08/088fb7e7bada9b1f0512d2bfc58659e93c04f615045627f2f1238f909a555306.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v2.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v2.png)

### portal_blue_inactive-v3-back.png

![portal_blue_inactive-v3-back.png](../assets/4c/4c62c41c6fc7fc35e7434d45c2e717d286bde9816b9eb042409a0df3afee49f8.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v3-back.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v3-back.png)

### portal_blue_inactive-v3-front.png

![portal_blue_inactive-v3-front.png](../assets/7a/7a8ad0290e624789c757eb1a17e36167d43221aff8c9cd7dbdf0463bd972b116.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v3-front.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v3-front.png)

### portal_blue_inactive-v3.png

![portal_blue_inactive-v3.png](../assets/6f/6ff0a7cc7ca955646fe42e946a2a67396805ce85642ff7aa16d5b8f1684dd069.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v3.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive-v3.png)

### portal_blue_inactive.png

![portal_blue_inactive.png](../assets/32/32d0992db3f3d6e239ff038e15e244c07159ae2753c316b35075437c8bbe4663.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_blue_inactive.png)

### portal_orange_active-back.png

![portal_orange_active-back.png](../assets/e6/e637e504234415a851ce574f5cd893119185a903790ea463935adbe40a84c406.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-back.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-back.png)

### portal_orange_active-front.png

![portal_orange_active-front.png](../assets/47/47243ef2137f6cfeab4531879faa11ad8d4224665dfd4d2ff678728d1c797055.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-front.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-front.png)

### portal_orange_active-v2-back.png

![portal_orange_active-v2-back.png](../assets/f4/f4b49101b6c19d40c424c35750c88abb0110e61c31257dc95dc23b070ba7a2df.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v2-back.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v2-back.png)

### portal_orange_active-v2-front.png

![portal_orange_active-v2-front.png](../assets/6e/6e4b54b24a9882d7755cfb85701d4215279ea8d7f28c2067d25b4c1e4995a2ab.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v2-front.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v2-front.png)

### portal_orange_active-v2.png

![portal_orange_active-v2.png](../assets/20/20d7439b37045289e9e122beb37917b593bd44af54c63736af16aab3cbbfa88e.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v2.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v2.png)

### portal_orange_active-v3-back.png

![portal_orange_active-v3-back.png](../assets/e2/e23a5e5de3301af81e56d9ddf969dfceb61fb6968f3b22236054758aa81c047a.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v3-back.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v3-back.png)

### portal_orange_active-v3-front.png

![portal_orange_active-v3-front.png](../assets/38/387954b06ea1a6769e1bf2e751ad0524cc2b1e1ddedbdf3a9e5143d6d145cd0a.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v3-front.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v3-front.png)

### portal_orange_active-v3.png

![portal_orange_active-v3.png](../assets/b8/b8be1c31c519425a3ed27e0c19bb4a66d0629dfa17eda1163ad2e6885c8bb53d.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v3.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_active-v3.png)

### portal_orange_active.png

![portal_orange_active.png](../assets/c4/c4c200b144a99a0480ad2e071740caf0623f9f7741732b46b5800df44a2a1f8c.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_active.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_active.png)

### portal_orange_inactive-back.png

![portal_orange_inactive-back.png](../assets/1f/1f1fa3075e5d53c3b10fb91aebc49693980adbf3c44579ed73b38cd558048079.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-back.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-back.png)

### portal_orange_inactive-front.png

![portal_orange_inactive-front.png](../assets/ef/efa7b7bdd07966a487dc51b6dd730b422ee4e1544697ec62c673ca9f30ab5ef9.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-front.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-front.png)

### portal_orange_inactive-v2-back.png

![portal_orange_inactive-v2-back.png](../assets/b4/b43de0c0094827e44efc89275d569510ef3d8a55793cf241160fb54927937e57.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v2-back.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v2-back.png)

### portal_orange_inactive-v2-front.png

![portal_orange_inactive-v2-front.png](../assets/29/29c833c487e7df5526f044ecba023b7bf2c218c2ece1c35b40afae1742deaf2c.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v2-front.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v2-front.png)

### portal_orange_inactive-v2.png

![portal_orange_inactive-v2.png](../assets/f1/f1af3242f68086d5636a6b6a5795b092df46b3429823909069881a215707ed50.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v2.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v2.png)

### portal_orange_inactive-v3-back.png

![portal_orange_inactive-v3-back.png](../assets/e8/e82611c0a16e57cd4051f3b47c194f62953cf9f00dbe0d2b9387e44901bec095.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v3-back.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v3-back.png)

### portal_orange_inactive-v3-front.png

![portal_orange_inactive-v3-front.png](../assets/9e/9e0b4bf954f8f54dfe1f5c6445ba6025c720b0d63773f49d89774ca06f26f291.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v3-front.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v3-front.png)

### portal_orange_inactive-v3.png

![portal_orange_inactive-v3.png](../assets/c0/c0d518af79a0b85f008933d20efbb5f4deb217d60fb301925ee5c4462a64aac1.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v3.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive-v3.png)

### portal_orange_inactive.png

![portal_orange_inactive.png](../assets/22/228895e691f7e91d4802d51e055bb935e4c8b4ace6fb2450b1386144eceddded.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive.png](../../versions/epsilon/art/exports/mechanisms-v1/portal_orange_inactive.png)

### rolling_boulder.png

![rolling_boulder.png](../assets/a5/a50db894f2f14c9405fb1bccf6caf921afe42e628ce10cd2b0730e7a657881b8.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/rolling_boulder.png](../../versions/epsilon/art/exports/mechanisms-v1/rolling_boulder.png)

### spikes_active.png

![spikes_active.png](../assets/a7/a73c7a4ade91a40f379aa295080788f332dfde1f78847b180be1f91daa1f5904.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/spikes_active.png](../../versions/epsilon/art/exports/mechanisms-v1/spikes_active.png)

### spikes_idle.png

![spikes_idle.png](../assets/98/987b9d1b609f88fc02ffc9a11d99d526b571f02feae52f364269ae28f66db50d.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/spikes_idle.png](../../versions/epsilon/art/exports/mechanisms-v1/spikes_idle.png)

### spikes_retreat-v2.png

![spikes_retreat-v2.png](../assets/73/7373596e1f1a7e649d806195f6dc5e1b89746ec7c816d0595c5d50987081a1e0.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/spikes_retreat-v2.png](../../versions/epsilon/art/exports/mechanisms-v1/spikes_retreat-v2.png)

### spikes_retreat.png

![spikes_retreat.png](../assets/fa/fab6a49389f71176e459702750df98a96872d5f9640cb95a4c1bdf39fbd0d3a3.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/spikes_retreat.png](../../versions/epsilon/art/exports/mechanisms-v1/spikes_retreat.png)

### spikes_warning.png

![spikes_warning.png](../assets/a1/a1db5f361ffe58640edf55f6579787b744fffcc72e2bf128ec458c775a3251f3.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/spikes_warning.png](../../versions/epsilon/art/exports/mechanisms-v1/spikes_warning.png)

### switch_off.png

![switch_off.png](../assets/9b/9b186654616672660cd64134f855adbb05cf087f2f66b008d4ebeb69d6cad25f.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/switch_off.png](../../versions/epsilon/art/exports/mechanisms-v1/switch_off.png)

### switch_on.png

![switch_on.png](../assets/e7/e7d89739925631b2ed8c670b2b6a4551834398efca7fb5e2f4f3e1166feb2a21.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/switch_on.png](../../versions/epsilon/art/exports/mechanisms-v1/switch_on.png)

### threshold-keep-mask-3x3.png

![threshold-keep-mask-3x3.png](../assets/f3/f3d9d393e4053b83de1a466467d436076b70be502b5c1f684df6bd24d7255ca1.png)

Live source: [versions/epsilon/art/exports/mechanisms-v1/threshold-keep-mask-3x3.png](../../versions/epsilon/art/exports/mechanisms-v1/threshold-keep-mask-3x3.png)

### clearing-v1.png

![clearing-v1.png](../assets/b6/b6d97120569072b0577187bb03fa972f21dc0813ca3c369ca8eb4bc439a83008.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/food/clearing-v1.png](../../versions/epsilon/art/previews/round-19-preproduction/food/clearing-v1.png)

### crystal_cave-v1.png

![crystal_cave-v1.png](../assets/08/0898ab1c54f6ca664ade7e3c7c27f74e3a8465c49932c5b4fe0c30220c12d455.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/food/crystal_cave-v1.png](../../versions/epsilon/art/previews/round-19-preproduction/food/crystal_cave-v1.png)

### desert-v1.png

![desert-v1.png](../assets/bb/bb3ab40f4f606f00cb85f02ef51d51a6b6d8c3a710fe1679621ffb90f3146e16.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/food/desert-v1.png](../../versions/epsilon/art/previews/round-19-preproduction/food/desert-v1.png)

### ice-v1.png

![ice-v1.png](../assets/2e/2e6dd47520573ff8e860a35e10d21362cf341465f4440b1763d21396060084c2.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/food/ice-v1.png](../../versions/epsilon/art/previews/round-19-preproduction/food/ice-v1.png)

### marsh-v1.png

![marsh-v1.png](../assets/bd/bd8453f107598a34eaed74ee1d1ec8312e6582d386fb6e1097a0a5fc721eb6f9.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/food/marsh-v1.png](../../versions/epsilon/art/previews/round-19-preproduction/food/marsh-v1.png)

### sunken_ruins-v1.png

![sunken_ruins-v1.png](../assets/6d/6d31c3839c79c06d08c1911a4d7370ac5507de463bd56d6817686a2c6269ddd3.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/food/sunken_ruins-v1.png](../../versions/epsilon/art/previews/round-19-preproduction/food/sunken_ruins-v1.png)

### tropical-v1.png

![tropical-v1.png](../assets/cd/cd8bcc7f98553d471231866d61a9c6ea02dd3d75d30e4948af3c02c3d4f0c6c9.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/food/tropical-v1.png](../../versions/epsilon/art/previews/round-19-preproduction/food/tropical-v1.png)

### twilight_forest-v1.png

![twilight_forest-v1.png](../assets/00/000e78cac21a186235739075015130f8817a5aaa720c2f77d119cd53722ca508.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/food/twilight_forest-v1.png](../../versions/epsilon/art/previews/round-19-preproduction/food/twilight_forest-v1.png)

### volcano-v1.png

![volcano-v1.png](../assets/d2/d2d6f89f8b433507b393749522b7dd62e14135b4596e7718f489fc3b928eeed0.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/food/volcano-v1.png](../../versions/epsilon/art/previews/round-19-preproduction/food/volcano-v1.png)

### mechanisms-v1.png

![mechanisms-v1.png](../assets/43/4351241f225e06b04767a7c8ef0b4e9be3fc97848a8362d7a2162a1ee3eb129b.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/mechanisms/mechanisms-v1.png](../../versions/epsilon/art/previews/round-19-preproduction/mechanisms/mechanisms-v1.png)

### mechanisms-v2.png

![mechanisms-v2.png](../assets/06/0640df6324eb8dbeaf5602e0f656fcef49c0cdb05d96ac29db8f6a6f2ef2fa76.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/mechanisms/mechanisms-v2.png](../../versions/epsilon/art/previews/round-19-preproduction/mechanisms/mechanisms-v2.png)

### mechanisms-v3.png

![mechanisms-v3.png](../assets/88/881f4bcee189196e0260aa22e8a59387386e28ba994ad8cf4428e3236f6acc50.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/mechanisms/mechanisms-v3.png](../../versions/epsilon/art/previews/round-19-preproduction/mechanisms/mechanisms-v3.png)

### mechanisms-v4.png

![mechanisms-v4.png](../assets/60/601f6276b79d72197bc8d085861f7982c54b38f4d129982798d9f55135df6d47.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/mechanisms/mechanisms-v4.png](../../versions/epsilon/art/previews/round-19-preproduction/mechanisms/mechanisms-v4.png)

### food-clean-v1.png

![food-clean-v1.png](../assets/1f/1fc0e09e00c5e6fd273d1691f6901e3175b55015c33e1a617ead1970c65a5031.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/native/food-clean-v1.png](../../versions/epsilon/art/previews/round-19-preproduction/native/food-clean-v1.png)

### food-guides-v1.png

![food-guides-v1.png](../assets/98/98fddd02672fcca80ccbbe43ebb389a1483d473ccd382845f93b826debd2a27e.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/native/food-guides-v1.png](../../versions/epsilon/art/previews/round-19-preproduction/native/food-guides-v1.png)

### mechanisms-clean-v1.png

![mechanisms-clean-v1.png](../assets/c9/c9f03153a6aca753949605f2191dd6995ea3db0763ea376b62d1a79fb3af779f.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/native/mechanisms-clean-v1.png](../../versions/epsilon/art/previews/round-19-preproduction/native/mechanisms-clean-v1.png)

### mechanisms-guides-v1.png

![mechanisms-guides-v1.png](../assets/72/7233f2ce9635bbbd3aeac009f0ae2d86076dee014e6e9b9bc33a2228af1e4b64.png)

Live source: [versions/epsilon/art/previews/round-19-preproduction/native/mechanisms-guides-v1.png](../../versions/epsilon/art/previews/round-19-preproduction/native/mechanisms-guides-v1.png)

### source-v1.png

![source-v1.png](../assets/c0/c09c3e911a59d380faa8cd2abe71465fd6d89a52a7da076d68b9cbdb2b70a6eb.png)

Live source: [versions/epsilon/art/source/round-19-preproduction/clearing/source-v1.png](../../versions/epsilon/art/source/round-19-preproduction/clearing/source-v1.png)

### source-v1.png

![source-v1.png](../assets/de/de6b5ed87aace1333c7a741be24154f148c508e1effcceea2f0a3c519b206a36.png)

Live source: [versions/epsilon/art/source/round-19-preproduction/crystal_cave/source-v1.png](../../versions/epsilon/art/source/round-19-preproduction/crystal_cave/source-v1.png)

### source-v1.png

![source-v1.png](../assets/c0/c03f993e1d09d86aebe638f6e7720ff1a2e58d94a2181cee743f6b4ef0a009a5.png)

Live source: [versions/epsilon/art/source/round-19-preproduction/desert/source-v1.png](../../versions/epsilon/art/source/round-19-preproduction/desert/source-v1.png)

### source-v2.png

![source-v2.png](../assets/2b/2b4fe0be61dd00f5b3019990573d3d91a32c83fc13bd487d31622772fc650fea.png)

Live source: [versions/epsilon/art/source/round-19-preproduction/desert/source-v2.png](../../versions/epsilon/art/source/round-19-preproduction/desert/source-v2.png)

### source-v1.png

![source-v1.png](../assets/fc/fc7655adb9a7fefbe34ccac1922d1c154815bd20d8e6e347a8fe80810a9cd906.png)

Live source: [versions/epsilon/art/source/round-19-preproduction/ice/source-v1.png](../../versions/epsilon/art/source/round-19-preproduction/ice/source-v1.png)

### source-v1.png

![source-v1.png](../assets/1c/1c25857f4073494a5d7f7386650de2686ef06ba8eb8efe7f6d005b0ed0fb67f3.png)

Live source: [versions/epsilon/art/source/round-19-preproduction/marsh/source-v1.png](../../versions/epsilon/art/source/round-19-preproduction/marsh/source-v1.png)

### source-crossings-v1.png

![source-crossings-v1.png](../assets/35/359ecb4d479dcbccf368e0d2722b7b49eeeecea4870a702f3d8c0777d09df6b3.png)

Live source: [versions/epsilon/art/source/round-19-preproduction/mechanisms/source-crossings-v1.png](../../versions/epsilon/art/source/round-19-preproduction/mechanisms/source-crossings-v1.png)

### source-portals-v1.png

![source-portals-v1.png](../assets/10/101694ef537e3f7fdbcb126cf5bde8bf7ca39aeeed3ae6310989f55cdcd76254.png)

Live source: [versions/epsilon/art/source/round-19-preproduction/mechanisms/source-portals-v1.png](../../versions/epsilon/art/source/round-19-preproduction/mechanisms/source-portals-v1.png)

### source-traps-v1.png

![source-traps-v1.png](../assets/37/37e21aee0b0f3cd4e388e959b9a006174ad11919fca2a08bc74dd815b544c4d7.png)

Live source: [versions/epsilon/art/source/round-19-preproduction/mechanisms/source-traps-v1.png](../../versions/epsilon/art/source/round-19-preproduction/mechanisms/source-traps-v1.png)

### source-traps-v2.png

![source-traps-v2.png](../assets/a0/a0b52a431fb7a093c75e54e22f242208dd9f3bb1d357f1b6e2d2d8728049f224.png)

Live source: [versions/epsilon/art/source/round-19-preproduction/mechanisms/source-traps-v2.png](../../versions/epsilon/art/source/round-19-preproduction/mechanisms/source-traps-v2.png)

### source-v1.png

![source-v1.png](../assets/9e/9efbaa6d68babf8df517623edfe4ebdf20fbe23e593e4144e45ba6724a23b47a.png)

Live source: [versions/epsilon/art/source/round-19-preproduction/sunken_ruins/source-v1.png](../../versions/epsilon/art/source/round-19-preproduction/sunken_ruins/source-v1.png)

### source-v1.png

![source-v1.png](../assets/5b/5b3e1f93db1cf32ce04e3c2e55af937faf69256c80a26dcbc128abffe1bbbebc.png)

Live source: [versions/epsilon/art/source/round-19-preproduction/tropical/source-v1.png](../../versions/epsilon/art/source/round-19-preproduction/tropical/source-v1.png)

### source-v1.png

![source-v1.png](../assets/c7/c70e5576494d26b6d5a7a49eca16836671710660bc8a92446ffbef93512214dd.png)

Live source: [versions/epsilon/art/source/round-19-preproduction/twilight_forest/source-v1.png](../../versions/epsilon/art/source/round-19-preproduction/twilight_forest/source-v1.png)

### source-v1.png

![source-v1.png](../assets/9e/9e50f7985a012ecbe054baf06cb17ce4596daf4dd615cb695db4130e21f41305.png)

Live source: [versions/epsilon/art/source/round-19-preproduction/volcano/source-v1.png](../../versions/epsilon/art/source/round-19-preproduction/volcano/source-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/2f/2f407c34102c8fd6f4f8bb6380e022328153b75d4095cac613fc08099b9b4872.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [FOOD-AND-BIOMES.md](../assets/a3/a34209f0c8ffc7e4a2e8e8118bc3007c374b8f79cf601c88ca3b2adc3f1d812e.md.txt) — [versions/epsilon/FOOD-AND-BIOMES.md](../../versions/epsilon/FOOD-AND-BIOMES.md)
- [PLAN.md](../assets/dc/dc962b10deece707f9ece7d2ba776e6377b1c5cd11e37b6e2d4fb68e7710948b.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/f6/f6b4fc678b2de0bc1675d6fb7af8200f446f3894ad2696a9d03fc47b7c9259f5.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/45/45e979c73066c58d0ff8121f9ed963bc2841094799b88ff49e9d8ce30b2fa50c.md.txt) — [versions/epsilon/art/README.md](../../versions/epsilon/art/README.md)
- [food-atlas.json](../assets/20/20993b654d1c962bafbb0328f8bd7cbbc6ec5f2a6952945aa6b33baeee347344.json) — [versions/epsilon/art/exports/food-production-v1/clearing/food-atlas.json](../../versions/epsilon/art/exports/food-production-v1/clearing/food-atlas.json)
- [validation.json](../assets/d2/d249fb7106aa26de8c05fe9c2c5834b8b3d6870628613cd1b05601fc80193061.json) — [versions/epsilon/art/exports/food-production-v1/clearing/validation.json](../../versions/epsilon/art/exports/food-production-v1/clearing/validation.json)
- [food-atlas.json](../assets/20/20c54a889c79e56839fb3ee0383cae0e36487a2ee8bfba5ca16e7bb7231350b0.json) — [versions/epsilon/art/exports/food-production-v1/crystal_cave/food-atlas.json](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/food-atlas.json)
- [png-checks-v1.json](../assets/c2/c278af422f9de3a0f0a94a7e441b976feef8a0531eae7bd6e3239affde91f464.json) — [versions/epsilon/art/exports/food-production-v1/crystal_cave/png-checks-v1.json](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/png-checks-v1.json)
- [validation.json](../assets/82/825e9d2ecd39f83b4c1372035580ca460444141dd1e0f9b04c1addc285507916.json) — [versions/epsilon/art/exports/food-production-v1/crystal_cave/validation.json](../../versions/epsilon/art/exports/food-production-v1/crystal_cave/validation.json)
- [food-atlas.json](../assets/d0/d02e08e1c275f2fa9cb7b003dbb80c1c1a1769a7c725356d9a8252102dfa098d.json) — [versions/epsilon/art/exports/food-production-v1/desert/food-atlas.json](../../versions/epsilon/art/exports/food-production-v1/desert/food-atlas.json)
- [validation.json](../assets/4a/4a7dd46145812a3bfa85d7aab2d11740926cefb71331975bf34a0c645d4bf27b.json) — [versions/epsilon/art/exports/food-production-v1/desert/validation.json](../../versions/epsilon/art/exports/food-production-v1/desert/validation.json)
- [food-atlas.json](../assets/9d/9d61e871ff0df0ed2d5cffbd6d77254da2748c4c111feac6a6369c976a38e4bf.json) — [versions/epsilon/art/exports/food-production-v1/ice/food-atlas.json](../../versions/epsilon/art/exports/food-production-v1/ice/food-atlas.json)
- [validation.json](../assets/74/749bd2053e9bc6b870d096904b0474a98ccb06f779864884047581b2b877b45a.json) — [versions/epsilon/art/exports/food-production-v1/ice/validation.json](../../versions/epsilon/art/exports/food-production-v1/ice/validation.json)
- [food-atlas.json](../assets/8c/8c89ea76e0cfc9cbf9726d8023322168d96baf4be53eec02b33e0b1a63c38d60.json) — [versions/epsilon/art/exports/food-production-v1/marsh/food-atlas.json](../../versions/epsilon/art/exports/food-production-v1/marsh/food-atlas.json)
- [png-checks-v1.json](../assets/9c/9c75e2fa8b4fe6de0e6adb0bd8d6fbc85a9b301f8afbc8b5ce61f8e14a0dc9c7.json) — [versions/epsilon/art/exports/food-production-v1/marsh/png-checks-v1.json](../../versions/epsilon/art/exports/food-production-v1/marsh/png-checks-v1.json)
- [validation.json](../assets/6c/6c7ecd0ea9f7c5342ddcc9153d92a49d58cf57affe2fc6a0365f8f2f0e3e0282.json) — [versions/epsilon/art/exports/food-production-v1/marsh/validation.json](../../versions/epsilon/art/exports/food-production-v1/marsh/validation.json)
- [food-atlas.json](../assets/1c/1cffaa6ad8b7e82ccf08c958ff3900724f77c4abb3ad9bcb56c27857359895f0.json) — [versions/epsilon/art/exports/food-production-v1/sunken_ruins/food-atlas.json](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/food-atlas.json)
- [png-checks-v1.json](../assets/6a/6a7c0f44b3a0a0707ba1a0c8ab26052b461125840e7dc84a835871c2bc889345.json) — [versions/epsilon/art/exports/food-production-v1/sunken_ruins/png-checks-v1.json](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/png-checks-v1.json)
- [validation.json](../assets/8c/8cad5eb362b71f56d4d8c0d3112063459a7566a6552297b93f7abd920281e67f.json) — [versions/epsilon/art/exports/food-production-v1/sunken_ruins/validation.json](../../versions/epsilon/art/exports/food-production-v1/sunken_ruins/validation.json)
- [food-atlas.json](../assets/e3/e32e0df6fad4cb7e867af84f760443d407ad20308ab9edfdff5e1b84d121d2fa.json) — [versions/epsilon/art/exports/food-production-v1/tropical/food-atlas.json](../../versions/epsilon/art/exports/food-production-v1/tropical/food-atlas.json)
- [png-checks-v1.json](../assets/1c/1c124c94ada3facbbb2fd17d87d3f262e2dc1974e0c9b3b0daa491bc4ff67bc9.json) — [versions/epsilon/art/exports/food-production-v1/tropical/png-checks-v1.json](../../versions/epsilon/art/exports/food-production-v1/tropical/png-checks-v1.json)
- [validation.json](../assets/b5/b5b321c4c5324b01ef1ae4d390150feab00be9ed582efb4c7cb7c38bdde12be9.json) — [versions/epsilon/art/exports/food-production-v1/tropical/validation.json](../../versions/epsilon/art/exports/food-production-v1/tropical/validation.json)
- [food-atlas.json](../assets/a4/a4093601e36167be66329487035d2654c7fcef1f8d91b32bfbd401895de6dc86.json) — [versions/epsilon/art/exports/food-production-v1/twilight_forest/food-atlas.json](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/food-atlas.json)
- [validation.json](../assets/e8/e84023c219c238f0f8b9fe5dc427916c314c5f16e75d763ae393b1a22844938a.json) — [versions/epsilon/art/exports/food-production-v1/twilight_forest/validation.json](../../versions/epsilon/art/exports/food-production-v1/twilight_forest/validation.json)
- [food-atlas.json](../assets/cc/cc259a97ef7068576fd595f30a23dfd9b15ea41f7c3b4ed123eb236d675cc0b3.json) — [versions/epsilon/art/exports/food-production-v1/volcano/food-atlas.json](../../versions/epsilon/art/exports/food-production-v1/volcano/food-atlas.json)
- [png-checks-v1.json](../assets/1e/1e5e1d591003815da3510f499f7d834e7cbed4b8988fcacd96164752ad0ca2d5.json) — [versions/epsilon/art/exports/food-production-v1/volcano/png-checks-v1.json](../../versions/epsilon/art/exports/food-production-v1/volcano/png-checks-v1.json)
- [validation.json](../assets/d7/d7a977bde44bc1d1823297a562c1ba80d236696a00fdfd5e8cc343e786326d70.json) — [versions/epsilon/art/exports/food-production-v1/volcano/validation.json](../../versions/epsilon/art/exports/food-production-v1/volcano/validation.json)
- [manifest.json](../assets/93/932454ae978ebcb77a4ac17c358d09944331c7d539fdbda6ee559b75d5651fb0.json) — [versions/epsilon/art/exports/mechanisms-v1/manifest.json](../../versions/epsilon/art/exports/mechanisms-v1/manifest.json)
- [pack-report.txt](../assets/77/77d64460d96928d18de1f5bc80772f537a25a330b901a062a93f0b0889150ea1.txt) — [versions/epsilon/art/exports/mechanisms-v1/pack-report.txt](../../versions/epsilon/art/exports/mechanisms-v1/pack-report.txt)
- [validation.json](../assets/7c/7c82bae6b77408b7e796ef50a657c451a3b3c037f3729f8128eb3b5eee519a62.json) — [versions/epsilon/art/exports/mechanisms-v1/validation.json](../../versions/epsilon/art/exports/mechanisms-v1/validation.json)
- [manifest.json](../assets/7d/7dd7b8025ddc780180c5ea855d2068d6a8137fef114fbd13cad1cb91af97b4c8.json) — [versions/epsilon/art/manifest.json](../../versions/epsilon/art/manifest.json)
- [README.md](../assets/03/03e713b46c7f0372d4613743b1b9e24165f9e49c1d010eeb0338541510a2e8ff.md.txt) — [versions/epsilon/art/previews/round-19-preproduction/README.md](../../versions/epsilon/art/previews/round-19-preproduction/README.md)
- [test_arena_motion_path.txt](../assets/97/977cfa1fe318f7ae52251467f4b6574e2b8e8f7c051252d4d8404799350a1a27.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/4a/4a46a7f4bbfa7284ed2003ab8fb06053265f0d6e9327555f4a215109c0f24c90.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/9e/9ea31ee7aadd2d484431b0fd4c2aadbf81d9cc7df1e10971c97e8bce95ec27a2.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_arena_review.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/49/49d3d6908985b171dee804bdbbe5ce66bbadb94faf0cce2dd966eef4e8deb4ce.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/d6/d6896ec73167a7c0993a1e3463d8f3a8eb36d7a232e15bb732324f0980bbc757.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/24/2460266aa6a617182883f298173586c38dc1c2ad74a55023de6bc19c23d08c18.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/b2/b2305a3bb5391d55708c77f7fa03e603b16e5a388e97018f2757275376221c93.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_coordinated_head.txt)
- [test_coordination.txt](../assets/3a/3ad4f883a074ef66df69f06d8f13522c9c7483cfedfe2d20034e0774570158f9.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_coordination.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_coordination.txt)
- [test_directional_review.txt](../assets/61/610a9a4ce804503b67fa433c3d79f148afb680528984314342fced9fe8e1bdc3.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_directional_review.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_directional_review.txt)
- [test_food_library.txt](../assets/9f/9f5da88a9b48210cb0ffab4555726e741dfc35b2985c1ea991495f26fc45e211.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_food_library.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_food_library.txt)
- [test_reference_scene.txt](../assets/e7/e7e80576c0f3f833ca614685f6347e3da551cc907c90a8253412591ca43904d5.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_reference_scene.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_reference_scene.txt)
- [test_sprite_lab.txt](../assets/dc/dcdb20771a60e5d5149adcdfc61b5ecae51acb323d98b50a8f5ba52396d07ecc.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_sprite_lab.txt)
- [test_web_review.txt](../assets/0a/0abf4c41e0ce2c3d2b9e35f15501e027ff1721e089858ff4eb892bfff49b9b07.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_web_review.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/engine/test_web_review.txt)
- [metadata.txt](../assets/b0/b0d9bb0acf639900b712e2bdf97b13100c37a167f7d6d56430f63f3b8971582f.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/metadata.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/metadata.txt)
- [native-capture.txt](../assets/86/8688194ef99d6525b38c58df9c26c1a3350bbe5e8f0100717d79c2d549886b5a.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/native-capture.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/native-capture.txt)
- [preproduction.txt](../assets/7d/7d68e017696a6480dc3fcf5c1ab6b6738b889b8341eeb0f8b9e188df0f2a11f1.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/preproduction.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/preproduction.txt)
- [shadow-export.txt](../assets/23/23e5b40476cd9d71802f6a9b3f96a5aee0d2682da50d68d5f191a0e9c7adc3f1.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/shadow-export.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/shadow-export.txt)
- [shadows.txt](../assets/f5/f52ebe0fbba78adc27b5b0b8ef062bb4d59dcfa0891f5b21bb929567d2f38bef.txt) — [versions/epsilon/art/previews/round-19-preproduction/checks/shadows.txt](../../versions/epsilon/art/previews/round-19-preproduction/checks/shadows.txt)
- [README-exploratory.md](../assets/a8/a87dfe96b8b83cf8bccdde037066dbb4528290639d901bba5a940290492c8e2a.md.txt) — [versions/epsilon/art/previews/round-19-preproduction/food/README-exploratory.md](../../versions/epsilon/art/previews/round-19-preproduction/food/README-exploratory.md)
- [README-initial.md](../assets/74/7475fa42204215c6e29d7edf38781b25879d6b2f15bb3b0533f768c9bddf3a91.md.txt) — [versions/epsilon/art/previews/round-19-preproduction/food/README-initial.md](../../versions/epsilon/art/previews/round-19-preproduction/food/README-initial.md)
- [README.md](../assets/52/5276bb515d685dc0f59350f2edbc14934fd67d8ad9f2ba8ac6af677b3e0bbded.md.txt) — [versions/epsilon/art/previews/round-19-preproduction/mechanisms/README.md](../../versions/epsilon/art/previews/round-19-preproduction/mechanisms/README.md)
- [README.md](../assets/96/967948cc1ef1eb85e5f5fbc3e62e04a048e7e44b56f315f7e94da0878647188e.md.txt) — [versions/epsilon/art/source/README.md](../../versions/epsilon/art/source/README.md)
- [layout-v1.json](../assets/7e/7e2a5f7fe311825e22a50b84833e4cf1e4a0cf018163ca42a69b29db0baa857b.json) — [versions/epsilon/art/source/round-19-preproduction/clearing/layout-v1.json](../../versions/epsilon/art/source/round-19-preproduction/clearing/layout-v1.json)
- [prompt-v1.txt](../assets/d3/d3435da1053f97bdb8366f08e2566463e41833062a5f95683d12c2d5b91aa748.txt) — [versions/epsilon/art/source/round-19-preproduction/clearing/prompt-v1.txt](../../versions/epsilon/art/source/round-19-preproduction/clearing/prompt-v1.txt)
- [provenance-v1.json](../assets/c6/c6add52c12ed9a35994b612e1b9585e342df1d007fc91f6e7b437ba17bf8b597.json) — [versions/epsilon/art/source/round-19-preproduction/clearing/provenance-v1.json](../../versions/epsilon/art/source/round-19-preproduction/clearing/provenance-v1.json)
- [layout-v1.json](../assets/4f/4ff6b2c7971d408df692d520bbfef0bd8d456b8e357c2ff286137b25b4b9bb42.json) — [versions/epsilon/art/source/round-19-preproduction/crystal_cave/layout-v1.json](../../versions/epsilon/art/source/round-19-preproduction/crystal_cave/layout-v1.json)
- [prompt-v1.txt](../assets/be/be282da359759a2882fd30215ddab334993fa688e480daf36bec07931dec533e.txt) — [versions/epsilon/art/source/round-19-preproduction/crystal_cave/prompt-v1.txt](../../versions/epsilon/art/source/round-19-preproduction/crystal_cave/prompt-v1.txt)
- [layout-v1.json](../assets/66/66e84f17715916cac2644605c95e8c33585a663da8459bba8e43d35f1476aa68.json) — [versions/epsilon/art/source/round-19-preproduction/desert/layout-v1.json](../../versions/epsilon/art/source/round-19-preproduction/desert/layout-v1.json)
- [prompt-v1.txt](../assets/c9/c9146c26fea6240af71f114762d4702e13ede704c49d5e7e6b9f9e2a05027ded.txt) — [versions/epsilon/art/source/round-19-preproduction/desert/prompt-v1.txt](../../versions/epsilon/art/source/round-19-preproduction/desert/prompt-v1.txt)
- [prompt-v2.txt](../assets/a8/a8fa1ec906c085fdcc8ef7bb35828cfe809240ec894d34fe9f224ca246a83879.txt) — [versions/epsilon/art/source/round-19-preproduction/desert/prompt-v2.txt](../../versions/epsilon/art/source/round-19-preproduction/desert/prompt-v2.txt)
- [provenance-v1.json](../assets/da/da9c295bf930552ffbcc95595bb54d408b3ab0e485cd870e723d149400c57eaa.json) — [versions/epsilon/art/source/round-19-preproduction/desert/provenance-v1.json](../../versions/epsilon/art/source/round-19-preproduction/desert/provenance-v1.json)
- [layout-v1.json](../assets/4c/4caad389e018c26a1ededfe3a7442112a756997b3e6fb01caf8366e35d725ca6.json) — [versions/epsilon/art/source/round-19-preproduction/ice/layout-v1.json](../../versions/epsilon/art/source/round-19-preproduction/ice/layout-v1.json)
- [prompt-v1.txt](../assets/c8/c86219411a923add0402346df36adcc06e3065cb69a068a773cbb60b7f9561ec.txt) — [versions/epsilon/art/source/round-19-preproduction/ice/prompt-v1.txt](../../versions/epsilon/art/source/round-19-preproduction/ice/prompt-v1.txt)
- [provenance-v1.json](../assets/93/934f1ed50a84889b82eeb76d0600ebcab04e7c4d3e24a391d0b182557ad36bf6.json) — [versions/epsilon/art/source/round-19-preproduction/ice/provenance-v1.json](../../versions/epsilon/art/source/round-19-preproduction/ice/provenance-v1.json)
- [layout-v1.json](../assets/4b/4bdff6332d7b12cf422e44678193785ba281134e105f6742f8faf02501250123.json) — [versions/epsilon/art/source/round-19-preproduction/marsh/layout-v1.json](../../versions/epsilon/art/source/round-19-preproduction/marsh/layout-v1.json)
- [prompt-v1.txt](../assets/d7/d7703bc81afc2493d872321542297c66466fb6dcf7f3a2a58aa78d9031284d35.txt) — [versions/epsilon/art/source/round-19-preproduction/marsh/prompt-v1.txt](../../versions/epsilon/art/source/round-19-preproduction/marsh/prompt-v1.txt)
- [pack.swift](../assets/94/948a81c249d510a381c6ec75e3e22e224264cab808b0fe99d560df2b68634b94.swift) — [versions/epsilon/art/source/round-19-preproduction/mechanisms/pack.swift](../../versions/epsilon/art/source/round-19-preproduction/mechanisms/pack.swift)
- [prompt-crossings-v1.txt](../assets/c1/c1f962b932a53331ab5cb9719da78a52f403655e422d8fb40c566676ebae4c28.txt) — [versions/epsilon/art/source/round-19-preproduction/mechanisms/prompt-crossings-v1.txt](../../versions/epsilon/art/source/round-19-preproduction/mechanisms/prompt-crossings-v1.txt)
- [prompt-portals-v1.txt](../assets/2e/2e7564ba7221245c818a51da6b28f921a9013a37b3dcb517d5c08f73b4282a79.txt) — [versions/epsilon/art/source/round-19-preproduction/mechanisms/prompt-portals-v1.txt](../../versions/epsilon/art/source/round-19-preproduction/mechanisms/prompt-portals-v1.txt)
- [prompt-traps-v1.txt](../assets/97/970a1ff5e59c8bc0055ba18ab11cb7135059845a6aefd98d6d1a4edb89f92f98.txt) — [versions/epsilon/art/source/round-19-preproduction/mechanisms/prompt-traps-v1.txt](../../versions/epsilon/art/source/round-19-preproduction/mechanisms/prompt-traps-v1.txt)
- [prompt-traps-v2.txt](../assets/4b/4b60a35caa8b8e6650d2e9ee586c9d7f55bbbec580aad279dd95f13827291614.txt) — [versions/epsilon/art/source/round-19-preproduction/mechanisms/prompt-traps-v2.txt](../../versions/epsilon/art/source/round-19-preproduction/mechanisms/prompt-traps-v2.txt)
- [layout-v1.json](../assets/4e/4e93d8251d94dbc916bc6f55ae786ec2b590e79dd3824d44252f0b73acc3e8d5.json) — [versions/epsilon/art/source/round-19-preproduction/sunken_ruins/layout-v1.json](../../versions/epsilon/art/source/round-19-preproduction/sunken_ruins/layout-v1.json)
- [prompt-v1.txt](../assets/05/051517ac8d307a64a4c4d0f021fcf832610e8bc41772017abf67d36d603f6c57.txt) — [versions/epsilon/art/source/round-19-preproduction/sunken_ruins/prompt-v1.txt](../../versions/epsilon/art/source/round-19-preproduction/sunken_ruins/prompt-v1.txt)
- [layout-v1.json](../assets/ca/ca0ab70a76bb6a09968499a485baf6dd050eba66d5f747d21f55fcec8f0d0ac7.json) — [versions/epsilon/art/source/round-19-preproduction/tropical/layout-v1.json](../../versions/epsilon/art/source/round-19-preproduction/tropical/layout-v1.json)
- [prompt-v1.txt](../assets/ed/ed66224b59efc99e371bdd8d3162bf7b15f4828fc151a169e6d049bec935e7fa.txt) — [versions/epsilon/art/source/round-19-preproduction/tropical/prompt-v1.txt](../../versions/epsilon/art/source/round-19-preproduction/tropical/prompt-v1.txt)
- [layout-v1.json](../assets/34/3497cca50c6b1eeb83831a2275e93a14543fa50e89e625dbadb604e6cd9f8b63.json) — [versions/epsilon/art/source/round-19-preproduction/twilight_forest/layout-v1.json](../../versions/epsilon/art/source/round-19-preproduction/twilight_forest/layout-v1.json)
- [prompt-v1.txt](../assets/f9/f9de6b677492f455ed1ceaa0d4d5c14e609651fdbccaea9b07cfccdf90a7b1ec.txt) — [versions/epsilon/art/source/round-19-preproduction/twilight_forest/prompt-v1.txt](../../versions/epsilon/art/source/round-19-preproduction/twilight_forest/prompt-v1.txt)
- [provenance-v1.json](../assets/58/58de4fa5cf1d5e29c0cda29d8e8d71c366a00723990fb77e4c086bddca932ca6.json) — [versions/epsilon/art/source/round-19-preproduction/twilight_forest/provenance-v1.json](../../versions/epsilon/art/source/round-19-preproduction/twilight_forest/provenance-v1.json)
- [layout-v1.json](../assets/bd/bd9af405aa10171a9586bf77bbfc9f5c843bef3c08360520b6778467c2a8cb03.json) — [versions/epsilon/art/source/round-19-preproduction/volcano/layout-v1.json](../../versions/epsilon/art/source/round-19-preproduction/volcano/layout-v1.json)
- [prompt-v1.txt](../assets/94/9479c5a462e101d65ef1c7eb5831b771e67900f31533564690ea401a2c4ba7fc.txt) — [versions/epsilon/art/source/round-19-preproduction/volcano/prompt-v1.txt](../../versions/epsilon/art/source/round-19-preproduction/volcano/prompt-v1.txt)
- [food-catalogue.json](../assets/73/734effc0c74fcebddfa27e0edccdd28755223ea32d63ba52514d7c42022150ea.json) — [versions/epsilon/data/design/food-catalogue.json](../../versions/epsilon/data/design/food-catalogue.json)
- [mechanism-art-v1.json](../assets/41/411a72a98a90e8ebf2fe0ffec9e43064f9d8382f1a1ba73d173147bd594adde3.json) — [versions/epsilon/data/design/mechanism-art-v1.json](../../versions/epsilon/data/design/mechanism-art-v1.json)
- [preproduction_review.gd](../assets/bb/bb327373e15ebf940b3fc108231971f7f5251dc3242776fe3ae258a9fe386858.gd) — [versions/epsilon/presentation/preproduction_review.gd](../../versions/epsilon/presentation/preproduction_review.gd)
- [preproduction_review.tscn](../assets/36/36946b755457f0da2e6f53655d46e13a90edddb3b8d1d91a0eba5952aabf782d.tscn) — [versions/epsilon/presentation/preproduction_review.tscn](../../versions/epsilon/presentation/preproduction_review.tscn)
- [test_preproduction.gd](../assets/1e/1e2e6514c6521c1acfd01b8de63f93b7ee914cd6001b28a7e407d603babeeda8.gd) — [versions/epsilon/tests/test_preproduction.gd](../../versions/epsilon/tests/test_preproduction.gd)
- [test_preproduction_capture.gd](../assets/db/dbca247b18111af4e1f6615b3efea1565f77fc51752a76dbdbfe019d81659d09.gd) — [versions/epsilon/tests/test_preproduction_capture.gd](../../versions/epsilon/tests/test_preproduction_capture.gd)
- [test_preproduction_shadows.gd](../assets/cc/cc28ae6024d87ab2cfe71c3f8e454a8b911c7647b9adcb46f1e8d50f989731a0.gd) — [versions/epsilon/tests/test_preproduction_shadows.gd](../../versions/epsilon/tests/test_preproduction_shadows.gd)
- [Launch-preproduction.command](../assets/b4/b4d509f3506ef82edc1bae65d19c1301deb9770210d6cf472879458ba394566d.command) — [versions/epsilon/tools/launchers/Launch-preproduction.command](../../versions/epsilon/tools/launchers/Launch-preproduction.command)
- [pack_food_production.swift](../assets/77/773f6352a5d3ac4dfde5b8014adff821028e28d56879f1472658015fa5c82806.swift) — [versions/epsilon/tools/pack_food_production.swift](../../versions/epsilon/tools/pack_food_production.swift)
- [validate_preproduction.py](../assets/76/76ac06fb47c9235400fe3bd1c4073b0123db646cda47a73abbec7c7ffd529492.py) — [versions/epsilon/tools/validate_preproduction.py](../../versions/epsilon/tools/validate_preproduction.py)

## Archive record

388 source files, 367 distinct file contents. [Entry metadata](../entries/r21-01-biome-mechanism-preproduction.json) · [Snapshot hashes and provenance](../index.json)
