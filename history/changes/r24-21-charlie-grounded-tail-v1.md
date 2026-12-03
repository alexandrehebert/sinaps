# Charlie tail ends cleanly and rests on the floor

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-19-charlie-map-integration-v1.md) · [Next change](r24-21-charlie-map-shadow-v2.md)

Remove the terminal pixel line, open the taper from a true point and seat its profile underside at the floor, following the original artwork.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre identified a strange final pixel line and noted that the original tail rested on the floor. The minimum 0.6px half-width and almost-flat smoothstep opening created a narrow terminal strip, while symmetric tapering left its point at the body center height. The revision removes that strip and lowers the shrinking profile cross section toward the original illustrated floor-resting silhouette. Native matched before/after and a separate original gameplay crop are retained; original artwork and head PNGs are unchanged.

Adaptive tail length and occupied ground rail remain unchanged. Width now follows t+t²−t³, opening with a finite initial slope and joining the full body with zero slope. The first collapsed section pair contributes one triangle, avoiding a degenerate face; subsequent pairs retain two triangles. Jaw fitting guards the zero-width endpoint. Explicit floor_offset_px=B*(1−width_scale)*ground_tangent.x² seats the profile tip at the lower floor line and vanishes smoothly in dorsal views. It participates in the projected tangent and current map footprint. No extra occupied length, rigid attachment, head movement or bitmap repaint is introduced.

An initial abs(yaw.x) seating trial produced eight projected reversed triangles at one-cell/12 px-lift stress states, with zero ground folds. Exact trial sources, native captures and failed checks remain. Squared yaw removes its near-vertical cusp and passes the full final geometry matrix: 12,330,709 checks / 7,566 poses / 3,126,858 triangles, zero reversed or degenerate triangles, and 0 px ground-path and head-attachment error. Coverage includes 12 routes, five lengths, all eight ordered cardinal turns, 0/6/12 px lift, organic-on/off tight bends, pause and seek. Independent read-only review found no blocker and separately checked a positive short-body analytic bound.

All 18 required Godot suites pass. Integrated-map regression passes 231,045 checks / 495 poses / 208,593 triangles. Native macOS Godot 4.6.3 Compatibility / M1 Pro captures 61 isolated states plus clean/guided approved-map context at 48 px cells, with exact pause. Before/after v1 and final after-v2 captures are preserved. All 71 protected original-art/head/path/height/shader states match the original baseline. The current neck-seam regression topology count is updated for the single-point fan.

The first restricted import logged editor-settings write errors; the restricted first geometry trial logged the macOS certificate error and actual geometry failure. Final checks and captures use the outside-sandbox repository launcher with clean logs. The first source-comparison layout had a format mismatch and blank source row; its output, script and error log are retained. Final v3 converts all inputs to RGBA8. It shows the original tail above matched native before/after, using only crops and nearest enlargement. No new image-generation prompts were used.

The workspace contained an independent active map-shadow task. Its newer unified mask/opacity implementation is preserved; this task adds only the tail seating offset to its existing center expression and snapshots that integrated source. Scope was extended for the current neck-seam assertion and new history ID without changing original baseline hashes. Shared documentation receives a new tail paragraph while retaining other task changes. Source art and immutable history remain preserved.

Artistic approval and exact original-tip paint likeness remain open; the geometric tail still samples retained body paint. The separately deferred continuous cream jaw/belly correction, gameplay steering/collision/feeding and Web/phone acceptance remain open. No commit, push, deployment or external message.

## Verification

PASS final: all 18 required Godot suites; 12,330,709 checks / 7,566 poses / 3,126,858 triangles, no folds or degenerates, exact ground path and head attachment; integrated map 231,045 checks / 495 poses / 208,593 triangles; 61 native isolated states, exact paused pixels, clean/guided map at 48 px scale; 71 protected source hashes; independent read-only review. Failed v1 geometry and v2 comparison attempts are retained separately. Native macOS only; artistic approval, exact tip paint, continuous cream correction and gameplay/Web/phone acceptance remain open. History build and scoped factory gate run on delivery. PASS final history build and scoped factory gate: 136 pages, 5,254 immutable files, all 95 changed maintained states covered; immutable bindings, media, generated documents and documentation links checked.

