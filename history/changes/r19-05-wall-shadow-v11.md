# Wall shadow v11: remove the lower wall’s double darkness

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r19-04-canopy-v2-ghost-leaf.md) · [Next change](r19-07-loading-screen-plan.md)

Cover the old painted cast beneath the bottom-left wall with clean receiving floor before applying the same runtime shadow used by the top-right wall.

Status: review pending. Change date: 2026-11-28.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

Both walls already shared their shadow tint, stepped alpha palette and 86% modulation. Native shadow-disabled frames exposed the original baked cast in the lower forest perimeter. The runtime shadow was applied over that dark receiving ground, making the bottom-left wall appear darker.

The shared arena renderer now continues clean floor through an 18 px strip immediately below the four-cell bottom-left wall before drawing the runtime cast and original masonry/moss. The original rim and wall assets are preserved. The top-right shadow settings remain the reference. No artwork or image-generation prompts were created.

Native Godot 4.6.3 comparisons use the approved v10 camera, pose and 48 px tiles on a 744 by 764 frame. Clean, guide and shadows-disabled variants each change 3183 pixels, all within x=36–227, y=670–687. Every pixel outside that receiving strip, including the top-right wall and shadow, is identical. Equal 40 by 10 px unobstructed shadow samples reduce the top/bottom mean brightness gap from 11.16 to 2.79 on a 0–255 sRGB scale; different floor tiles retain natural variation.

All twelve Godot suites pass. The native motion capture also passes 12 rendered states, body coverage, held scales, 285 flowing neck pixels, 3121 protected master pixels and the board-fixed bulge checks. Native capture processes completed successfully and exited. The correction awaits visual review; Web and mobile were not checked.

## Verification

PASS: twelve Godot suites, native fixed-pose comparisons, twelve motion states and localized pixel/shade verification on macOS. Both native capture processes exited; the process-list check found no remaining Godot process. History build and scoped delivery gate pass. Visual approval and Web/mobile verification remain pending.

```sh
python3 tools/factory.py start wall-shadow-match --scope 'epsilon/presentation/arena_review_v4.gd' --scope 'epsilon/presentation/arena/arena_raster.gd' --scope 'epsilon/tests/test_arena_review_v4.gd' --scope 'epsilon/tests/capture_wall_shadow_match.gd' --scope 'epsilon/art/previews/round-17-arena/wall-shadow-v11/*' --scope 'epsilon/art/exports/engine-validation/wall-shadow-v11/*' --scope 'epsilon/art/source/round-17-arena/wall-shadow-v11/*' --scope 'epsilon/art/exports/arena-review-v4/walls/*v3*' --scope 'epsilon/art/exports/arena-review-v4/forest-rim-v3.png' --scope 'epsilon/art/manifest.json' --scope 'epsilon/ART-DIRECTION.md' --scope 'epsilon/PLAN.md' --scope 'epsilon/art/source/README.md'
SINAPS_CAPTURE_DIR=res://art/previews/round-17-arena/wall-shadow-v11/before epsilon/tools/godot.sh --path epsilon --script res://tests/capture_arena_review.gd --audio-driver Dummy -- --v4 --reference-pose
epsilon/tools/godot.sh --headless --path epsilon --script /tmp/sinaps-inspect-wall.gd
SINAPS_CAPTURE_DIR=res://art/previews/round-17-arena/wall-shadow-v11/after epsilon/tools/godot.sh --path epsilon --script res://tests/capture_arena_review.gd --audio-driver Dummy -- --v4 --reference-pose
SINAPS_CHECK_REPORT_DIR=epsilon/art/exports/engine-validation/wall-shadow-v11 epsilon/tools/check_godot.sh
SINAPS_CAPTURE_DIR=res://art/previews/round-17-arena/wall-shadow-v11/motion epsilon/tools/godot.sh --path epsilon --script res://tests/capture_arena_motion.gd --audio-driver Dummy
cd epsilon && swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/wall-shadow-v11/review.swift
cd epsilon && swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/wall-shadow-v11/diagnostic-before.swift
pgrep -fl Godot
python3 history/tools/history.py build
python3 tools/factory.py verify --session wall-shadow-match
```

## Images and artwork

### godot-pose-grid-v10.png

![godot-pose-grid-v10.png](../assets/25/25c6598c658be7f53e6d55a035c1e0383f41be18b77a0ad868c64b2418ab2f20.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/after/godot-pose-grid-v10.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/after/godot-pose-grid-v10.png)

### godot-pose-no-shadows-v10.png

![godot-pose-no-shadows-v10.png](../assets/9d/9d48d112507350969e3c6f1a088a3f6fb42a2c48a596e53e1c94ba7efd4af4f5.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/after/godot-pose-no-shadows-v10.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/after/godot-pose-no-shadows-v10.png)

### godot-pose-v10.png

![godot-pose-v10.png](../assets/ee/ee548a72e12a036072aceb43561296cb84974cf2e3f14680058cb11a7b1b6fe1.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/after/godot-pose-v10.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/after/godot-pose-v10.png)

