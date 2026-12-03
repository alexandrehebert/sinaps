# Snake v9: redraw the bandana in sixteen directions

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-08-snake-neck-collar-v8.md) · [Next change](r21-10-snake-rear-join-v10.md)

Replace the warped fabric painting with sixteen registered views of the collar, knot and tails.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Register each painted opening at native arena scale and retain the complete collar, knot, short fabric ends and embroidery. Keep the source sheet and exact prompt.

Select ordered views by the local neck tangent and register neighboring drawings to the same path anchor. Advance the collar up to 6 px toward the skull for rear overhead views and keep secondary sway in the trailing fabric.

## Verification

The exporter packed sixteen separate paintings. All 17 Godot suites and 27 history and factory unit tests passed. Native macOS readback checked all sixteen authored cloth headings and 64 paired turn samples. No pixels changed in the isolated cloth at any infinitesimal authored-angle boundary. The 876-frame dressed and bare replay decoded at 24 fps and 36.5 seconds. Artistic approval remains open.

```sh
epsilon/tools/godot.sh --headless --path epsilon --script res://tools/pack_snake_bandana.gd
SINAPS_CHECK_REPORT_DIR=/tmp/sinaps-bandana-final epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_snake_bandana.gd --audio-driver Dummy -- --record
/tmp/sinaps-turn-encode /tmp/sinaps-bandana-v9 epsilon/art/previews/round-28-bandana/bandana-turns-v9.mp4 24
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session snake-bandana-art
```

## Videos

### bandana-turns-v9.mp4

<video controls preload="metadata" src="../assets/94/94139a7e5db7c823b9195eb310ff5932b8bdd9e2b16b2e73f56e84ea577ba70f.mp4" poster="../assets/af/af70290e0ef3e740819e8050062f09e7e5cd1cdfca2631c96196868160e6e784.png"></video>

[Open video](../assets/94/94139a7e5db7c823b9195eb310ff5932b8bdd9e2b16b2e73f56e84ea577ba70f.mp4)

Live source: [versions/epsilon/art/previews/round-28-bandana/bandana-turns-v9.mp4](../../versions/epsilon/art/previews/round-28-bandana/bandana-turns-v9.mp4)

## Images and artwork

### bandana-00.png

![bandana-00.png](../assets/9a/9a71b9d2bf62f85ca0d847cef5b7d8f62536646643f9818a1e6cfaaa19dd9b2f.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-00.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-00.png)

### bandana-01.png

![bandana-01.png](../assets/5e/5e1b8c04f10b22321b38242854111513f66f65c4f480b4e3197836597d8ceba1.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-01.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-01.png)

### bandana-02.png

![bandana-02.png](../assets/a1/a1bf070511472734e363d689d857bd25b833578282472c04dd1302a52e0de643.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-02.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-02.png)

### bandana-03.png

![bandana-03.png](../assets/88/885fa887ad14579d0694500eaebf78f40f6a982fd7b9cd103a72abec115eed89.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-03.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-03.png)

### bandana-04.png

![bandana-04.png](../assets/52/5240f348841964c02ee2240b0f26ce230f07cdacdc164db15dd67eb0035b39b3.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-04.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-04.png)

### bandana-05.png

![bandana-05.png](../assets/e9/e9f3b8cd7a729a46aa87dac6c96cca90a849992a4667dbbb4eafb630c6c7f7d4.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-05.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-05.png)

### bandana-06.png

![bandana-06.png](../assets/9a/9ac34b6c2433c6c5cade1fb37cda855dee5282c57deff3d011fb2d4d6dab2467.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-06.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-06.png)

### bandana-07.png

![bandana-07.png](../assets/41/41b154e780b90994891ac1d364f8cbf4bb76b6591378a9735ef8e61ce20c2384.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-07.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-07.png)

### bandana-08.png

![bandana-08.png](../assets/7b/7bde8d6d4b4e9035d6375f315e80b248408c4aaa418b5ab8d34a47ce59e74bbd.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-08.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-08.png)

### bandana-09.png

![bandana-09.png](../assets/eb/eb0e045a8c21c3bde0f0509633ee4953ccb448b527d72775d7e312d11fa12d88.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-09.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-09.png)

### bandana-10.png

