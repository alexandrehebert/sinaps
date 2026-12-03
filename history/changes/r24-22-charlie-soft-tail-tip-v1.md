# Charlie tail gets a shorter rounded finish

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-22-charlie-shadow-style-v1.md) · [Next change](r24-22-charlie-shadow-style-navigation.md)

Trim the last few rendered pixels and round the tip, removing the prolonged pale filament while keeping the endpoint on the floor.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre said the previous point still looked inorganic and requested a shorter, softer or slightly rounded end like the original artwork. The new visible tip is trimmed by min(6 px, taper_length*0.08), smoothly adapting to short bodies. A small rounded cap rejoins the old taper at twice that trim distance. The endpoint stays on the floor, and logical occupied length, ground head path and growth rules remain unchanged. No bitmap artwork was generated or repainted.

The local silhouette interpolates squared radius with a cubic Hermite curve, then takes its square root. This produces a round opening, matching the old width and derivative at the cap join. A separate finite-slope seating curve preserves the floor endpoint without folding the first face; its rounded underside differs from the floor reference by less than 1 native px. A local smoothstep re-anchors the organic envelope at the newly visible endpoint. The previous taper and paint phase are exact beyond the join, and the existing map footprint automatically follows these sections.

Initial v1/v2 cap seating produced three reversed first triangles on tight one-cell bends; v1 also exposed an organic endpoint offset. Their exact trial sources, reports and native captures are retained. V3 corrects seating and passes the full matrix, but its global ribbon resampling changed rear-skull coverage. Final v6 samples only the cap and preserves the original body/neck lattice elsewhere. A native matched East comparison using identical current paint verifies byte-exact head/neck pixels and equal section centers/widths beyond the cap. This fixture does not certify every-angle pixel equality. The v5 pair and initial v4 capture-script parse error/source are retained separately.

Final v6 passes 12,091,441 assertions across 7,566 poses and 3,062,874 triangles, with zero reversed/degenerate faces and 0 px ground-path/head-attachment error. Coverage includes 12 routes, five lengths, all eight ordered cardinal turns, 0/6/12 px lift, organic-on/off tight bends, pause and seek. Cap math passes 637,908 checks across 901 fractional lengths, with monotonic radius, unchanged taper beyond the join, join derivative error below 0.0000022, first-pixel half-width at least 0.9547 px and maximum underside rounding 0.9944 px. Integrated map regression passes 226,887 checks / 495 poses / 204,435 triangles. All 18 required Godot suites pass without error markers.

Native macOS Godot 4.6.3 Compatibility / Apple M1 Pro captures cover 61 isolated states, the approved map at 48 px grid scale, guides, short bends, headings and exact paused pixels. All before/intermediate/final versions are retained. The final matched pair isolates tail geometry from concurrent outline work; the earlier original-art/map comparison is identified as a different-pose reference and sequential captures. Independent read-only review found no blocker. All 70 protected original-art/head/path/height states match the starting baseline. The first all-source preservation report also detected the separate outline task changing the unowned body shader; that evidence and the classified preservation report remain, and the final paired comparison uses the same current shader in both rows.

The plan and visual/coordination guides describe the shorter rounded tip and local sampling. Existing independent outline/shadow changes and older immutable snapshots are preserved. Artistic approval, exact original painted-tip extraction, the separately deferred cream jaw/belly surface, gameplay steering/feeding/collisions and Web/phone acceptance remain open. No commit, push, deployment or external message was performed.

## Verification

PASS runtime: all 18 required Godot suites; full matrix 12,091,441 checks / 7,566 poses / 3,062,874 triangles with zero folds/degenerates and exact ground/head attachment; cap math 637,908 checks; map regression 226,887 checks / 495 poses / 204,435 triangles; 61 native states with exact pause; matched East head/neck pixels and body sections unchanged outside cap; 70 protected art/source hashes; independent review. Failed trials retained separately. Native macOS verification only; artistic, gameplay and Web/phone acceptance remain open. History build and scoped factory gate validate final delivery.