```sh
python3 tools/factory.py start charlie-grounded-tail-v1 --scope 'epsilon/presentation/charlie2d/head_led_tail_profile.gd' --scope 'epsilon/presentation/charlie2d/head_led_rig.gd' --scope 'epsilon/presentation/charlie2d/map_shadow.gd' --scope 'epsilon/tests/*grounded_tail*' --scope 'epsilon/art/previews/round-53-charlie-grounded-tail/**' --scope 'epsilon/README.md' --scope 'epsilon/PLAN.md' --scope 'epsilon/ART-DIRECTION.md' --scope 'epsilon/COORDINATION.md' --scope 'history/entries/r24-20-charlie-grounded-tail-v1.json'
epsilon/tools/godot.sh --headless --path epsilon --editor --import --quit > /tmp/sinaps-tail-import.txt 2>&1 (restricted editor-settings write errors retained)
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_grounded_tail.gd -- --revision=before-v1 (also after-v1 and final after-v2)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_grounded_tail.gd -- --revision=v1 (rejected:8 projected folds)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_grounded_tail.gd -- --revision=v2
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1 epsilon/tools/check_godot.sh (also final engine-checks-v2)
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-53-charlie-grounded-tail/map-integration-check.gd -- --revision=map-v2
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-53-charlie-grounded-tail/assemble-comparison.gd (first v2 format failure retained; final v3 clean)
Python SHA256 comparison of 71 protected original artwork/head/path/height/shader states against original .factory/work/charlie-grounded-tail-v1.json hashes
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-grounded-tail-v1
```

## Images and artwork

### a-twilight-v1.png

![a-twilight-v1.png](../assets/13/13ea6033583156e4d2b97cab6efbfc752c7ca1fb31840b5f005def7e02923fc1.png)

Live source: [versions/epsilon/art/previews/round-01/a-twilight-v1.png](../../versions/epsilon/art/previews/round-01/a-twilight-v1.png)

### east-detail-4x-after-v1.png

![east-detail-4x-after-v1.png](../assets/bb/bbc30f30c22943cb6ff81d6af4bf9c9e03624a93cd5789d274e4d47218039008.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/east-detail-4x-after-v1.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/east-detail-4x-after-v1.png) · [versions/epsilon/art/previews/round-53-charlie-grounded-tail/east-detail-4x-after-v2.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/east-detail-4x-after-v2.png)

### east-detail-4x-before-v1.png

![east-detail-4x-before-v1.png](../assets/be/be1cd235f0edefe463574029e032e37dc7d3ff6b1b4147d59f57b38cde29a3a4.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/east-detail-4x-before-v1.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/east-detail-4x-before-v1.png)

### lengths-after-v1.png

![lengths-after-v1.png](../assets/04/043b4ec2bedab56c58343b15253d85f3c28ed014df8579b6393b75b3eeaf3fbe.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/lengths-after-v1.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/lengths-after-v1.png) · [versions/epsilon/art/previews/round-53-charlie-grounded-tail/lengths-after-v2.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/lengths-after-v2.png)

### lengths-before-v1.png

![lengths-before-v1.png](../assets/7a/7a584cfec16b4f5a45e54aba7223f7ca2881bf367491489355e1bdd93c1b8518.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/lengths-before-v1.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/lengths-before-v1.png)

### map-clean-after-v1.png

![map-clean-after-v1.png](../assets/e4/e4002e2e937b693ebb584d70fe28c4885d18d4bd2d081eb484293e983f7f4aae.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-clean-after-v1.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-clean-after-v1.png)

### map-clean-after-v2.png

![map-clean-after-v2.png](../assets/6f/6fd643303a0d959794f00c3746b9ce9fdbe202b5c3c069e6561ce7b951489372.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-clean-after-v2.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-clean-after-v2.png)

### map-clean-before-v1.png

![map-clean-before-v1.png](../assets/60/606fb542292dedcf50b93c1996824ec193818c924500c70ed1fe5a6b547635f7.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-clean-before-v1.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-clean-before-v1.png)

