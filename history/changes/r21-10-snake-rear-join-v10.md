# Snake v10: blend the rear skull join and clean the collar opening

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-09-snake-bandana-v9.md) · [Next change](r21-11-snake-skull-collar-v11.md)

Carry the body scales and palette across the rear skull attachment and clean up the bandana opening.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Use the same body texture phase at the center of the rear skull overlap and match the neck palette to the crown there. Preserve the skull perimeter and ease the effect out toward side views.

Use geometric transparency inside the bandana opening, and place the rear collar up to four pixels farther forward than v9.

## Verification

The 16-pose bandana export, 17 Godot suites and 27 tooling tests passed. Native macOS capture passed at 32 authored headings and 64 sampled turns with and without the bandana. The rear-view close-up was inspected. Artistic approval remains open.

```sh
epsilon/tools/godot.sh --headless --path epsilon --script res://tools/pack_snake_bandana.gd
SINAPS_CHECK_REPORT_DIR=/tmp/sinaps-rear-check-final epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_snake_head_only.gd --audio-driver Dummy
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session snake-rear-join
```

## Images and artwork

### bandana-00.png

![bandana-00.png](../assets/33/336e9295550068fe038251f72c7eccdf66442faf10322003fc1865b934f73b42.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-00.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-00.png)

### bandana-01.png

![bandana-01.png](../assets/9c/9c751e16a26bc86d34e449c44dd40b066ca91671bb57f42969da4b8664a43bd5.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-01.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-01.png)

### bandana-02.png

![bandana-02.png](../assets/0f/0fc1eded01b72fa63b1b206a4f8d16f0525dd0594a2c4af57bc98881cc108084.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-02.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-02.png)

### bandana-03.png

![bandana-03.png](../assets/b4/b4ff91bb623f218bf1454c35c4cb3734196d91212536e3d7f22a079ce5b516eb.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-03.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-03.png)

### bandana-04.png

![bandana-04.png](../assets/45/45cdb7c929a133bb080ec2378618442ff1ca890a9f5b5f8627b66a376a4a3244.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-04.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-04.png)

### bandana-05.png

![bandana-05.png](../assets/ed/edf4be5aec3d72bdd9cd08f9d12adb4f246233c22fe48f1af31041fadeca83c9.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-05.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-05.png)

### bandana-06.png

![bandana-06.png](../assets/54/5488826eb8d0699aa31aa8c3ecc5f075842affe98ea3500b22cbf1fc6ae4c91b.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-06.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-06.png)

### bandana-07.png

![bandana-07.png](../assets/04/043e08a2965e2dceeac9e5ce029ec8174e0757758f4281b9ab46e9530374c3c1.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-07.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-07.png)

### bandana-08.png

![bandana-08.png](../assets/9d/9d72d12ab562efdcf15aae10cb932031cfb6a2f56debcc9d54813f1d44a33cd6.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-08.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-08.png)

### bandana-09.png

![bandana-09.png](../assets/b4/b4b6426126ef978d5cebcbcd4704c74b36726dc6bf4eaa3d37326d88a451a9cb.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-09.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-09.png)

### bandana-10.png

![bandana-10.png](../assets/f9/f94bd2ae2a85c1f1e965845e854820faff55d0afd5ff45aceebdb325794cc22f.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-10.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-10.png)

### bandana-11.png

![bandana-11.png](../assets/35/35ee44573cefc1724761c05c256a1c9560689ea690407abecdda9a4da2c11924.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-11.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-11.png)

### bandana-12.png

![bandana-12.png](../assets/e3/e3f0f9a7e5f7cc8ab35a433870571b8e4f66cb8b9d0d64182d83f238bb43f284.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-12.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-12.png)

### bandana-13.png

![bandana-13.png](../assets/61/612b34c3a7f374982b260ad6e8c2c9f4e7875ee5076e9b6aefe87a2099d89964.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-13.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-13.png)

### bandana-14.png

![bandana-14.png](../assets/d8/d8140ee4945f8d0e846bf4e256937b36e8dc3f9157067448befbe3a20220719c.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-14.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-14.png)

### bandana-15.png

![bandana-15.png](../assets/6a/6af07eb2537943669dd3a09b377c1d9f50be58420d50eed35f60281b84bf0723.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v10/bandana-15.png](../../versions/epsilon/art/exports/snake-bandana-v10/bandana-15.png)

### bandana-directions-v10.png

![bandana-directions-v10.png](../assets/4f/4ffaf114627cdef336a58e2022087e8a6b7c60bf94f4e28765cb59facbed2f74.png)

Live source: [versions/epsilon/art/previews/round-29-rear-join/bandana-directions-v10.png](../../versions/epsilon/art/previews/round-29-rear-join/bandana-directions-v10.png)

### directions-bandana-v10.png

![directions-bandana-v10.png](../assets/5f/5f6ed711874623903f77f625e6786f3c6fdfb9232666cbf5792e1f5ab962e894.png)

Live source: [versions/epsilon/art/previews/round-29-rear-join/directions-bandana-v10.png](../../versions/epsilon/art/previews/round-29-rear-join/directions-bandana-v10.png)

