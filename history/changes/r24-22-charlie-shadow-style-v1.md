# Charlie shadows share the map intensity and pixel treatment

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-21-charlie-grounded-tail-review-notes.md) · [Next change](r24-22-charlie-soft-tail-tip-v1.md)

Restore dense grounded contact and the environment’s stepped plum 3×3 shadow palette; make shadow consistency mandatory art acceptance.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

The user identified Charlie’s reworked shadow as much lighter than other objects and requested equal importance for shadow consistency in documentation. The previous 0.32 contact/0.23 cast with native fine pixels is superseded.

The moving shadow imports ArenaRaster’s tint #160f22, 3px block size and opacity palette [0,.16,.30,.46,.65,.82]. Body contact uses .82 and cast .65 before the same 3×3 coverage/strongest blend (24% strongest) and midpoint quantization as the environment. Existing wall 86% scaling and food/canopy recipes are preserved; matching treatment does not require identical silhouettes or opacity at every pixel.

The unified head/body mask, single final opacity pass, actual ground anchoring including tail offset once, world-south height cast and continuous yaw footprint remain. No source artwork, movement or game rules are changed by this task. Art direction and plan elevate intensity, tint, clustering and stepped falloff to mandatory art acceptance equal to anatomy and artwork. The deferred continuous cream jaw/belly defect remains open.

Final component v3 passes 76,519 checks across 384 poses. Native style-v3 checks 32 headings, shared alpha palette membership and exact 3×3 blocks at every sampled pixel, 81,774 nonzero samples with maximum209/255, authored-face independence, unchanged shadow-off actor/map, exact pause/toggle and stable runtime hashes. All18 required suites pass. 265 protected source artwork/head/environment files match the factory baseline.

Both turn senses are retained as 192 PNG frames, CRC/byte-verified in a ZIP and an eight-second768×38424fpsH264comparison. Native scale is above, 3×detail below; previous lighter shadow left/current shared-map shadow right, same current actor. Native v1 also passed and its192frames remain. Parallel tail/outline work is preserved; latest native source hashes match the final shared runtime.

Initial unsupported uniform-array default caused shader compilation failure despite passing geometry assertions; trial source/log/status are explicitly invalid engine evidence. Uniform array initialized from ArenaRaster fixes compilation. Intermediate native v2 refused to overwrite an older temporary frame directory; static checks passed but its motion report failed. Final style-v3 uses a unique directory and passes.

Native macOS Godot4.6.3Compatibility/AppleM1Pro verified; main Epsilon map refreshed cleanly. Artistic approval and browser/phone rendering remain separate. No commit, push, deployment or external messages.

The shared documentation gate found four links to the parallel soft-tail review whose README had not yet been created. Added a minimal navigation page pointing to its existing captures/reports, explicitly leaving tail verification and approval to that separate delivery; no tail source or evidence was changed.

## Verification

PASS component v3:76519 checks/384poses; native style-v3:32headings/81774nonzeroalpha samples/max209of255/sharedpalette/exact3x3blocks/pause/toggle/source stability.18requiredsuites pass.265protectedstates unchanged.384 native PNGs archived across two valid passes; final8secondH264dimensions/duration/decodedproof verified. Native Mac only; artistic and browser/phone acceptance remain open.

```sh
python3 tools/factory.py start charlie-shadow-style-v1 --scope (shadow code, tests, media, art direction, plan, new entry)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_map_shadow.gd -- --revision=v3
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_shadow_style.gd -- --revision=style-v3
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1 epsilon/tools/check_godot.sh
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-map-shadow-style-v3 epsilon/art/previews/round-54-charlie-shadow-style/shadow-style-v3.mp4 24
Python zip CRC and byte comparison for native frame archives; SHA256 protected source and final runtime checks
epsilon/Launch-arena.command; clean native startup log inspected
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-shadow-style-v1
```

## Videos

### shadow-style-v1.mp4

<video controls preload="metadata" src="../assets/91/91b5e893fc98e38c2c5e8b0ac0dab4b764eab5c71edfc5543c92a0d6d91005bd.mp4" poster="../assets/ea/eae32f7fd3113dc67b014d432ea29b42735620c778d4f28283fe141108471087.png"></video>