![bandana-10.png](../assets/75/75b2127dd3e6e38c3adde81f0f1c66385bd6196ce518fa31d55801fc37119586.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-10.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-10.png)

### bandana-11.png

![bandana-11.png](../assets/5f/5f51151e4358f983584660433ff8c1d879a1383635b292c1b78d73eb1396fff4.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-11.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-11.png)

### bandana-12.png

![bandana-12.png](../assets/ab/abf71e5b140905ac3cb978959958a7ad1b19c90179b3cef97dd1c181e13d85d1.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-12.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-12.png)

### bandana-13.png

![bandana-13.png](../assets/26/26f94abe9b0c1ce205ca1c8f15183c87e8d429c5483c1668d4fb3d3c3b55f26f.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-13.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-13.png)

### bandana-14.png

![bandana-14.png](../assets/7d/7d2f31ce8cd7bb8b0e9a75076cdc776337d0ae73c58eab7b61895db67268294b.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-14.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-14.png)

### bandana-15.png

![bandana-15.png](../assets/3b/3b38ab94ec258398226fbeb64ad44930edf681439af76c4841da8ba3b9edbd20.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v9/bandana-15.png](../../versions/epsilon/art/exports/snake-bandana-v9/bandana-15.png)

### bandana-directions-v9.png

![bandana-directions-v9.png](../assets/29/29c3b9e6f15a3c9652f4fc924ee255a0492d82ac9843803350e92b91b73a2dd9.png)

Live source: [versions/epsilon/art/previews/round-28-bandana/bandana-directions-v9.png](../../versions/epsilon/art/previews/round-28-bandana/bandana-directions-v9.png)

### bandana-turns-v9.proof.png

![bandana-turns-v9.proof.png](../assets/af/af70290e0ef3e740819e8050062f09e7e5cd1cdfca2631c96196868160e6e784.png)

Live source: [versions/epsilon/art/previews/round-28-bandana/bandana-turns-v9.proof.png](../../versions/epsilon/art/previews/round-28-bandana/bandana-turns-v9.proof.png)

### directional-bandana-paired-v9.png

![directional-bandana-paired-v9.png](../assets/0f/0f3904685bf3409825212c2b3e50405da70722841183ac15d7c5f22203c8f8f6.png)

Live source: [versions/epsilon/art/previews/round-28-bandana/directional-bandana-paired-v9.png](../../versions/epsilon/art/previews/round-28-bandana/directional-bandana-paired-v9.png)

### route-0-bandana-v9.png

![route-0-bandana-v9.png](../assets/8f/8fb74639419d93c6cf71a34aa13fd16199df1d29410b0906987810b3262f311a.png)

Live source: [versions/epsilon/art/previews/round-28-bandana/route-0-bandana-v9.png](../../versions/epsilon/art/previews/round-28-bandana/route-0-bandana-v9.png)

### route-1-bandana-v9.png

![route-1-bandana-v9.png](../assets/e4/e4f585c924c6569d3b7a81de889d0c69f02195dc48b623cb248a8786bcfc9651.png)

Live source: [versions/epsilon/art/previews/round-28-bandana/route-1-bandana-v9.png](../../versions/epsilon/art/previews/round-28-bandana/route-1-bandana-v9.png)

### turnaround-16-v1.png

![turnaround-16-v1.png](../assets/4f/4f3842bc559e548db951b70bc603fcbbfa648d36d52a77f727c99320e9708307.png)

Live source: [versions/epsilon/art/source/round-28-bandana/turnaround-16-v1.png](../../versions/epsilon/art/source/round-28-bandana/turnaround-16-v1.png)

## Sources, prompts and reports