### directions-bare-v10.png

![directions-bare-v10.png](../assets/59/59c777ad342fce2d527e42c5d5549be349a286d7f192d10a148a9a5a4789217f.png)

Live source: [versions/epsilon/art/previews/round-29-rear-join/directions-bare-v10.png](../../versions/epsilon/art/previews/round-29-rear-join/directions-bare-v10.png)

### rear-neck-fit-v10.png

![rear-neck-fit-v10.png](../assets/02/02dcd2f40a6e9ab5a87c298e9d842cd45bb6b53802840da987aa064dc2463644.png)

Live source: [versions/epsilon/art/previews/round-29-rear-join/rear-neck-fit-v10.png](../../versions/epsilon/art/previews/round-29-rear-join/rear-neck-fit-v10.png)

### route-0-turns-v10.png

![route-0-turns-v10.png](../assets/7d/7d45289a92e31644c02770ae689c69fd47e441bb8defe42713127a52d70f4861.png)

Live source: [versions/epsilon/art/previews/round-29-rear-join/route-0-turns-v10.png](../../versions/epsilon/art/previews/round-29-rear-join/route-0-turns-v10.png)

### route-1-turns-v10.png

![route-1-turns-v10.png](../assets/a0/a0916d52faaed691517d81809bc8035894291452d1b99c4d47e6724b6b73dd5b.png)

Live source: [versions/epsilon/art/previews/round-29-rear-join/route-1-turns-v10.png](../../versions/epsilon/art/previews/round-29-rear-join/route-1-turns-v10.png)

## Sources, prompts and reports

- [COORDINATION.md](../assets/56/56601dfcc8679b2f45dbb87c057b9cb4722275d78c66ab4607f06b25819a4a37.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/b8/b846b7b91544a4d04e23613193530efeb885f43a8b1cd9059b16877fa03072b2.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [manifest.json](../assets/24/2422647426cacfe2384eccedefc2eed370eae972e60a5570b97f4aa0d6d43ca6.json) — [versions/epsilon/art/exports/snake-bandana-v10/manifest.json](../../versions/epsilon/art/exports/snake-bandana-v10/manifest.json)
- [README.md](../assets/68/68220bef9c2b95c4cc5bf4e95fd705ccb91b15acf56d8bfd343d5a8a094ac4d5.md.txt) — [versions/epsilon/art/previews/round-29-rear-join/README.md](../../versions/epsilon/art/previews/round-29-rear-join/README.md)
- [godot-checks-v10.txt](../assets/96/961996092d65aa822de4d4a40a2372cdedb4272799bf816b744fe0303d9b182c.txt) — [versions/epsilon/art/previews/round-29-rear-join/godot-checks-v10.txt](../../versions/epsilon/art/previews/round-29-rear-join/godot-checks-v10.txt)
- [native-checks-v10.json](../assets/6e/6ea192a76044317c6692461b396e2beaa559f9b9ed1e56b387bc26bef0d8d0ea.json) — [versions/epsilon/art/previews/round-29-rear-join/native-checks-v10.json](../../versions/epsilon/art/previews/round-29-rear-join/native-checks-v10.json)
- [snake_neck.gdshader](../assets/68/68437b256fe92d006af351833b980afefc7dd09432af91f2290d7deb367b6894.gdshader) — [versions/epsilon/presentation/snake_neck.gdshader](../../versions/epsilon/presentation/snake_neck.gdshader)
- [snake_rig.gd](../assets/0a/0a1c4c40e0a85939fcaa399f084084eafc2237db538ed04c8b5dc810b4fa4336.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [snake_skin.gdshader](../assets/a3/a331db7f135bc91760496ae39ac04da66b071f9a15036082f804bed16a32fc49.gdshader) — [versions/epsilon/presentation/snake_skin.gdshader](../../versions/epsilon/presentation/snake_skin.gdshader)
- [snake_skin_palette.gdshaderinc](../assets/e9/e9fe726d5e2ee1816b46f9b41167321d684b69577f14f938b0996d10aaf3ae5a.gdshaderinc) — [versions/epsilon/presentation/snake_skin_palette.gdshaderinc](../../versions/epsilon/presentation/snake_skin_palette.gdshaderinc)
- [capture_snake_head_only.gd](../assets/15/1510584ee056a54ff25e92f71a3f675e506bf85435bbdd1a7e821f38f5a1c9f6.gd) — [versions/epsilon/tests/capture_snake_head_only.gd](../../versions/epsilon/tests/capture_snake_head_only.gd)
- [pack_snake_bandana.gd](../assets/f9/f970d6be507ef5b9c9b67709d83f71a571a0d4f53896ea3d33280ae56cb0fbc8.gd) — [versions/epsilon/tools/pack_snake_bandana.gd](../../versions/epsilon/tools/pack_snake_bandana.gd)

## Archive record

34 source files, 34 distinct file contents. [Entry metadata](../entries/r21-10-snake-rear-join-v10.json) · [Snapshot hashes and provenance](../index.json)