[Open video](../assets/91/91b5e893fc98e38c2c5e8b0ac0dab4b764eab5c71edfc5543c92a0d6d91005bd.mp4)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/shadow-style-v1.mp4](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/shadow-style-v1.mp4)

### shadow-style-v3.mp4

<video controls preload="metadata" src="../assets/a9/a9f83cd7645dc2410d4b8bd1b05b4b106f7b6b90521226518e03cce8d25571e9.mp4" poster="../assets/c8/c8cbd65e868193c1e62f22f6d8bcef0b6272eb1e789d1f9f5b5d66adc980ba77.png"></video>

[Open video](../assets/a9/a9f83cd7645dc2410d4b8bd1b05b4b106f7b6b90521226518e03cce8d25571e9.mp4)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/shadow-style-v3.mp4](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/shadow-style-v3.mp4)

## Images and artwork

### review-angle--45-4x-style-v3.png

![review-angle--45-4x-style-v3.png](../assets/f2/f2fdc2f21028c631d8218890002587bfdfcb4581737d2389c75a76da16bca081.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle--45-4x-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle--45-4x-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle--45-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle--45-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle--45-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle--45-4x-v2.png)

### review-angle--90-4x-style-v3.png

![review-angle--90-4x-style-v3.png](../assets/87/87f03c87dee8bf532dbecc40cff84b8ad6ac9fc032de8e4809c0db274c1f5111.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle--90-4x-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle--90-4x-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle--90-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle--90-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle--90-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle--90-4x-v2.png)

### review-angle-180-4x-style-v3.png

![review-angle-180-4x-style-v3.png](../assets/44/44bddde1cd2fa980d4b09767ab26ed1e71cc2f21f12343d59a5c35cafbad788f.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-180-4x-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-180-4x-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-180-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-180-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-180-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-180-4x-v2.png)

### review-angle-45-4x-style-v3.png

![review-angle-45-4x-style-v3.png](../assets/fd/fd1388c677af729c75dc505600afb7ad224b95fbb28250f60010775c86f163a2.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-45-4x-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-45-4x-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-45-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-45-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-45-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-45-4x-v2.png)

### review-angle-90-4x-style-v3.png

![review-angle-90-4x-style-v3.png](../assets/7c/7cf4fbb8b9f47a352b2f7b298d234aa0d4554379d77d61b0fa02e11780c570b8.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-90-4x-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-90-4x-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-90-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-90-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-90-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-angle-90-4x-v2.png)

### review-east-before-after-4x-style-v3.png

![review-east-before-after-4x-style-v3.png](../assets/45/4597c184d37c278da4d4c89e42647cc1a6b212f0f8c76d8b0d57e4153797021c.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-east-before-after-4x-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-east-before-after-4x-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-east-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-east-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-east-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-east-before-after-4x-v2.png)

### review-length-1-4x-style-v3.png

![review-length-1-4x-style-v3.png](../assets/6d/6de6f1244307b2f1bdae2d516228635418807000e1386530a51923594dc35db8.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-1-4x-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-1-4x-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-1-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-1-4x-v2.png)

### review-length-1-4x-v1.png

![review-length-1-4x-v1.png](../assets/d6/d634ea5f74567c035243d306e3aa0a0df2b5d48c991192471f96a0d460a22445.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-1-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-1-4x-v1.png)

### review-length-10-4x-style-v3.png

![review-length-10-4x-style-v3.png](../assets/32/320bf1f0c62d9c01a5fbb676701339d5a38ea3d77eaf3ebc0c258c73754e5195.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-10-4x-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-10-4x-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-10-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-10-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-10-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-10-4x-v2.png)

### review-length-2-4x-style-v3.png

![review-length-2-4x-style-v3.png](../assets/cb/cb6cdbea721ea3a2c80691a9fb3dfb552c91d59cea54905a826d16901c2b5426.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-2-4x-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-2-4x-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-2-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-2-4x-v2.png)

### review-length-2-4x-v1.png

![review-length-2-4x-v1.png](../assets/fa/fa3f81b2a7c6e83cc6a9faa0fb9d2a22558a71ee98500d09c4f1244c556dd462.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-2-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-length-2-4x-v1.png)

### review-lift-0-4x-style-v3.png