- [COORDINATION.md](../assets/f6/f6cf63c1ebb237f55d9d2f70353c075649fb981f8fb11b319b5ce2da92a29f61.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/09/09280300e38c489901608522e91ffbf14a5d06c45101b4916ebc71606f67af64.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [manifest.json](../assets/24/2422647426cacfe2384eccedefc2eed370eae972e60a5570b97f4aa0d6d43ca6.json) — [versions/epsilon/art/exports/snake-bandana-v9/manifest.json](../../versions/epsilon/art/exports/snake-bandana-v9/manifest.json)
- [README.md](../assets/fc/fcd2febba7780578d6cc16d58a0b8ab77cc072bcf4cdbcc7895abb7650ef8c6c.md.txt) — [versions/epsilon/art/previews/round-28-bandana/README.md](../../versions/epsilon/art/previews/round-28-bandana/README.md)
- [bandana-turns-v9.json](../assets/8b/8b54d60b195174612a0fa71be507b85ab51e78f421a4e9486c03639c7bf43476.json) — [versions/epsilon/art/previews/round-28-bandana/bandana-turns-v9.json](../../versions/epsilon/art/previews/round-28-bandana/bandana-turns-v9.json)
- [godot-checks-v9.txt](../assets/0f/0f099b0e4b4c379b928f67f798b275dda7f7c5aa9c6be14f597e2d34f834557d.txt) — [versions/epsilon/art/previews/round-28-bandana/godot-checks-v9.txt](../../versions/epsilon/art/previews/round-28-bandana/godot-checks-v9.txt)
- [native-checks-v9.json](../assets/75/75689365d32815b1f935dcf1dd7d6cf525f015434445743d4f5856fc0cbf9fcb.json) — [versions/epsilon/art/previews/round-28-bandana/native-checks-v9.json](../../versions/epsilon/art/previews/round-28-bandana/native-checks-v9.json)
- [turnaround-16-v1.prompt.txt](../assets/4d/4d2a3c45b4387e328a8b31e58987e3f8ded60f4d48a8555225062ab4c56231fb.txt) — [versions/epsilon/art/source/round-28-bandana/turnaround-16-v1.prompt.txt](../../versions/epsilon/art/source/round-28-bandana/turnaround-16-v1.prompt.txt)
- [snake_bandana.gdshader](../assets/e9/e92a6cb60a476741875f67bd4f27a7f32f15688ff424aa3142a6613326ce2c79.gdshader) — [versions/epsilon/presentation/snake_bandana.gdshader](../../versions/epsilon/presentation/snake_bandana.gdshader)
- [snake_rig.gd](../assets/6b/6b9c560aa70d2a90a8694dca2f13a8f969957c56194eaba3325617a360783868.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [capture_snake_bandana.gd](../assets/44/441cfebc72c64509ef182079b69a59fe3b7aa0fc46a7a1c78221864b23dfa886.gd) — [versions/epsilon/tests/capture_snake_bandana.gd](../../versions/epsilon/tests/capture_snake_bandana.gd)
- [capture_snake_head_only.gd](../assets/63/63b12cdc2ec1433739354ab9efaf2457f086e59f6bcd6ade0ec121f231857701.gd) — [versions/epsilon/tests/capture_snake_head_only.gd](../../versions/epsilon/tests/capture_snake_head_only.gd)
- [test_snake_rig.gd](../assets/86/8652d65255063a5d40ede37acb6b37f4bbe2c178c855adcd420d7efc465d5169.gd) — [versions/epsilon/tests/test_snake_rig.gd](../../versions/epsilon/tests/test_snake_rig.gd)
- [test_snake_skin_cloth.gd](../assets/6c/6c2ed71380e3437215728154e3aec9bb6c1ad37d477a165cc285d714bd971f4e.gd) — [versions/epsilon/tests/test_snake_skin_cloth.gd](../../versions/epsilon/tests/test_snake_skin_cloth.gd)
- [pack_snake_bandana.gd](../assets/58/58024cf8d6a90c2e4b73815353e1713a2fee220475f763fbfd1898aa0f6f009e.gd) — [versions/epsilon/tools/pack_snake_bandana.gd](../../versions/epsilon/tools/pack_snake_bandana.gd)

## Related documentation

- [Paired dressed and bare replay](../../versions/epsilon/art/previews/round-28-bandana/bandana-turns-v9.mp4)
- [Sixteen isolated paintings](../../versions/epsilon/art/previews/round-28-bandana/bandana-directions-v9.png)
- [Capture and reproduction notes](../../versions/epsilon/art/previews/round-28-bandana/README.md)

## Archive record

38 source files, 38 distinct file contents. [Entry metadata](../entries/r21-09-snake-bandana-v9.json) · [Snapshot hashes and provenance](../index.json)