### map-guides-after-v1.png

![map-guides-after-v1.png](../assets/0a/0a0c7ad591e8ba8cf4e62b10084fcc11b15b12e05c7eb7af49e0b0c5c2e6d609.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-guides-after-v1.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-guides-after-v1.png)

### map-guides-after-v2.png

![map-guides-after-v2.png](../assets/de/deebc6392fab132bc4ff657a60b3ff4835db058d8fe43c4d0626b1e4a60c0cdc.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-guides-after-v2.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-guides-after-v2.png)

### map-guides-before-v1.png

![map-guides-before-v1.png](../assets/64/64e732937bdafb8fd3ef33cd8fcd498c93d0037089b7577d34f0e151e8039f40.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-guides-before-v1.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-guides-before-v1.png)

### map-tail-4x-after-v1.png

![map-tail-4x-after-v1.png](../assets/60/602be716892f8c9f7b6dc1d8e8ad7506bdd8e2bf798182edb989b3bbd2df23bf.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-tail-4x-after-v1.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-tail-4x-after-v1.png)

### map-tail-4x-after-v2.png

![map-tail-4x-after-v2.png](../assets/40/40948bb707c1956087c2e07ae5429545575ac008b2c1192f34c31bd33e135041.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-tail-4x-after-v2.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-tail-4x-after-v2.png)

### map-tail-4x-before-v1.png

![map-tail-4x-before-v1.png](../assets/89/89398af7fdba5a5011775bf0054067a7646cc7481d5bf1fb026317e186cbdd0a.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-tail-4x-before-v1.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-tail-4x-before-v1.png)

### reference-before-after-v2.png

![reference-before-after-v2.png](../assets/0e/0e3a428d42e876ad8ccdc48ee4956765cc0106185c3828d49b7b082801c8f33f.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/reference-before-after-v2.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/reference-before-after-v2.png)

### reference-before-after-v3.png

![reference-before-after-v3.png](../assets/a9/a951f054c730459ead700451b751457f74bf9896dc044cbd5704ed52e6163b0c.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/reference-before-after-v3.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/reference-before-after-v3.png)

### tail-bends-after-v1.png

![tail-bends-after-v1.png](../assets/5c/5cf7d2b823bacc699d05628363093cf2d4edb589ce0c5973d11329565b9d1e04.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/tail-bends-after-v1.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/tail-bends-after-v1.png)

### tail-bends-after-v2.png

![tail-bends-after-v2.png](../assets/d3/d34813c95c93136392e946f3e1211315ef4acd832c9fae7862a7d10d0e139480.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/tail-bends-after-v2.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/tail-bends-after-v2.png)

### tail-bends-before-v1.png

![tail-bends-before-v1.png](../assets/3a/3a2de34ee6ceebfec96ae2d3ae61f2a8ce8defe2fb48efadc893220f9fb0a520.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/tail-bends-before-v1.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/tail-bends-before-v1.png)

### tail-headings-after-v1.png

![tail-headings-after-v1.png](../assets/f6/f628ace739164c94b12f9b5783b5b2a5dbd1cc42bc2f46740012a4528fdcf74d.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/tail-headings-after-v1.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/tail-headings-after-v1.png)

### tail-headings-after-v2.png

![tail-headings-after-v2.png](../assets/f2/f2f5e4cd0798e04e9e15b3d1433d9ade12e1fe04c1c2e6857db06bfcc46adaf7.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/tail-headings-after-v2.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/tail-headings-after-v2.png)

### tail-headings-before-v1.png