![review-lift-0-4x-style-v3.png](../assets/21/21312f1ec927cf0579aa4fb767a4ea7610ac80f77455ed1bdbb0b97645bdc749.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-lift-0-4x-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-lift-0-4x-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-lift-0-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-lift-0-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-lift-0-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-lift-0-4x-v2.png)

### review-lift-12-4x-style-v3.png

![review-lift-12-4x-style-v3.png](../assets/b8/b8f964b1750fb845b4b35c937c3ed2ac9d1afe12b15a2e582a28818630910821.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-lift-12-4x-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-lift-12-4x-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-lift-12-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-lift-12-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-lift-12-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-lift-12-4x-v2.png)

### review-map-after-style-v3.png

![review-map-after-style-v3.png](../assets/d8/d8e460902ea2de23f1851eba49522e1e240f694a3089b8deac0bf51aa2f25f25.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-map-after-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-map-after-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-map-after-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-map-after-v2.png)

### review-map-after-v1.png

![review-map-after-v1.png](../assets/4a/4a7dc88a549536e2baffd41188e5627c7598b27d9ffe22f5993e54268f5a6f9e.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-map-after-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-map-after-v1.png)

### review-map-before-style-v3.png

![review-map-before-style-v3.png](../assets/9e/9edf1f2bea12f4d3de33442831f22b6d631475321b31bc7c307f6f7907d704e6.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-map-before-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-map-before-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-map-before-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-map-before-v2.png)

### review-map-before-v1.png

![review-map-before-v1.png](../assets/23/23e70aea1a3aaff7492f2751b4182bd28827689c5009d5aba2cb4244fec8a251.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-map-before-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-map-before-v1.png)

### review-turn-left-4x-style-v3.png

![review-turn-left-4x-style-v3.png](../assets/39/390e39f81bf7ee0d6293e8c0672040e5fd55ae27ae3cc1d9e04a770a9df3e571.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-turn-left-4x-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-turn-left-4x-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-turn-left-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-turn-left-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-turn-left-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-turn-left-4x-v2.png)

### review-turn-right-4x-style-v3.png

![review-turn-right-4x-style-v3.png](../assets/73/73c44717296cd29efc4ff632207cfefc87a13dc4a66b1aa2ec9b7ba010935c4b.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-turn-right-4x-style-v3.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-turn-right-4x-style-v3.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-turn-right-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-turn-right-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-turn-right-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-turn-right-4x-v2.png)

### shadow-style-v1.proof.png

![shadow-style-v1.proof.png](../assets/ea/eae32f7fd3113dc67b014d432ea29b42735620c778d4f28283fe141108471087.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/shadow-style-v1.proof.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/shadow-style-v1.proof.png)

### shadow-style-v3.proof.png