```sh
python3 tools/factory.py start charlie-soft-tail-tip-v1 --scope 'epsilon/presentation/charlie2d/head_led_tail_profile.gd' --scope 'epsilon/presentation/charlie2d/head_led_rig.gd' --scope 'epsilon/tests/*soft_tail*' --scope 'epsilon/art/previews/round-54-charlie-soft-tail/**' --scope 'epsilon/README.md' --scope 'epsilon/PLAN.md' --scope 'epsilon/ART-DIRECTION.md' --scope 'epsilon/COORDINATION.md' --scope 'history/entries/r24-22-charlie-soft-tail-tip-v1.json'
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_soft_tail.gd -- --revision=before-v1 (also after-v1, after-v2, after-v3 and final after-v6)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_soft_tail.gd -- --revision=v1 (failed first-triangle/organic-endpoint trial; v2 still failed 3 triangles)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_soft_tail.gd -- --revision=v3 (passed; global sampling later refined)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_soft_tail.gd -- --revision=v6
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6 epsilon/tools/check_godot.sh (earlier v2/v3 suite reports retained)
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-54-charlie-soft-tail/check-cap.gd (v2 and expanded v3 math reports retained)
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-54-charlie-soft-tail/map-integration-check.gd -- --revision=map-v6 (also preceding map-v3)
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-54-charlie-soft-tail/assemble-comparison.gd (earlier v1 and revised v3 layouts)
epsilon/tools/godot.sh --path epsilon --script res://art/previews/round-54-charlie-soft-tail/capture-matched-pair.gd (v4 parse failure retained; v5 intermediate and final v6 exact head/neck/body comparison)
Python SHA256 comparison against original .factory/work/charlie-soft-tail-tip-v1.json: 70 protected art/head/path/height states unchanged; concurrent unowned skin shader change classified separately
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-soft-tail-tip-v1
```

## Images and artwork

### a-twilight-v1.png

![a-twilight-v1.png](../assets/13/13ea6033583156e4d2b97cab6efbfc752c7ca1fb31840b5f005def7e02923fc1.png)

Live source: [versions/epsilon/art/previews/round-01/a-twilight-v1.png](../../versions/epsilon/art/previews/round-01/a-twilight-v1.png)

### east-detail-4x-after-v1.png

![east-detail-4x-after-v1.png](../assets/e1/e14cdb9e2464768ff70e7f51e26424c35e9b63b8680936a78d5d82f5bb667b3f.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/east-detail-4x-after-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/east-detail-4x-after-v1.png) · [versions/epsilon/art/previews/round-54-charlie-soft-tail/east-detail-4x-after-v2.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/east-detail-4x-after-v2.png)

### east-detail-4x-after-v3.png

![east-detail-4x-after-v3.png](../assets/30/309425e828f7b0394e2c7a6f9f5dd73d52a6ae8ede722c039aa2da67e94da2dd.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/east-detail-4x-after-v3.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/east-detail-4x-after-v3.png)

### east-detail-4x-after-v6.png

![east-detail-4x-after-v6.png](../assets/b1/b10367cd509d985b4189a2537547d362ca438586bfa15ebadcd6a2d74d7d9231.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/east-detail-4x-after-v6.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/east-detail-4x-after-v6.png)

### east-detail-4x-before-v1.png

![east-detail-4x-before-v1.png](../assets/bb/bbc30f30c22943cb6ff81d6af4bf9c9e03624a93cd5789d274e4d47218039008.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/east-detail-4x-before-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/east-detail-4x-before-v1.png)

### lengths-after-v1.png

![lengths-after-v1.png](../assets/63/6379a86a891f57390e50c69215681aa74bb57444c409174db3a56abc4e82b590.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/lengths-after-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/lengths-after-v1.png) · [versions/epsilon/art/previews/round-54-charlie-soft-tail/lengths-after-v2.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/lengths-after-v2.png)

### lengths-after-v3.png

![lengths-after-v3.png](../assets/87/879a28407f0dbfab20a02de311daa820f1d537f7d406bbbcbeb0cd89c73b7872.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/lengths-after-v3.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/lengths-after-v3.png)

### lengths-after-v6.png

![lengths-after-v6.png](../assets/40/40ef626f79c727c90ff9f23b77ce85eff005a86d0f54910ece59ab2a4291ca9f.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/lengths-after-v6.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/lengths-after-v6.png)

### lengths-before-v1.png

![lengths-before-v1.png](../assets/04/043b4ec2bedab56c58343b15253d85f3c28ed014df8579b6393b75b3eeaf3fbe.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/lengths-before-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/lengths-before-v1.png)

### map-clean-after-v1.png

![map-clean-after-v1.png](../assets/55/55ba63ed564858a375b5022e3bb44fb6edd1324a54885fdd802c8beed7612e30.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-clean-after-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-clean-after-v1.png)

### map-clean-after-v2.png

![map-clean-after-v2.png](../assets/23/23e70aea1a3aaff7492f2751b4182bd28827689c5009d5aba2cb4244fec8a251.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-clean-after-v2.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-clean-after-v2.png)

### map-clean-after-v3.png

![map-clean-after-v3.png](../assets/d8/d8e460902ea2de23f1851eba49522e1e240f694a3089b8deac0bf51aa2f25f25.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-clean-after-v3.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-clean-after-v3.png)

### map-clean-after-v6.png

![map-clean-after-v6.png](../assets/f3/f3880897798d41ed501923886d341db05036c23e87d82a091d1b99580b6a62f3.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-clean-after-v6.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-clean-after-v6.png)