### godot-pose-grid-v10.png

![godot-pose-grid-v10.png](../assets/f0/f0cb95fd15d6c7643b3faee0aed6178cf08c4f64c57c3edf434fbdf59d72f9ac.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/before/godot-pose-grid-v10.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/before/godot-pose-grid-v10.png)

### godot-pose-no-shadows-v10.png

![godot-pose-no-shadows-v10.png](../assets/74/74b7defd06ba42efd0482544acf06f23059e280358caa50ce7456d0c81a4fa5f.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/before/godot-pose-no-shadows-v10.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/before/godot-pose-no-shadows-v10.png)

### godot-pose-v10.png

![godot-pose-v10.png](../assets/cf/cfd4c83671bb0f19d88a6ed799376aa07803e92d7d2a0e432e54c43eb678eec8.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/before/godot-pose-v10.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/before/godot-pose-v10.png)

### comparison-v11.png

![comparison-v11.png](../assets/b4/b4dc647115a212ea3515a124ee2a05ea419a9404d546343e4d2476d2341bbd30.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/comparison-v11.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/comparison-v11.png)

### diagnostic-before.png

![diagnostic-before.png](../assets/47/47631de72af60fc3b3e36774fbc1b1dbce3732fac0d395bb9715843d00828507.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/diagnostic-before.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/diagnostic-before.png)

### motion-complete-v7.png

![motion-complete-v7.png](../assets/cb/cb7d2c50deae829fc8cd061419eceb5e6c41a1a98f7d93dad74d861051514be3.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-complete-v7.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-complete-v7.png) · [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-stopped-early-v7.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-stopped-early-v7.png) · [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-stopped-late-v7.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-stopped-late-v7.png) · [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-travel-end-v7.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-travel-end-v7.png)

### motion-contact-v7.png

![motion-contact-v7.png](../assets/43/43a42e4420715c40ec29e281e37cfe1cc3e55d37665aaea8432776c6634acbac.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-contact-v7.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-contact-v7.png)

### motion-digestion-v7.png

![motion-digestion-v7.png](../assets/b7/b79f7d93a440096260c11529964d61425141708a0f917e9fc3e5892bcfce2ae3.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-digestion-v7.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-digestion-v7.png)

### motion-growth-early-v7.png

![motion-growth-early-v7.png](../assets/de/de030ff620fa0df1383bd3903cd909cd6ca57296fb928d746de04cfd84762302.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-growth-early-v7.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-growth-early-v7.png)

### motion-growth-late-v7.png

![motion-growth-late-v7.png](../assets/06/0637f16991b86443d8fff7aea8d058f50ba17a248f116e7313e44638f5314f6e.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-growth-late-v7.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-growth-late-v7.png)

### motion-resumed-v7.png

![motion-resumed-v7.png](../assets/78/78b96d979f4e3cb667adaee9a0196916081c776df4258d6f618102383f4e21e8.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-resumed-v7.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-resumed-v7.png)

### motion-start-guides-v7.png

![motion-start-guides-v7.png](../assets/da/da8c8d4c59e2112f5898d74eba2cd7323de92babd3a61bb57de4766814488d77.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-start-guides-v7.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-start-guides-v7.png)

### motion-start-v7.png

![motion-start-v7.png](../assets/44/4453615508744d038d97debaa66a706a0c75407b85dfad95281dc320d1b824de.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-start-v7.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-start-v7.png)

### motion-stopped-guides-v7.png

![motion-stopped-guides-v7.png](../assets/ee/eee46de6f0165b053b68826637f0d765d041100ad192d812e0ce76aeb70f6587.png)