![shadow-style-v3.proof.png](../assets/c8/c8cbd65e868193c1e62f22f6d8bcef0b6272eb1e789d1f9f5b5d66adc980ba77.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-shadow-style/shadow-style-v3.proof.png](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/shadow-style-v3.proof.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/48/48dda2a2770044bfc34cd62aaaf8550568d38c14037631c2632828c432b84bdd.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [PLAN.md](../assets/51/51d3cfa4aaa50acef42820a0dcd675d64a7fdb680fa2bd6a768e440e85b869d8.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/c5/c5561698678feab1723858744ef0bd2a55984240d702e1234614c961323abf99.md.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/README.md](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/README.md)
- [baseline-map_shadow.gd](../assets/c6/c6f86f5569e67700d5466f846b0cba5593b49669b41a07d43dd9d3fcb6c490e1.gd) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/baseline-map_shadow.gd](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/baseline-map_shadow.gd)
- [baseline-map_shadow.gdshader](../assets/c7/c70be8ca5253d6aba7acbf210246781d0bef08ca38592c1d9f99bda9056c521a.gdshader) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/baseline-map_shadow.gdshader](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/baseline-map_shadow.gdshader)
- [component-v2.txt](../assets/51/519e0d78908af34b48a48c44dac2eb688b3cd753eafaedf0b8a1f897b4d46420.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/component-v2.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/component-v2.txt) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/component-v3.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/component-v3.txt)
- [context-v2-head_led_rig.gd](../assets/aa/aa81011f38cbf988037939d21007c2b36c9d9246a91333d9f2a39919e78f90c1.gd) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/context-v2-head_led_rig.gd](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/context-v2-head_led_rig.gd) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/post-capture-v1-head_led_rig.gd](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/post-capture-v1-head_led_rig.gd)
- [context-v2-head_led_tail_profile.gd](../assets/7e/7eb49f2abb22d8e595f3447bdd35d1a3899ebd9ce1851f2947a566af53dbbf0e.gd) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/context-v2-head_led_tail_profile.gd](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/context-v2-head_led_tail_profile.gd) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/post-capture-v1-head_led_tail_profile.gd](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/post-capture-v1-head_led_tail_profile.gd)
- [test_arena_motion_path.txt](../assets/e9/e946fb80bc7f92e403eb0f8a656c548df1f5c8be3e26d3323b5594f4837f7ead.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/d3/d3e926072f994fd91cc128546bc35b624488ded3f38bab56fae295f1d9febc97.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/52/52c6cb7b9850cb2ef9e8bd04b0f7cadbf3f04a73e2a4a16a53da0e8a07a794b7.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/25/25aec5075cd865559cd54a338427458e79c0609846c8ba2924c67b46c89b14a7.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/12/122fb7bb39b180ef4cedef3761c92e8f2ffa1d89bc4a3fbd129032399a19c9c6.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/ee/ee05da1847e72bb93a8c7f4153bc7c12d87a19781f8e7b95b7540373262e60de.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/46/460419ffe0e51d1f21785598e0fc67c4528c61b1996c348d6b4c945344419d9e.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/98/9877fcbd5a9a13be32cf70bfe917c4898ff29006ecb0ddddc1f4b2aaba4fde36.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/9e/9ee6774a426f78ff4cb85dfeebbc4e6ca6ced516927ba0a20bfed5fd54a6f9ed.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/a1/a10a1ffdde3cf471fc3e687fc57759b156e842980cdd6ea94f5520629526f702.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/17/1767c601802286ac3772202c4e87728232fa2175f88935cb7e5196c391b2fe2a.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/ee/eec27e383e4e050bc427d0d95b232836270e28d84bf0f856e97fd8891a09c2c7.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/8e/8e3bd039b1f073703be735c634be569a395a0375215d4c0966b24a5a7faeaf4e.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/0c/0ce5c40ed69a0ff1ce72a68bce52796744f873958240a8361ff59a2c239b0a9c.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/75/7512e02a60c1d9d850cce5014e2074a2d09316259f7f5fadbd8a8e7f29bdc953.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/31/31be5f1ca701ad4ca2b35e14691b148d2a03d92dba9ae1bf0ed3da30a5e34d6d.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/e5/e5eeb1992a9ae0a8e36002e10e25675b04ea28219b2753cdd9afaeb6396ea902.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/71/71036e10b2ecce56fba61d19615a036eb8417f1172c4a1a25cba48ae869a3774.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/engine-checks-v1/test_web_review.txt)
- [frame-archive-v1.json](../assets/db/dbbbbf3bbc479c5b7ee8a7cecc1ad7337da4d62e2dab92853f882fb487f6ce4b.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/frame-archive-v1.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/frame-archive-v1.json)
- [frame-archive-v3.json](../assets/41/413d773b4099a559dc2b8f3930bf4a5786281bafe68a14ce9b0e8a5cbfffbdd4.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/frame-archive-v3.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/frame-archive-v3.json)
- [native-frames-v1.zip](../assets/5b/5bed06c2fded13d4516d75cb211f9f6c57871037599a7725439b0fee8c510521.zip) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/native-frames-v1.zip](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/native-frames-v1.zip)
- [native-frames-v3.zip](../assets/fc/fc64321ca4e99b6b78b5aed745acbfc567dae173255d8059217e49142589f51e.zip) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/native-frames-v3.zip](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/native-frames-v3.zip)
- [native-style-v3.txt](../assets/aa/aa3e441a4804f4faa096d74b164107b267126f456361c241f5ed0391bbd317d8.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/native-style-v3.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/native-style-v3.txt) · [versions/epsilon/art/previews/round-54-charlie-shadow-style/native-v1.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/native-v1.txt)
- [preservation-v1.json](../assets/ae/aef59e6039efd5d9b2c4a097ef88211e1a9a24df68c52d262c16fce54b03959b.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/preservation-v1.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/preservation-v1.json)
- [review-checks-v1.json](../assets/aa/aa55d62bf56b1dac0abd771ba1591e85acfc5f357085c6959eddf3156219e929.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-checks-v1.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-checks-v1.json)
- [review-checks-v2.json](../assets/42/421ca510454013f846da5c3f721d64e2af429be2f26ed46fb7030c463ea15a92.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-checks-v2.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-checks-v2.json)
- [review-checks-v3.json](../assets/d0/d0b12543cd5ceed2a85022fda64ddf92720fe02e7ab25799dbf3e979c993132f.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-checks-v3.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-checks-v3.json)
- [review-native-style-v3.json](../assets/34/342c1e698eaa41914711930c517778482d5ede15916d3eb1b5c38ffa480dc3d0.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-native-style-v3.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-native-style-v3.json)
- [review-native-v1.json](../assets/bc/bccaa11a572c8b45365c84441e2a2a92884e90666b2de784a42ae4450fb167df.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-native-v1.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-native-v1.json)
- [review-native-v2.json](../assets/5d/5d0f2d946d96c9fcec425bfb1dd03211631167a57728625045de9dcae843f649.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-native-v2.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-native-v2.json)
- [shadow-style-v1.json](../assets/af/afbd739b18648a718877a89202040667043d0e9e6b34758678f374f190b85830.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/shadow-style-v1.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/shadow-style-v1.json)
- [shadow-style-v3.json](../assets/b6/b69ac9f36ec126c6451b3c7c71e0ced908f2357c45a541aabe21101234752493.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/shadow-style-v3.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/shadow-style-v3.json)
- [source-update-v1.json](../assets/cd/cd88f7d2cd451e7ef34ad34e23fcb914628e73eb2b4a9d5d163967a6831ec1f6.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/source-update-v1.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/source-update-v1.json)
- [trial1-array-default.gdshader](../assets/e4/e4716550e2fdeaee0f57cf2ede0a025d12bec3e16ce515b80b1b670c693a058c.gdshader) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/trial1-array-default.gdshader](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/trial1-array-default.gdshader)
- [trial1-compiler.txt](../assets/b9/b9c0290ed509fd9a26c2714c0ca02b159988fd2d68e2b7c6d8ca140fe1f8b06e.txt) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/trial1-compiler.txt](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/trial1-compiler.txt)
- [trial1-status.json](../assets/f0/f08b50bda80980ef4242e62fc775a7af26a97083038d17a0d581a9a5bf662ab9.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/trial1-status.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/trial1-status.json)
- [trial2-capture-directory.json](../assets/d1/d15c930e46843254ead7e7093c44f9118b8c344a12b64a8f6c7319eb12b878ca.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/trial2-capture-directory.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/trial2-capture-directory.json)
- [map_shadow.gd](../assets/ec/ece4149de72001e416abd89c8db602c019a9f8d60625a2925e6674e17606b6bb.gd) — [versions/epsilon/presentation/charlie2d/map_shadow.gd](../../versions/epsilon/presentation/charlie2d/map_shadow.gd)
- [map_shadow.gdshader](../assets/b0/b093ab81261b805da2094da9c6c941d9d8f7ee9d42855c84f9c7661b5d806bff.gdshader) — [versions/epsilon/presentation/charlie2d/map_shadow.gdshader](../../versions/epsilon/presentation/charlie2d/map_shadow.gdshader)
- [capture_shadow_style.gd](../assets/df/df812691ee74cf3950bbe30b8c7210c28b23fa092fe925fa18586bee941333b9.gd) — [versions/epsilon/tests/capture_shadow_style.gd](../../versions/epsilon/tests/capture_shadow_style.gd)
- [test_map_shadow.gd](../assets/ee/ee4e2710ec88533c86991bb4b1727f9eb5f98d2345da1657aa47bf70fedaa7bf.gd) — [versions/epsilon/tests/test_map_shadow.gd](../../versions/epsilon/tests/test_map_shadow.gd)

## Related documentation

- [Final map shadow comparison](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/shadow-style-v3.mp4)
- [Native whole-map appearance](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-map-after-style-v3.png)
- [Mandatory contract and evidence](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/README.md)

## Archive record

102 source files, 72 distinct file contents. [Entry metadata](../entries/r24-22-charlie-shadow-style-v1.json) · [Snapshot hashes and provenance](../index.json)