### map-clean-before-v1.png

![map-clean-before-v1.png](../assets/e4/e4002e2e937b693ebb584d70fe28c4885d18d4bd2d081eb484293e983f7f4aae.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-clean-before-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-clean-before-v1.png)

### map-guides-after-v1.png

![map-guides-after-v1.png](../assets/ae/aef94e3cdbac70a3c8420a65b4fde67ddb2e2fe841b5c8a22662651b9e53e631.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-guides-after-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-guides-after-v1.png)

### map-guides-after-v2.png

![map-guides-after-v2.png](../assets/fc/fc481bedc811980f27a9375f390807e65deab7f5c661c3debd9a81fd7ea3cc6a.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-guides-after-v2.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-guides-after-v2.png)

### map-guides-after-v3.png

![map-guides-after-v3.png](../assets/ee/ee42d03086290834b79928bed6702a85fff8c44ea3285a47476837254a4f03f4.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-guides-after-v3.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-guides-after-v3.png)

### map-guides-after-v6.png

![map-guides-after-v6.png](../assets/b4/b4929397e458994aef6f5d7b9b2a381255c80c6f3acea0712f2a1491463d80b0.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-guides-after-v6.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-guides-after-v6.png)

### map-guides-before-v1.png

![map-guides-before-v1.png](../assets/0a/0a0c7ad591e8ba8cf4e62b10084fcc11b15b12e05c7eb7af49e0b0c5c2e6d609.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-guides-before-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-guides-before-v1.png)

### map-tail-4x-after-v1.png

![map-tail-4x-after-v1.png](../assets/93/9342dd21a7c90dbc2c85bf834b41fc28644516b778347d767d2329cb9da17676.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-tail-4x-after-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-tail-4x-after-v1.png)

### map-tail-4x-after-v2.png

![map-tail-4x-after-v2.png](../assets/5d/5d1f3b20e35f678cebb7f9db214429bd2d7f4316ce2f0e8475e76ad177942ac1.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-tail-4x-after-v2.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-tail-4x-after-v2.png)

### map-tail-4x-after-v3.png

![map-tail-4x-after-v3.png](../assets/fb/fbeadf57d10d6a076112ade9091633ee5e6e2ab0e5b26a962c5277718b6a07d1.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-tail-4x-after-v3.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-tail-4x-after-v3.png)

### map-tail-4x-after-v6.png

![map-tail-4x-after-v6.png](../assets/a9/a9a0f209de7c19eca46b91f02e1c11560f73acc9551ac853e02ce4993285000d.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-tail-4x-after-v6.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-tail-4x-after-v6.png)

### map-tail-4x-before-v1.png

![map-tail-4x-before-v1.png](../assets/60/602be716892f8c9f7b6dc1d8e8ad7506bdd8e2bf798182edb989b3bbd2df23bf.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-tail-4x-before-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-tail-4x-before-v1.png)

### matched-after-v5.png

![matched-after-v5.png](../assets/58/585ee39397d37643efd9ba79983d7bfc980516ce9c3c01de62148a1c173b16b9.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-after-v5.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-after-v5.png)

### matched-after-v6.png

![matched-after-v6.png](../assets/0a/0a5e3e423e8a8d629cc2bd21d9992b527cd3e42762b635b13e76a2ab32c56c0b.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-after-v6.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-after-v6.png)

### matched-before-after-v5.png

![matched-before-after-v5.png](../assets/b0/b0c4df8f82e6b65fc867dfa775e0ba87a9505611545962f7b4a60d0dbb224672.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-before-after-v5.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-before-after-v5.png)

### matched-before-after-v6.png

![matched-before-after-v6.png](../assets/9c/9c4825f23ee3d1494dccb1eba73dc8907cc4d2033af501102e53237a579e5f64.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-before-after-v6.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-before-after-v6.png)

### matched-before-v5.png

![matched-before-v5.png](../assets/3e/3ec7a53f3993ee03a6772063cc29e334f32dc8e620292a76f9d96a1ca0a89c4c.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-before-v5.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-before-v5.png) · [versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-before-v6.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-before-v6.png)

### reference-before-after-v1.png

![reference-before-after-v1.png](../assets/04/04d41e53be60e0a058fc99e87d473cdf284646be427acc6991220b8f135fd88f.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/reference-before-after-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/reference-before-after-v1.png)

### reference-before-after-v3.png

![reference-before-after-v3.png](../assets/11/11f6150f9cd9f495fc4f20821ecb889a9abd6ada9f2d2e7ae690d5821298f90a.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/reference-before-after-v3.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/reference-before-after-v3.png)

### tail-bends-after-v1.png