Live source: [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-stopped-guides-v7.png](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-stopped-guides-v7.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/21/216a933b6294a6ec090d65483596e4a1a842757d643a57c3d1178c9f69b26703.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [PLAN.md](../assets/b1/b1a5be0deef0857811901acc99ac8f7b38ea14cfa1fe88c5fb624ac70b989e94.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [native-after.txt](../assets/d9/d9315e5bbc025871cb9ca9db4615a05ab2fd622db2cdc6ce543616eb5dd929a7.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/native-after.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/native-after.txt)
- [native-before.txt](../assets/1d/1d86a19020432a031af3cba42d50c033b32714cfe91e5575b993025439a7a783.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/native-before.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/native-before.txt)
- [native-mask-inspection.txt](../assets/d9/d9ea3ed78e71505cc97351fce03b0bda3729957f04af7306f5ff430ddd066b5b.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/native-mask-inspection.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/native-mask-inspection.txt)
- [native-motion.txt](../assets/f8/f8ced5c1e7772b6d37e058315c10a4fd7a211b05abab8c853400c7d44a9f5479.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/native-motion.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/native-motion.txt)
- [test_arena_motion_path.txt](../assets/e6/e6ab52e5f747b40ff0c8ff3903854a8e9b572fcbfd26ec410c9158e7425465e6.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_arena_motion_path.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/35/35ef0aa8edafdb8446ac92bea115d0391806bd6433037a2baad1684da422a279.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_arena_motion_review.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/e1/e1244f78bd10e3e90c2c621c3b66525c6d3e505fad63a4a81bf41a40ee374a5c.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_arena_review.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/5f/5f3816fb0aa33385e0b169ec68ff7863b1326d0c81e0125dc7151759123a0271.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_arena_review_v2.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/97/97daac8506cf1a2a8046fbc82af85ce33825331924cd4cac6317cf4a3874342f.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_arena_review_v3.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/b5/b539b3bb49dc9afcc5e07cccba04c548d4103f3ea763fc598b495a15cee49ddd.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_arena_review_v4.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/02/028d55e7763a6703cf7b173c3e218c3503980cfd04fd7e6a9116f5cdd92abe64.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_coordinated_head.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_coordinated_head.txt)
- [test_coordination.txt](../assets/8d/8d3dd6d966be93067fc8cbb60d1c1958c6210f7e32f24a4261fc92144eaa3efc.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_coordination.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_coordination.txt)
- [test_directional_review.txt](../assets/fd/fde2e1f1ceef9783ab1cfab6175950483231fd493af5ba283ad15328fe1c36f5.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_directional_review.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_directional_review.txt)
- [test_food_library.txt](../assets/26/267f57bb41c51a1dc514247e3c2726e527c89e184c707c0d1d26764011f0df25.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_food_library.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_food_library.txt)
- [test_reference_scene.txt](../assets/56/563d13e43414ce7e3759dab70a5bf96b289cc75edbdb33d8e117f63ecd73348c.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_reference_scene.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_reference_scene.txt)
- [test_sprite_lab.txt](../assets/8e/8efab53b7d6bcf2185e5dd4db440bd68c1e0e91d18cc6db1267d45909bd76c6f.txt) — [versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_sprite_lab.txt](../../versions/epsilon/art/exports/engine-validation/wall-shadow-v11/test_sprite_lab.txt)
- [manifest.json](../assets/0d/0d86c34dd41b50307b5fad3275c9d1f6dda71df1808ae140db93a62a168ee103.json) — [versions/epsilon/art/manifest.json](../../versions/epsilon/art/manifest.json)
- [README.md](../assets/c4/c4093f4c25af3026aa6fcdf5697a99a0ffd4764977911038badd3d5564e5a1bb.md.txt) — [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/README.md](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/README.md)
- [motion-bulge-checks-v7.json](../assets/a4/a44175de49776af8b22297ad06b1ae5b885b1327ab1e9cb60f55716967d6640f.json) — [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-bulge-checks-v7.json](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-bulge-checks-v7.json)
- [motion-neck-checks-v7.json](../assets/8a/8abe5a10eee7dd0d0364da6214795af2d80ac7c514ad60d400909b76ccf8909a.json) — [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-neck-checks-v7.json](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/motion/motion-neck-checks-v7.json)
- [pixel-checks-v11.json](../assets/ed/edefabc03b51c2c8bef21c1f9124fa7a9b96805ef687cdea791c7500a2e7d075.json) — [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/pixel-checks-v11.json](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/pixel-checks-v11.json)
- [README.md](../assets/09/0901322dc9c9578cdaf981049a00c54d154903cb56727681d5cf5d64ebe12c44.md.txt) — [versions/epsilon/art/source/README.md](../../versions/epsilon/art/source/README.md)
- [diagnostic-before.swift](../assets/e8/e8ee9d393061800a77ab0935baca73da053890bff7d256ac4a4ee6f6f8fe4130.swift) — [versions/epsilon/art/source/round-17-arena/wall-shadow-v11/diagnostic-before.swift](../../versions/epsilon/art/source/round-17-arena/wall-shadow-v11/diagnostic-before.swift)
- [inspect-masks.gd](../assets/89/89532c2768c70e1e1d5534afa6e575261a9e5a5e46774692098fec25a73bcfca.gd) — [versions/epsilon/art/source/round-17-arena/wall-shadow-v11/inspect-masks.gd](../../versions/epsilon/art/source/round-17-arena/wall-shadow-v11/inspect-masks.gd)
- [review.swift](../assets/6d/6d2e6a00a29e381520ded80fea8e9f737a72ccdd422c65f9d098c48e70c3f0d8.swift) — [versions/epsilon/art/source/round-17-arena/wall-shadow-v11/review.swift](../../versions/epsilon/art/source/round-17-arena/wall-shadow-v11/review.swift)
- [arena_review_v4.gd](../assets/48/4831fc5b173538f76cdc04faa2a245094a842055b74e121428fa6e3fe243def1.gd) — [versions/epsilon/presentation/arena_review_v4.gd](../../versions/epsilon/presentation/arena_review_v4.gd)

## Related documentation

- [Native wall comparison and checks](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/README.md)

## Archive record

48 source files, 45 distinct file contents. [Entry metadata](../entries/r19-05-wall-shadow-v11.json) · [Snapshot hashes and provenance](../index.json)