![tail-headings-before-v1.png](../assets/4a/4aef20591e928701d212b7b22c3b1d3d6f4e6873bc68d9fa5e26aa51aec7fe5f.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-grounded-tail/tail-headings-before-v1.png](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/tail-headings-before-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/b6/b6bf33a2f6a29b170fe5a5d470ab3584e4c39901ece49d1aced6351c59c82d74.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/e4/e4a1f62026d614d0bde9ed7a108ef64f83a08d78d1b29b35b56ce2263a37e2e6.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/1c/1c5d2ecb4a8d5d77214545fcef4b3a85226c37a76baaecb03793e26a6ee1984c.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/c9/c9c1a6201371285c6cd18c03b184db74f1f5b241b153ca8dccc29453bbc58733.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [assemble-comparison-failed-v2.gd](../assets/4d/4d8000772487e74443481443abd97ecebbc98c3dd4737bd543392e958463087b.gd) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/assemble-comparison-failed-v2.gd](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/assemble-comparison-failed-v2.gd)
- [assemble-comparison.gd](../assets/39/39def7ef1db9ee41ed065f0a98e4ebb79d0bd9c14841940964145fc3944ca268.gd) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/assemble-comparison.gd](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/assemble-comparison.gd)
- [checks-v1.txt](../assets/11/11a49f2b5428c882080976de09cb58dee8be025e992c4dca50b859e917693e38.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/checks-v1.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/checks-v1.txt)
- [checks-v2.txt](../assets/3b/3bdd19450f5689b3b6aeb036151b1a208f48472fb23a1476c073bd7b1487ca45.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/checks-v2.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/checks-v2.txt)
- [comparison-v2.txt](../assets/ba/ba7d2c3bf4c434ccfa7cbb19200e495eca98a797a4e63d188301e19334a955af.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/comparison-v2.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/comparison-v2.txt)
- [comparison-v3.txt](../assets/c1/c112caf2912caf5aaecbe0bc659f30913ce4b1fdb54dcc98ad6c38cf9e741d82.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/comparison-v3.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/comparison-v3.txt)
- [test_arena_motion_path.txt](../assets/81/817ddfa758cb2a14e3820b4ce32433b61d865f28a5c956d9e10cb7e09b767306.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/5c/5c6056aebe41d0d4187d8c177a2fdc15f3f7deda8e1ffa0f4bfe4e0bd153e554.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/bd/bd253ae9c555050d2a582999681c80b3f89733f56e0f6e1f1e2b6413da38b781.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/8f/8f9fda6a54f6a68fb821f759785317625ba57a144860d76214efc8462ee83438.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/28/28f933f10f7b7643c4b051012d7222961f6f14a0b3074184436b6e8894943f24.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/0a/0a7ed7d776b8825507461ca7c7c4965fac1853c6da102827b1ceda4f4817f8aa.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/02/0283c3760e32ce3a82c05251921f037fa37a299dfc19715cff4c2650c5d9f18e.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/c3/c39b3b592ac067f05b131ef62fdc87a730e056b30714dc4a6485180141985883.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/c5/c51755c09124735effebb1047c612fda2e756bcfa54cadd45c05444792fd07be.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/c9/c913fe114bff74f16c88af7ae5f011f7965ba665b581a8b2e9b5740d5293a4a9.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/59/597e4c166909c9bad086f31bc638aa18168ee22068a296b5ce5fbce2977feeda.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/b5/b5ac9f87e43613ba35588de460a631b41d73a2b6550bf25b47b3a5aae3dc1793.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/1d/1d857b4889e72d1024aae9ad8fdedf29ecf638415fd077ec1ae264313cd912f7.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/ca/cae46c0165b5cece30c4f190dcb8246bef42ed5527fc6d0810b867dfeb94570b.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/38/383d657e70988ff58bf58190334cc72b1e56ca0c15357e477e2a9296dc0c0a8f.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/3d/3dd09cbba560533b3f90c13bdbd8b0912e6ae963b8dcb8863b94b394b8bad84b.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/df/df1007f8d9c9a92133b5881ba78a5b556f937fab2257860b50c13e017e8933bc.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/a7/a7c035c8eb59272fc1ae3ac663b5a93905bc9e60926ef525efe6d54a41a7895b.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v1/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/e2/e2a0938f6ab56077291b7354f597808143a312f08618ffe446139f1e9b3d5fb5.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/5f/5ffa07f275a2fa1d6112cd1882a392051d1c059957c0f430a9178f873a701b30.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/91/91500463623576650e786d3a5389c02a8bd8fda4769f615a24637e4e07b0eaba.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_arena_review.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/b9/b95dea8e908cc876fae3093fe3aa1ba571a04545c86b8cfdcb26617663de6091.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/cd/cda2d608a858035fa394a603e7b523612a6cf9169876cddf49cea2f8c0dd4358.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/1b/1bde6fd50436937bc23522ec182fb51aa7c70b129ea4a6ca18a6d16542bc33ca.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/ff/ff71cb21c0a322b8c94838c4b8bc06f5b95e7c89e26e9a3544e6cb8e85bf8e3f.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_coordinated_head.txt)
- [test_coordination.txt](../assets/61/61f0714c4b5a9429ad5530fbdc7e1476bd535c15ebbdbac843751b0b7b055755.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_coordination.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_coordination.txt)
- [test_directional_review.txt](../assets/aa/aa6922fc8e1475666876eaca8dfded8d18ebbc312f0fae9c3bb343847d5b9b8e.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_directional_review.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_directional_review.txt)
- [test_food_library.txt](../assets/37/370d312e7a839c73189df44d3d2c6d19e00659ab0e802e42fd3b55b2176b7efe.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_food_library.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/66/66f4defddc11b196a6d2aa3d47bb9815a4b23c64f70d265f21a283d49eb3d42d.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/0d/0d4df2f9da33c95c5eb5ac1e31ee6b911b2ee1492c4e99ee19ca6da17666d312.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_reference_scene.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/02/026567c6c512490bbef38e2ef69f139aa5315cc4559f7573b4d19f968b086fea.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/1f/1f5dd13f55fdcb84f41a9e8cd2301399daf5f856a972413a297a892b747ff498.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/66/66511763b85a9563399dce22f80e0d29cf4917db99833bfebb3f48ab130b5876.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_snake_rig.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/22/220f65bc94687b05a7bf78c1e7d0fbee5bc559d82e5c9dcb4e1bcc9754250d47.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/ed/ed06c555018bc9c7083b3f11e1fe2a68698993d40b362bc7c5d3ca953b411664.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_sprite_lab.txt)
- [test_web_review.txt](../assets/2c/2c58e7a769bc672e32a5660b59ad6a77ea1ee9c72216c3554a052440f83d870d.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_web_review.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/engine-checks-v2/test_web_review.txt)
- [import-restricted-v1.txt](../assets/cf/cfbc35570bc5457e2ec228ba655eb45bc85b98103f31820d484c61ac624b70d9.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/import-restricted-v1.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/import-restricted-v1.txt)
- [independent-review-v2.txt](../assets/5f/5fbc1f16d253b90e346ed10a55f272c3f62c43a5b1646b910f0cf4a5b3031ddb.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/independent-review-v2.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/independent-review-v2.txt)
- [map-checks-v2.txt](../assets/e3/e344b78917452638b19e43a83f0ccd3797bd621ff472fb3c9035d3fd56051b22.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-checks-v2.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-checks-v2.txt)
- [map-integration-check.gd](../assets/e3/e3c13f10fdc66a703517ede52794b7083d53d93d7123e474b9b260abf1df4db4.gd) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-integration-check.gd](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-integration-check.gd)
- [native-after-v1.json](../assets/be/beb311cf156871e3542263b088f3d73afdddc6c31e3c77d3b506a5705c9f2e93.json) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/native-after-v1.json](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/native-after-v1.json)
- [native-after-v1.txt](../assets/62/6279a86821ab1b8bf5d830b5e4e4f4a59b7818ab62478465237cbde74ed18403.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/native-after-v1.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/native-after-v1.txt)
- [native-after-v2.json](../assets/cb/cbe856f74740440f06fcca9bc08399b67ab26fae59bb971528740bc20c3478ae.json) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/native-after-v2.json](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/native-after-v2.json)
- [native-after-v2.txt](../assets/c7/c73db8f64e8dc9bcef6153a83fa56871d0dcf727d3fb078df66e4502592dbb7f.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/native-after-v2.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/native-after-v2.txt)
- [native-before-v1.json](../assets/89/89fab706c214151bf0f28b79c7fa590bf306000c416c2a5c84b04d59ab2c8ea5.json) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/native-before-v1.json](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/native-before-v1.json)
- [native-before-v1.txt](../assets/0b/0b38407c3c4aa4c5b983b2ce5d30e0531583244465f5cba0d98bc0d16cbb0ca0.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/native-before-v1.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/native-before-v1.txt)
- [protected-source-check-v2.json](../assets/97/975513492f843c3600205e94996f4e78810fd359a87da89e61907a492899a30c.json) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/protected-source-check-v2.json](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/protected-source-check-v2.json)
- [review-checks-map-v2.json](../assets/52/52863904b19b54cf718c71ee11f1031b06f9eb3e334d64adb46e23cdb92ae6ec.json) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/review-checks-map-v2.json](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/review-checks-map-v2.json)
- [review-checks-v1.json](../assets/43/43bc6b614d9ddd4f672eb0c6da043cac004ff498108e20eae55478354ebbd669.json) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/review-checks-v1.json](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/review-checks-v1.json)
- [review-checks-v2.json](../assets/64/645ff4d235cd621ea327cac931901bb683a0c79cdf6c8ecfb069575594deeecc.json) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/review-checks-v2.json](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/review-checks-v2.json)
- [suites-v1.txt](../assets/44/44bc8c594c51f97806a5b14fb4f90fb0380bc1e928ba8a1d42da60241420b464.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/suites-v1.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/suites-v1.txt)
- [suites-v2.txt](../assets/85/85ca5d50d3a51661ef6b3a3030f72f2d529853e1a998c4dfcd64af765f427ce4.txt) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/suites-v2.txt](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/suites-v2.txt)
- [head_led_rig.gd](../assets/3c/3c13bbee88d73daf8a8ce4f63d856165d1d8a018b19681838bf97e0132ba3a9f.gd) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/trial-v1/head_led_rig.gd](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/trial-v1/head_led_rig.gd) · [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_tail_profile.gd](../assets/0c/0cbdb5ab2d76554dc2d913e06e3e1971b8a735165b78d69889de61e953385628.gd) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/trial-v1/head_led_tail_profile.gd](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/trial-v1/head_led_tail_profile.gd)
- [test_grounded_tail.gd](../assets/15/1562acec9e5a63075e5f768bbe31b0ecf893a358e1a1c91a5eef750a6c5d2ef5.gd) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/trial-v1/test_grounded_tail.gd](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/trial-v1/test_grounded_tail.gd)
- [head_led_tail_profile.gd](../assets/a2/a27dfccbc94a32602fb3c2e1ea6cd39430caa937e11eaa844d01ad4662a8c008.gd) — [versions/epsilon/presentation/charlie2d/head_led_tail_profile.gd](../../versions/epsilon/presentation/charlie2d/head_led_tail_profile.gd)
- [map_shadow.gd](../assets/13/137ba527d51bcb858477aca5c463338c8dfedee644d94379b9be78390ccf5df3.gd) — [versions/epsilon/presentation/charlie2d/map_shadow.gd](../../versions/epsilon/presentation/charlie2d/map_shadow.gd)
- [capture_grounded_tail.gd](../assets/d4/d478c71212f05c6b21e0a45ff26474e4ebf9a77a987b37114aaa0b3449942217.gd) — [versions/epsilon/tests/capture_grounded_tail.gd](../../versions/epsilon/tests/capture_grounded_tail.gd)
- [test_grounded_tail.gd](../assets/42/42023783e824bd1fd147522ac901e980bcd16097fb1711a7c46c5a3b714b102e.gd) — [versions/epsilon/tests/test_grounded_tail.gd](../../versions/epsilon/tests/test_grounded_tail.gd)
- [test_neck_seam.gd](../assets/c5/c544701c0fcaa73b7e8c9e7fedd1dc6e98f8bcb765393bb1ba38614e60f7c31b.gd) — [versions/epsilon/tests/test_neck_seam.gd](../../versions/epsilon/tests/test_neck_seam.gd)

## Related documentation

- [Original, before and after](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/reference-before-after-v3.png)
- [Final native map](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/map-clean-after-v2.png)
- [Review and verification](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/README.md)

## Archive record

95 source files, 92 distinct file contents. [Entry metadata](../entries/r24-21-charlie-grounded-tail-v1.json) · [Snapshot hashes and provenance](../index.json)