![tail-bends-after-v1.png](../assets/db/db2cacc8f3523971c37f43d2dff005b42da1712ad4460e885e3dad2d6c7e1bce.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-bends-after-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-bends-after-v1.png)

### tail-bends-after-v2.png

![tail-bends-after-v2.png](../assets/68/68eae1470560a014bd5236e0e5a4bc78acbe2dfeeb8779b83e51f89d033c7079.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-bends-after-v2.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-bends-after-v2.png)

### tail-bends-after-v3.png

![tail-bends-after-v3.png](../assets/7a/7a8cb68ba9b962470ab0e381ed86d57f0aeb82dd836dd191a166833ddeacf9ee.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-bends-after-v3.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-bends-after-v3.png)

### tail-bends-after-v6.png

![tail-bends-after-v6.png](../assets/ad/ad4fab3aa300ba61f503f89197530034d353652046a6160e092dbd908da675da.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-bends-after-v6.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-bends-after-v6.png)

### tail-bends-before-v1.png

![tail-bends-before-v1.png](../assets/d3/d34813c95c93136392e946f3e1211315ef4acd832c9fae7862a7d10d0e139480.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-bends-before-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-bends-before-v1.png)

### tail-headings-after-v1.png

![tail-headings-after-v1.png](../assets/22/22167473ff805ec3e1176ba141d409aee3d12ea3a1b2202a417bb1e2f77ed96d.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-headings-after-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-headings-after-v1.png) · [versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-headings-after-v2.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-headings-after-v2.png)

### tail-headings-after-v3.png

![tail-headings-after-v3.png](../assets/74/74aecedf8bb92f34d3e939ed1d3b4d498ee7095571bdcc5533dd254ad2d9bb8d.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-headings-after-v3.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-headings-after-v3.png)

### tail-headings-after-v6.png

![tail-headings-after-v6.png](../assets/70/704507adfabd5694dafaabbafaddd35fd5f85d07b7eb1d14cb80d74b52706f9c.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-headings-after-v6.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-headings-after-v6.png)

### tail-headings-before-v1.png

![tail-headings-before-v1.png](../assets/f2/f2f5e4cd0798e04e9e15b3d1433d9ade12e1fe04c1c2e6857db06bfcc46adaf7.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-headings-before-v1.png](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/tail-headings-before-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/48/48dda2a2770044bfc34cd62aaaf8550568d38c14037631c2632828c432b84bdd.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/25/25001785287779e92778fdbf1ddd2f41a950ffbb7d0645412f9c70a175b9c865.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/51/51d3cfa4aaa50acef42820a0dcd675d64a7fdb680fa2bd6a768e440e85b869d8.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/9c/9c9c3e7a4ab1ee23cb8d35e3ea6240ded15a2fb908e1db85c83ff55081723b23.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [README.md](../assets/2f/2f3f77d32149d01b3c4168545ec8acdd9b9326d9a4d31ad0d4a9f58750c286f6.md.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/README.md](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/README.md)
- [assemble-comparison.gd](../assets/9d/9d00e76f1e304bfc8e26d5eff6b5d88d2b21c88332bed8348b62bc7d4496bf99.gd) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/assemble-comparison.gd](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/assemble-comparison.gd)
- [cap-checks-v2.json](../assets/27/27033a4f3cf5c6a6dfdf844ea5918de942f16386723bb4fedbccf718d02b8e03.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/cap-checks-v2.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/cap-checks-v2.json)
- [cap-checks-v2.txt](../assets/d1/d1326709911bcb7db6aeb77090be85493285fdceaf1607acf5fbf46cb16781c9.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/cap-checks-v2.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/cap-checks-v2.txt)
- [cap-checks-v3.json](../assets/6f/6ff64ded6e8b6cd95c07598b65b77ff8e18c4071814257c06e42485065af5b0b.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/cap-checks-v3.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/cap-checks-v3.json)
- [cap-checks-v3.txt](../assets/04/04dc669c83d3a58a82762e37af05e8a7e42bbc30e33eae0c3464c38e90c17608.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/cap-checks-v3.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/cap-checks-v3.txt)
- [capture-matched-pair-trial-v4.gd.txt](../assets/09/09e99da38cacd7d0f904eed3603efa19b2895c4c41f304901be01fd1359131b2.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/capture-matched-pair-trial-v4.gd.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/capture-matched-pair-trial-v4.gd.txt)
- [capture-matched-pair-v5.gd.txt](../assets/a8/a8abfddd530c34200fbd52df4bbf82647dc192ced6d5922275794d508f54b65b.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/capture-matched-pair-v5.gd.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/capture-matched-pair-v5.gd.txt)
- [capture-matched-pair.gd](../assets/21/2182525160f52893d5e67d273d7a94dfbe51ce5b7ae2f2ea33ce884fcc481bb6.gd) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/capture-matched-pair.gd](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/capture-matched-pair.gd)
- [check-cap.gd](../assets/a2/a28ecb044dd04a34139a99e71df40844876787a8b42757b024fa9154a2706532.gd) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/check-cap.gd](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/check-cap.gd)
- [checks-v1.txt](../assets/e6/e6328410bd4fad2831e0e50d441d566017c4565b019ae680d827ba668c38f748.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/checks-v1.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/checks-v1.txt)
- [checks-v2.txt](../assets/5e/5eb5e4dd7e07b9e4a71487e2b0f8a11e24e91f02b95a117f4b32ca3bbbb918fb.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/checks-v2.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/checks-v2.txt)
- [checks-v3.txt](../assets/b5/b54e88393ed7709df876071a4861199ae9a0ae4c3ef2bb4d9b0088f84e3dfe6f.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/checks-v3.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/checks-v3.txt)
- [checks-v6.txt](../assets/ad/ad37b0b000d8840015fa76589c3002d146b9ca8e51b862af4495669b12dbf316.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/checks-v6.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/checks-v6.txt)
- [comparison-baseline-rig.gd](../assets/8f/8fd7b3ec596e0555270f514cd9115c29b8e638e73e2c2e3f92c264e31520f50c.gd) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/comparison-baseline-rig.gd](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/comparison-baseline-rig.gd)
- [comparison-baseline-tail.gd](../assets/a2/a27dfccbc94a32602fb3c2e1ea6cd39430caa937e11eaa844d01ad4662a8c008.gd) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/comparison-baseline-tail.gd](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/comparison-baseline-tail.gd)
- [comparison-v1.txt](../assets/a7/a77e3fd4e823ef5c7621f05000418e89deb2fe7f1279a2598686edf45923669c.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/comparison-v1.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/comparison-v1.txt)
- [comparison-v3.txt](../assets/29/29c576bae09f7e334534acd26e5f0cf28949c74681d2abb2223ce97d151c4f48.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/comparison-v3.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/comparison-v3.txt)
- [test_arena_motion_path.txt](../assets/b0/b0d5af14fdc170acf0276a91b2f9f84c14978f9a22719f905d9c6de328a63bd1.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/a0/a04bf5cb5283d47f772d8d5ca2afb81c75d6d7c27d8f7dd8f8e869e33fa7785b.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/6e/6e7f828f6e5eb954b4e9d12c5c9e90fd4cd9af3c3faae2852c84442131f4bd43.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_arena_review.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/7c/7c56cf8a7354a3fdf4c9a38dd023f27bb32b07a05acfe475ad816eb94dc16207.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/69/69fe5e5923501fce1cef3c6bfb252d4615529916602291b3e0609da3c8e95160.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/7b/7b17759a534e8353bc3d6a6bd474d01e9611f3c339f4bf9f5bde43e57c94f2af.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/6e/6e0c31d62c1515812475b6e5f8ff275becd3ab9521d7deed53c0dcaef1c9f89b.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_coordinated_head.txt)
- [test_coordination.txt](../assets/9b/9ba42fa5f46ed87f6941bec0da71adc004f01e0dd94015fca34e22d3359b98c7.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_coordination.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_coordination.txt)
- [test_directional_review.txt](../assets/ec/ecb090d94fae07ba61738290783ad5538ecddb2649ae4e8d79369d14e683532d.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_directional_review.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_directional_review.txt)
- [test_food_library.txt](../assets/09/09ed674b4716241159da624d89de961378672d092bef8dc620549c1ff465b3ce.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_food_library.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/e3/e30e04b2378fce92cad5f8e56e203a76c2a390a04ed8de0714a061ac053f3eb6.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/09/09cc4a50d346291ec371a4c7711274b8fed58b10c4f6c4fe11c9cc3d864bac6b.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_reference_scene.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/48/48ab543bd5a1cfbdccbe2a321775c3bf7039738517f3cfe6646627d30f332205.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/6a/6a9423b40ef2f73907b492e3cc01fa5c3deb603de96915b6c5a6ec51ab63a6e5.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/f1/f1692ce0f121c970d765d25ca46902816aa666013b73dffde0ad8cd45a1be6f1.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_snake_rig.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/62/62d9b48c3b9b1ab2af49d5558da6507cc2fc2aa95b4156ad2e571ccc1535831d.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/89/893714974c5e5c76ea6e7fbdc8837ff1c8fddea96fe5286c3ad32038260a13f6.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_sprite_lab.txt)
- [test_web_review.txt](../assets/27/27df9167a3ed0120c376faebe49ad970195d855a73ca9645e64c37bbdd80d0e1.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_web_review.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v2/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/ea/eade8a6dccad34e2a21a0ddf52a68e73c895ed539a05e1f14cb254afa6699949.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/dd/dd96066f1d03290e105a009145aef1621c6485b3ab4e53de6404fabbee5019f0.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/45/45d73e3b0068d9d03f4bfd06e1ea879efbc8a5039fc051d2ebb429e881a365e8.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_arena_review.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/42/424986caf0370a9aee661cd0d70f8845ae8c7b85f2ee207f394badf38f8203f4.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/c9/c9a5bf361367e0d48b72c4972fa29656978ff0e08d8d26959509c5e6ee12bf1b.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/99/99aae6765c51722e73b26ce4090909d202d780bc92a0e467cc4fc6d85b56c324.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/01/0108c13fd5b1284d1e6bb22a8be56b74d852f8ad5898d3b819a7740266438f28.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_coordinated_head.txt)
- [test_coordination.txt](../assets/86/862f5afb11bbe3071b3e0d1b411ca661fde5e0bce2b7217d87c4a1f439917dfc.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_coordination.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_coordination.txt)
- [test_directional_review.txt](../assets/1b/1beb7e8d4656bfd5f4b347ea04e21849036a9f5da521c774dc383c1486ee7379.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_directional_review.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_directional_review.txt)
- [test_food_library.txt](../assets/3b/3b4e61ede7a11dd0f8f2265bd74f89314cca6ecd03aac0e4692a20382cbc59bc.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_food_library.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/0d/0df4ff258113634a8483e2da39d1bb2c6eb7508bff644d50491583a8f5a11d70.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/1a/1ab0b643ea3ca5a6947bf7da3a8801a3abf597d6a8c205094f9e465ec0cf7e8e.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_reference_scene.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/37/37e389f1ebfcb3eee54b1eda9636e0c100c85f70b1afa0719b7fa646ce5a0a83.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/c3/c39b422ac8681074bfd1cd431c001248b1fbce15b9c7f3aef234b8a4e3470490.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/77/774187845b528e7ed50f73568be53b55e61da4e98285d6cd156a6557b975bcbd.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_snake_rig.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/8c/8cbcb6945b54d8f84999ae2ce8afb8bb7d655e20183f9de5e42784a25c0d67e5.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/30/30539d44c086e22fb0c7f0a681cff9b2c16e566bd23b66f85981c9f29487e5de.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_sprite_lab.txt)
- [test_web_review.txt](../assets/41/4114b50535eaee0487c46da055aef32c64f56f5e5ba21f779494bfe5021c50a4.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_web_review.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v3/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/28/28ef9309f1e6ca601327b63d448598c8f42580ebe51bedece5ced0e62085def6.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/d8/d8eb7133ca4a77579b0db7713850cf5f8acc6c6210c31297f2df1bfefd42880d.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/5a/5a613d7a1258a3299eb06676e763285fe2b8aa786ea97bd67017c2ebc320f85c.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_arena_review.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/05/0590bd51a34bfad4c4000a4a677f3c98c9cd8a7559922b6123da54b30f05e2df.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/3c/3c48dfb465ba9aa11b4d37b3b5a76552eabf49a414d9eded2dba9e4dde2706ca.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/f0/f07a26b521967ca714874deee1051e8136b60e6a6ad22193d600968e7d2417d0.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/f0/f01002d847ed94ad5a98dd3431087db50526293fb77f1997be3b0da3f45220c2.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_coordinated_head.txt)
- [test_coordination.txt](../assets/2e/2e470745e7a55c95335f66ace6b6982fe0d527bbbda1fb11928560eae343f150.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_coordination.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_coordination.txt)
- [test_directional_review.txt](../assets/35/35dfbbce79a325232720939b01c4f2d469fcd70ebd5f5b426e20d531895c8f9d.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_directional_review.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_directional_review.txt)
- [test_food_library.txt](../assets/14/142719cecddd8b27319fde1db76552fe6e7c98b3471316f2a8616022542a4d8d.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_food_library.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/96/963a80db21a95d376982e70e454a1fc5c612150b40e8608ce5c4313252112fad.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/12/128f83a2cbc3ec7582bfb60a133026e9197efa0a881403fefdaebe1562159abb.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_reference_scene.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/3d/3dcd301a1b39c647ed72ad248ea4e64f45e5a4b814cb3b45735380c5e089e472.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/f5/f5b57eda5bdb5844b137209873f166f239323a84d13afd17bfe5162acb411fc8.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/a5/a5d9fea88752c9b5a1b630ff7a13714a984b354ef81fe4ed32882e400c550132.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_snake_rig.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/d1/d17154065b1e4fefa366ad836394fc4b1dd6f211fe6bb5955a8796e222ea3d19.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/20/2060ef17faa409dd2065516809078d0d75dde64ab4f97428c5b4d29d9b1e8769.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_sprite_lab.txt)
- [test_web_review.txt](../assets/e7/e7b816b29230d2383eeea40b2de5e50485d6280f4cbfd3fca32a5fb4f806d98f.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_web_review.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/engine-checks-v6/test_web_review.txt)
- [independent-review-v6.txt](../assets/83/83d2de5cef9c13ba2c102e32c370852fc0175b580bbf446dfae3b2304a67042f.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/independent-review-v6.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/independent-review-v6.txt)
- [map-checks-v3.txt](../assets/42/423a0a98c86801e56653938cc767ab72977cb8616e4934b49a1d27d8460e693a.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-checks-v3.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-checks-v3.txt)
- [map-checks-v6.txt](../assets/fb/fbbf9a4a97ef08af9081ce73900a2ce00a4635c20257e51de1c4efc90d1c6ae4.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-checks-v6.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-checks-v6.txt)
- [map-integration-check.gd](../assets/fd/fd77fc9f50de5cc56378e12f83ab235223336b954e6a320d22311aea8b2175eb.gd) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/map-integration-check.gd](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-integration-check.gd)
- [matched-native-v4.txt](../assets/c0/c07fdf90851341279a4a11954553d8a5741e2605ad8741cb95883bbd84229ba2.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-native-v4.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-native-v4.txt)
- [matched-native-v5.json](../assets/91/91b1c61e4ac54ce63dec42f6bff2ee9204c5b468d8dec8396cb2580d465cdb53.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-native-v5.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-native-v5.json)
- [matched-native-v5.txt](../assets/39/3985a8629f8e12db007a6d23bb2b0b51250d1afaefd013eb447baf8caf354c58.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-native-v5.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-native-v5.txt)
- [matched-native-v6.json](../assets/a7/a79348d3c8f07bc13f5e8698469022c91edebdb589c56ee9204600de5e8f1aee.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-native-v6.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-native-v6.json)
- [matched-native-v6.txt](../assets/60/60e0590c4ad10437b8e8feb4a3814c68c0b3bca2641f1484b81a5cc796a616d8.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-native-v6.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-native-v6.txt)
- [native-after-v1.json](../assets/59/594326e19c2eb61959bea4d3c5481b306886cad6f8a99935317061ee319de9ca.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v1.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v1.json)
- [native-after-v1.txt](../assets/1a/1a5d7ed3621924ac5fe38ad920553baa5fe257ae690e817c2d0d2435a3dbde54.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v1.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v1.txt)
- [native-after-v2.json](../assets/5f/5fa5285b274ecc16ac85431b2a584bb89bffec8dfc5c1055a984c50dce10c559.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v2.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v2.json)
- [native-after-v2.txt](../assets/11/11bba013b70c585e98947717a200fd1d3492e0c649dd02d9bf5d16b150cb48e5.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v2.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v2.txt)
- [native-after-v3.json](../assets/44/44f536ce669584ede9cf733dc92bb24183ad23c95fd398d0bcf4b8c672d44608.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v3.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v3.json)
- [native-after-v3.txt](../assets/ba/bace0a31c267dae98b9d776704bb7f2812cf68f17b3fb230c5ce7ee6090fa887.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v3.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v3.txt)
- [native-after-v6.json](../assets/02/0293efda2a0fcc59e3db77b7c30ded5f0e0ecb3a5d9642536df221430d89fd66.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v6.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v6.json)
- [native-after-v6.txt](../assets/ee/ee9c0001021039dee9318d71bb895a7598c872b288941893544ba1c86efa890c.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v6.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/native-after-v6.txt)
- [native-before-v1.json](../assets/cb/cbe856f74740440f06fcca9bc08399b67ab26fae59bb971528740bc20c3478ae.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/native-before-v1.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/native-before-v1.json)
- [native-before-v1.txt](../assets/53/535b418d389484fbd652436aaf77d00d76f9c068b641a5014be1189638db3b23.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/native-before-v1.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/native-before-v1.txt)
- [protected-art-check-v3.json](../assets/6a/6ae377b48830057cd73ce42a93046319f110e902f15fb531571a8f82d3a147ed.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/protected-art-check-v3.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/protected-art-check-v3.json)
- [review-checks-map-v3.json](../assets/05/0553bad23c11ad88c339d077c057bd28b10b66ed0dd72772a5016f1169401ed4.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/review-checks-map-v3.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/review-checks-map-v3.json)
- [review-checks-map-v6.json](../assets/f5/f51a8b875ba09efebba63022eb832bb976dcccf27c7acdea6a80183e0e751b95.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/review-checks-map-v6.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/review-checks-map-v6.json)
- [review-checks-v1.json](../assets/9a/9a00d553c3a249e4f1ce71e882cde2afb3ba5dc8787a3584e60c812c8294c023.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/review-checks-v1.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/review-checks-v1.json)
- [review-checks-v2.json](../assets/ff/ffdb030fc9901f8f28bacee42297b8f5b7cf7fa1947ef356958616a169c8e04b.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/review-checks-v2.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/review-checks-v2.json)
- [review-checks-v3.json](../assets/8a/8ad5ceaf5a5f985bd338e99cf316d0d719fc69a55d2e32c81fbb7168e5bd9ef1.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/review-checks-v3.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/review-checks-v3.json)
- [review-checks-v6.json](../assets/f9/f9890f8d7778df3b8a6f430bb1d01208a6f3d856a721a782712a86864faf409e.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/review-checks-v6.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/review-checks-v6.json)
- [source-check-all-baseline-v3.json](../assets/a8/a8137f3b3a8945d3e0b2cb2fa6ed88f348dca1d0c6c151e7dcc3adb8976c8afc.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/source-check-all-baseline-v3.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/source-check-all-baseline-v3.json)
- [suites-v2.txt](../assets/b1/b135dd539b21e2793896c9d8043c8fbaf2e954475cb8349c79618b3a09d61871.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/suites-v2.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/suites-v2.txt)
- [suites-v3.txt](../assets/12/12b5b080373ff087f9f6858c36170e64340f734964606075166c63127502e2d9.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/suites-v3.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/suites-v3.txt)
- [suites-v6.txt](../assets/39/39203f49fc5f54908df21aed824fb4b97a963e39f12a1be60091bba9fd022bf1.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/suites-v6.txt](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/suites-v6.txt)
- [head_led_rig.gd](../assets/e4/e416b2a213559247dfc5c534882ccc8c8ef78465d60f61d4aaaf2e6a269b49ef.gd) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v1/head_led_rig.gd](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v1/head_led_rig.gd)
- [head_led_tail_profile.gd](../assets/a8/a83ad3c631636b79a74b0f249868cfbbab56fe512c40d3609cba47d0a30f976c.gd) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v1/head_led_tail_profile.gd](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v1/head_led_tail_profile.gd) · [versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v2/head_led_tail_profile.gd](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v2/head_led_tail_profile.gd)
- [test_soft_tail.gd](../assets/d7/d7402c31b58c09195b106629345df9729ee646025b4bb6c3f7f7ca438aa4365b.gd) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v1/test_soft_tail.gd](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v1/test_soft_tail.gd) · [versions/epsilon/tests/test_soft_tail.gd](../../versions/epsilon/tests/test_soft_tail.gd)
- [assemble-comparison.gd](../assets/cb/cb132b2227a0c93cb1982fde15c22c60ec2725a58692ec0d90bb1c5e9622cc44.gd) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v2/assemble-comparison.gd](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v2/assemble-comparison.gd)
- [check-cap.gd](../assets/fc/fc869122fd82d74c157b4503ed2b9b1a9199c6f3d39fc18259a6ce7631a52ff5.gd) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v2/check-cap.gd](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v2/check-cap.gd)
- [head_led_rig.gd](../assets/bf/bfd8060c7552e3137dd904d3d2939f8e34c8d2f23295d929e88dc14fe4fc9692.gd) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v2/head_led_rig.gd](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v2/head_led_rig.gd)
- [head_led_rig.gd](../assets/aa/aa81011f38cbf988037939d21007c2b36c9d9246a91333d9f2a39919e78f90c1.gd) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v3/head_led_rig.gd](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/trial-v3/head_led_rig.gd)
- [head_led_rig.gd](../assets/10/10ab9cfec502bb84b9f5e102b3f9ac4c0579eb851bce3245b0db9aad1d9dac10.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_tail_profile.gd](../assets/7e/7eb49f2abb22d8e595f3447bdd35d1a3899ebd9ce1851f2947a566af53dbbf0e.gd) — [versions/epsilon/presentation/charlie2d/head_led_tail_profile.gd](../../versions/epsilon/presentation/charlie2d/head_led_tail_profile.gd)
- [capture_soft_tail.gd](../assets/87/87f366d865af40ad89de40beb4b2158cbca1196d79cf3c5ec0b283f343652771.gd) — [versions/epsilon/tests/capture_soft_tail.gd](../../versions/epsilon/tests/capture_soft_tail.gd)

## Related documentation

- [Matched before / softer tip](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/matched-before-after-v6.png)
- [Final native map](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/map-clean-after-v6.png)
- [Review, trials and checks](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/README.md)

## Archive record

162 source files, 156 distinct file contents. [Entry metadata](../entries/r24-22-charlie-soft-tail-tip-v1.json) · [Snapshot hashes and provenance](../index.json)
