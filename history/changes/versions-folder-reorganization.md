# Organize versions and scope Epsilon delivery tooling

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](godot-outside-sandbox.md)

Group retained project versions under versions/ and keep version-specific delivery tooling with Epsilon.

Status: verified. Change date: 2026-12-01.

Files first archived on 2026-12-01. This page displays immutable snapshots; source links open working files.

## What changed

Alpha, Beta, Charlie, Delta, Epsilon, Foxtrot and Zeta now live under versions/. Shared artwork, decision catalog, history and repository guidance remain at the root. Epsilon-only factory documentation, tooling and delivery skill now live under versions/epsilon; root instructions require an explicit version for version-specific work. Epsilon’s ignored factory session state now also lives inside its version folder.

The history and delivery checks understand content-preserving directory relocations. Earlier artifact source paths and frozen snapshots remain unchanged; generated source links resolve through the recorded prefix map. The local Epsilon session scopes out Foxtrot because that version received concurrent edits during the audit; the saved Foxtrot paths were checked at their mapped locations, and captured Foxtrot state remains in the new record.

## Verification

History archive and factory checks passed. Zeta tests and production build passed. Charlie build could not run because its folder had no installed TypeScript compiler. Godot was not launched for this folder-only reorganization.

```sh
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s versions/epsilon/tools -p 'test_*.py'
python3 -c "from pathlib import Path; import tools.factory as f; print(f.documentation_problems(Path('.')))"
npm test (cwd: versions/zeta)
npm run build (cwd: versions/zeta)
npm run build (cwd: versions/charlie)
python3 history/tools/history.py build
python3 history/tools/history.py check
python3 versions/epsilon/tools/factory.py verify --session reorganize-version-folders
```

## Folder relocations

These folders moved without changing their archived file contents. Earlier source paths remain recorded; links resolve to the current locations.

- `alpha/` → `versions/alpha/`
- `beta/` → `versions/beta/`
- `charlie/` → `versions/charlie/`
- `delta/` → `versions/delta/`
- `epsilon/` → `versions/epsilon/`
- `foxtrot/` → `versions/foxtrot/`
- `zeta/` → `versions/zeta/`
- `docs/engineering/` → `versions/epsilon/docs/engineering/`
- `tools/` → `versions/epsilon/tools/`

## Videos

### left-to-down-native.mp4

<video controls preload="metadata" src="../assets/95/95830086deded4d973c1393d183d3d9d15f902c06bcb8a5a6419c43b36c0ea12.mp4"></video>

[Open video](../assets/95/95830086deded4d973c1393d183d3d9d15f902c06bcb8a5a6419c43b36c0ea12.mp4)

Live source: [versions/foxtrot/art/review/sluice-source-left-down-v1/left-to-down-native.mp4](../../versions/foxtrot/art/review/sluice-source-left-down-v1/left-to-down-native.mp4)

## Images and artwork

### straight_down.png

![straight_down.png](../assets/3a/3a5d96975477d18c1fcdbdaae94bbab3b113d1d407193f105883eef6bb0c80bb.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/straight_down.png](../../versions/foxtrot/art/archive/sprite-commission/full/straight_down.png)

### straight_left.png

![straight_left.png](../assets/70/7091bb182438f8686bacb57e2df103ba8ff7c9468c4c5a09abf5be088d2cc3ee.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/straight_left.png](../../versions/foxtrot/art/archive/sprite-commission/full/straight_left.png)

### straight_right.png

![straight_right.png](../assets/eb/ebb52ec61d706e4a09b521247527f15d0801fd1dff95f47e821af006a3ea5653.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/straight_right.png](../../versions/foxtrot/art/archive/sprite-commission/full/straight_right.png)

### straight_up.png

![straight_up.png](../assets/d1/d1384dcb04318035db6a6f867e4f04b34e4a211c299759a29f40b1083249729a.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/straight_up.png](../../versions/foxtrot/art/archive/sprite-commission/full/straight_up.png)

### turn_down_to_left_01.png

![turn_down_to_left_01.png](../assets/4d/4da5945575bd57668f79a0dabbabefde07c8c7ec70716a3f9fc924e38bd940e5.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_down_to_left_01.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_down_to_left_01.png)

### turn_down_to_left_02.png

![turn_down_to_left_02.png](../assets/2f/2fa18a8a37e980da874e6dad3136e4a13759db91b37b5333fb4bccb6df82cabb.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_down_to_left_02.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_down_to_left_02.png)

### turn_down_to_left_03.png

![turn_down_to_left_03.png](../assets/21/21c4c08bc700cfe3c39e6f1cae3e2773d614cd0e85ea3fd36ce2598218ce1785.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_down_to_left_03.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_down_to_left_03.png)

### turn_down_to_right_01.png

![turn_down_to_right_01.png](../assets/a5/a58e4993fceb7477364de98daea6ca34ea76e3fd9a9ccd9b31065dc597ea1bd6.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_down_to_right_01.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_down_to_right_01.png)

### turn_down_to_right_02.png

![turn_down_to_right_02.png](../assets/c0/c01ae2c7415a36e540e91678f992afe5c32736fc261d79ae521a119090273dbd.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_down_to_right_02.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_down_to_right_02.png)

### turn_down_to_right_03.png

![turn_down_to_right_03.png](../assets/4e/4efe2d72d17c3e9f280441fe4aa4d6b4dfc8abac88856c3771c46f802d0ee10d.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_down_to_right_03.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_down_to_right_03.png)

### turn_left_to_down_01.png

![turn_left_to_down_01.png](../assets/dc/dcc75cd0e3cedb3fbdfa05fe5e3b195221128fde71d0563aa93c6d71e2e98f2d.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_left_to_down_01.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_left_to_down_01.png)

### turn_left_to_down_02.png

![turn_left_to_down_02.png](../assets/49/49c3828da57389f0ab0c2c8fdbdf24bc8c4799904426c8572178919009fa8a20.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_left_to_down_02.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_left_to_down_02.png)

### turn_left_to_down_03.png

![turn_left_to_down_03.png](../assets/f4/f45dac9aca5518a6d20d0005071872b9c34a05d94385a65a3af9afc596b7973f.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_left_to_down_03.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_left_to_down_03.png)

### turn_left_to_up_01.png

![turn_left_to_up_01.png](../assets/c3/c329c93bb63259e1eaa1b2b55d0a7f56207c4a6f679f97e4c59c3967f1950653.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_left_to_up_01.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_left_to_up_01.png)

### turn_left_to_up_02.png

![turn_left_to_up_02.png](../assets/20/2073b3a1f1028b615d88f9fa2807b8ad811d6532270ae4fc6ed5826bf4354f34.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_left_to_up_02.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_left_to_up_02.png)

### turn_left_to_up_03.png

![turn_left_to_up_03.png](../assets/96/966534e73c04a3ff19a52a3257ba724f035c6ba20e816a21114ca337b514ed4d.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_left_to_up_03.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_left_to_up_03.png)

### turn_right_to_down_01.png

![turn_right_to_down_01.png](../assets/7c/7ca8cebe2a69df638b6eda517ffdb2b97bcf2ea822fbf8189b9e900b02492b8e.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_right_to_down_01.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_right_to_down_01.png)

### turn_right_to_down_02.png

![turn_right_to_down_02.png](../assets/11/115f6e903b5696af32e982b31abde07b77b53dabb4f1d1816404d9a5a7762795.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_right_to_down_02.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_right_to_down_02.png)

### turn_right_to_down_03.png

![turn_right_to_down_03.png](../assets/14/14e6ff40c5ffa6a74b9ac7390bae1fd4998d48911022e621613b621587fb98e5.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_right_to_down_03.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_right_to_down_03.png)

### turn_right_to_up_01.png

![turn_right_to_up_01.png](../assets/24/240e92df83156cd00677617bfc68839f37bbf7158710228b2cee14a27883c0fb.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_right_to_up_01.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_right_to_up_01.png)

### turn_right_to_up_02.png

![turn_right_to_up_02.png](../assets/9c/9c2ab4ca9fedbb7b163f44402b12b3531d026cd95a67d10c903ac17b9692f4a0.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_right_to_up_02.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_right_to_up_02.png)

### turn_right_to_up_03.png

![turn_right_to_up_03.png](../assets/c0/c0d81ecfbc586570ecd7e6b87c1020e959415b2d704861799e6bf84bfaa91cfa.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_right_to_up_03.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_right_to_up_03.png)

### turn_up_to_left_01.png

![turn_up_to_left_01.png](../assets/51/51b6c9f07614b037e3484865b473f0cbae4d33e7906e614d39868f1cb1153b6a.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_up_to_left_01.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_up_to_left_01.png)

### turn_up_to_left_02.png

![turn_up_to_left_02.png](../assets/09/096676929e1ad56efba09fd4340f605966fed9d88f1cfa1de17f22f996a63db6.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_up_to_left_02.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_up_to_left_02.png)

### turn_up_to_left_03.png

![turn_up_to_left_03.png](../assets/12/1292c5ee145868d72290bff3fc5aa0e1d7f4a3d9cf0a2390ffde682d89442041.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_up_to_left_03.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_up_to_left_03.png)

### turn_up_to_right_01.png

![turn_up_to_right_01.png](../assets/c3/c38fd8cc3ae366244829ae1cc45cb86878560f49d47b3ab0f1de3ffa95746adc.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_up_to_right_01.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_up_to_right_01.png)

### turn_up_to_right_02.png

![turn_up_to_right_02.png](../assets/bc/bc3037000b121ee4a4446eae6d45bdb6e672a5d73ae5e3d7942c8cb1b5a3c6de.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_up_to_right_02.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_up_to_right_02.png)

### turn_up_to_right_03.png

![turn_up_to_right_03.png](../assets/fa/fab532d44a8e2ac34c48e49da0df25819f101e66788e9dd3e92d7cff22f8eeb3.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/full/turn_up_to_right_03.png](../../versions/foxtrot/art/archive/sprite-commission/full/turn_up_to_right_03.png)

### attachment_guide.png

![attachment_guide.png](../assets/46/465598e834c949e97c5bf0c26443db0ba7b5536652f04140575403b0cf1de6ff.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/review/attachment_guide.png](../../versions/foxtrot/art/archive/sprite-commission/review/attachment_guide.png)

### down_to_left.png

![down_to_left.png](../assets/ca/cac7d905f71db17af3bc899668dd6002cd4d933b99033d936c592aa8342ba82f.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/review/down_to_left.png](../../versions/foxtrot/art/archive/sprite-commission/review/down_to_left.png)

### down_to_right.png

![down_to_right.png](../assets/cb/cb4af0f1f75a39894eadf5a4f67730b29b733d4d6fa9f8ac9f50fb1808dd26f5.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/review/down_to_right.png](../../versions/foxtrot/art/archive/sprite-commission/review/down_to_right.png)

### intermediates_2x_1.png

![intermediates_2x_1.png](../assets/15/15a30dc9ca547e9933fa96e4ea86ee3326d345eaa0a436ba005410d261a672cf.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/review/intermediates_2x_1.png](../../versions/foxtrot/art/archive/sprite-commission/review/intermediates_2x_1.png)

### intermediates_2x_2.png

![intermediates_2x_2.png](../assets/c1/c16e54e371b2c9d1a8748571b5ade43ad8e07036cacbe5be1bf7f142e61d30ca.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/review/intermediates_2x_2.png](../../versions/foxtrot/art/archive/sprite-commission/review/intermediates_2x_2.png)

### left_to_down.png

![left_to_down.png](../assets/35/35395b757e6f3a3361d29d5f87d6a9617ec803dc788adbdb9f46ee0dfa595268.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/review/left_to_down.png](../../versions/foxtrot/art/archive/sprite-commission/review/left_to_down.png)

### left_to_up.png

![left_to_up.png](../assets/a5/a5d2762500687c65bdb7498490d031cd498757da69de3f05902278befeb0d2a7.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/review/left_to_up.png](../../versions/foxtrot/art/archive/sprite-commission/review/left_to_up.png)

### playback.gif

![playback.gif](../assets/e4/e4c28b25356a22f3508c732c2b4437808d9caa912144096c90555d621dba14ca.gif)

Live source: [versions/foxtrot/art/archive/sprite-commission/review/playback.gif](../../versions/foxtrot/art/archive/sprite-commission/review/playback.gif)

### right_to_down.png

![right_to_down.png](../assets/1b/1b4c102a814b1214da255896a50bac6521cf575721290ed13f6b94169c8036da.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/review/right_to_down.png](../../versions/foxtrot/art/archive/sprite-commission/review/right_to_down.png)

### right_to_up.png

![right_to_up.png](../assets/ca/ca2bac7e319101447971a1cbb71e0f38dba5333f51a876cfac1d91b715cdd262.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/review/right_to_up.png](../../versions/foxtrot/art/archive/sprite-commission/review/right_to_up.png)

### straight.png

![straight.png](../assets/80/809dc4c14950de32d60deeff01f51910c91ccf818a511b3cf6d64000f8f8f89a.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/review/straight.png](../../versions/foxtrot/art/archive/sprite-commission/review/straight.png)

### straight_2x.png

![straight_2x.png](../assets/7b/7ba03edd55a0fe4597aa6a863eae92f08d932a41bea74651f882022e6509f5e7.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/review/straight_2x.png](../../versions/foxtrot/art/archive/sprite-commission/review/straight_2x.png)

### up_to_left.png

![up_to_left.png](../assets/2f/2fbacfce01849444826f5ce3723beff473a7776c10d389460c7212c9572181a4.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/review/up_to_left.png](../../versions/foxtrot/art/archive/sprite-commission/review/up_to_left.png)

### up_to_right.png

![up_to_right.png](../assets/7e/7e8ef3c93f78bcbb8d201acce1295ddee0fa2f3fcb3739d8f263f343c7438c94.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/review/up_to_right.png](../../versions/foxtrot/art/archive/sprite-commission/review/up_to_right.png)

### body_strip.png

![body_strip.png](../assets/0e/0edafdd659556e596b52c603d09cf555316a7be5cad9d4c544c8a046751b05bd.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/body_strip.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/body_strip.png)

### straight_down.png

![straight_down.png](../assets/a8/a87ba63eacd1f79f273894e2a3dd364eae3a132e8faf39f61f199b6b806f5369.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/straight_down.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/straight_down.png) · [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_left_to_down_03.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_left_to_down_03.png) · [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_right_to_down_03.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_right_to_down_03.png)

### straight_left.png

![straight_left.png](../assets/bf/bf565f5518dbbf250d6ff4bc507a144514bd5d4d8a327d6042df7d2b67d57835.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/straight_left.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/straight_left.png) · [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_down_to_left_03.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_down_to_left_03.png) · [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_up_to_left_03.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_up_to_left_03.png)

### straight_right.png

![straight_right.png](../assets/4b/4bfbbdd34a94d27ef379884feaab385db98b937ffa1ae49f83829582d1099b20.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/straight_right.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/straight_right.png) · [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_down_to_right_03.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_down_to_right_03.png) · [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_up_to_right_03.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_up_to_right_03.png)

### straight_up.png

![straight_up.png](../assets/0c/0cf5bc2822696b041e1f392d9289e80280e7e48981bcac84b82052a3f72ea835.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/straight_up.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/straight_up.png) · [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_left_to_up_03.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_left_to_up_03.png) · [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_right_to_up_03.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_right_to_up_03.png)

### turn_down_to_left_01.png

![turn_down_to_left_01.png](../assets/d2/d2ac1e302357d0ec8605d1a6ab20ade73ffacdd00785d22326f33503e9c97055.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_down_to_left_01.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_down_to_left_01.png)

### turn_down_to_left_02.png

![turn_down_to_left_02.png](../assets/03/030d0bae89b40ba5e89e497873a6d944385cf9e93642c03d8c225ff0078214af.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_down_to_left_02.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_down_to_left_02.png)

### turn_down_to_right_01.png

![turn_down_to_right_01.png](../assets/b0/b082baf7c7d474a5b5fe83a0b090ab83112ba8aa7cbdc87cf24992eee74fe1a4.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_down_to_right_01.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_down_to_right_01.png)

### turn_down_to_right_02.png

![turn_down_to_right_02.png](../assets/43/43a03b84cfd2e9340a44a00e9d555e3008210c7ce239777e307c9f12b4fd75aa.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_down_to_right_02.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_down_to_right_02.png)

### turn_left_to_down_01.png

![turn_left_to_down_01.png](../assets/5c/5c5a7871cd00cebd2f3f9a1a9ce530649005873fcfed8fad99f678d7abf21059.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_left_to_down_01.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_left_to_down_01.png)

### turn_left_to_down_02.png

![turn_left_to_down_02.png](../assets/e1/e1f9497c0f9f2520aa59c75f78928fe86952ddb218bae52cb00bd628cfaef5d1.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_left_to_down_02.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_left_to_down_02.png)

### turn_left_to_up_01.png

![turn_left_to_up_01.png](../assets/60/60a5db807b91f799927a29b9f96b1efff91b08ebc9685a91126fc6b653aed662.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_left_to_up_01.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_left_to_up_01.png)

### turn_left_to_up_02.png

![turn_left_to_up_02.png](../assets/63/630fc647a268bdcf095d2edb91bca5d992e59d4b41fae93a0092e68790557103.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_left_to_up_02.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_left_to_up_02.png)

### turn_right_to_down_01.png

![turn_right_to_down_01.png](../assets/b8/b8172715c78210961b8f1e41ba495cb079a00a4742accfe8db0b79aee026be85.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_right_to_down_01.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_right_to_down_01.png)

### turn_right_to_down_02.png

![turn_right_to_down_02.png](../assets/5c/5cb134ad2243498ce8cb1674b0a40099e6d9453cb8f4055a7970e3cb884d37df.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_right_to_down_02.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_right_to_down_02.png)

### turn_right_to_up_01.png

![turn_right_to_up_01.png](../assets/c4/c4fef52930d9237862a04c6eb93dd98c5acb3b65da47bbb5db0fb7712cb352c1.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_right_to_up_01.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_right_to_up_01.png)

### turn_right_to_up_02.png

![turn_right_to_up_02.png](../assets/db/db965c863d117ad8e6db2c221cc18a31b0aa7c286f59ae3af398c0c93ad36a76.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_right_to_up_02.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_right_to_up_02.png)

### turn_up_to_left_01.png

![turn_up_to_left_01.png](../assets/a8/a81d5f467993027786fc90a0d0fc5019f7df4995a44e2a98ee8075a4750dcfdc.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_up_to_left_01.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_up_to_left_01.png)

### turn_up_to_left_02.png

![turn_up_to_left_02.png](../assets/92/9267de2e5923e5ea73c54e79ad81296515c90594dde7af2fe05cf8c3622ca550.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_up_to_left_02.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_up_to_left_02.png)

### turn_up_to_right_01.png

![turn_up_to_right_01.png](../assets/e5/e5b3d5834038b8f39e8fdb289cf65e09cbe47e6268f781d8d90091123a9267f7.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_up_to_right_01.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_up_to_right_01.png)

### turn_up_to_right_02.png

![turn_up_to_right_02.png](../assets/a0/a0fbb512dc6c09cdefb717f0158e3940bed8a68f2dd835346eb42333dc12054b.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_up_to_right_02.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/heads/turn_up_to_right_02.png)

### tail.png

![tail.png](../assets/37/37f5e595678bcf3009d242d2e229599c9dff6257d673852b870ce83a1ab4b5d9.png)

Live source: [versions/foxtrot/art/archive/sprite-commission/runtime/tail.png](../../versions/foxtrot/art/archive/sprite-commission/runtime/tail.png)

### straight_down.png

![straight_down.png](../assets/14/141261f074153d7177a72c5637eae018142682833e2670a273e6d0f539259f77.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/full/straight_down.png](../../versions/foxtrot/art/archive/sprite-delivery/full/straight_down.png)

### straight_left.png

![straight_left.png](../assets/09/09918da4a5442a025869efdc132f3862c093663be7241731b65373ced745684a.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/full/straight_left.png](../../versions/foxtrot/art/archive/sprite-delivery/full/straight_left.png) · [versions/foxtrot/art/archive/sprite-delivery/review/assembly_straight_raw.png](../../versions/foxtrot/art/archive/sprite-delivery/review/assembly_straight_raw.png)

### straight_right.png

![straight_right.png](../assets/08/089f0db7dd86a213e1a6d8b3797acaf87dceb0117e596d087681a1cec6090ead.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/full/straight_right.png](../../versions/foxtrot/art/archive/sprite-delivery/full/straight_right.png)

### straight_up.png

![straight_up.png](../assets/1d/1de0b4a43d8cea6964f7a998b37121f43d4761ff4df992415c0eafeedde54468.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/full/straight_up.png](../../versions/foxtrot/art/archive/sprite-delivery/full/straight_up.png)

### turn_down_to_left_01.png

![turn_down_to_left_01.png](../assets/47/47934d8684e2c3edcceb9a6192660fdef384607d064c7aab339fc32c7961bedd.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/full/turn_down_to_left_01.png](../../versions/foxtrot/art/archive/sprite-delivery/full/turn_down_to_left_01.png)

### turn_down_to_left_02.png

![turn_down_to_left_02.png](../assets/7d/7d7dae52fac709ad5006808ee26adf8cc19ac52e36f7ce338903a6f148ac114c.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/full/turn_down_to_left_02.png](../../versions/foxtrot/art/archive/sprite-delivery/full/turn_down_to_left_02.png) · [versions/foxtrot/art/archive/sprite-delivery/review/assembly_tight_turn_raw.png](../../versions/foxtrot/art/archive/sprite-delivery/review/assembly_tight_turn_raw.png)

### turn_down_to_left_03.png

![turn_down_to_left_03.png](../assets/37/3765648730dcd5eb28bb2ef27f0e6ead8f21b0a995c194f13e5373e116549e51.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/full/turn_down_to_left_03.png](../../versions/foxtrot/art/archive/sprite-delivery/full/turn_down_to_left_03.png)

### assembly_straight_outlined.png

![assembly_straight_outlined.png](../assets/c2/c2d1d4582ea09942eb6ee450e1e82afc2d083cfe2ab8ceec1da8065b940d8af9.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/review/assembly_straight_outlined.png](../../versions/foxtrot/art/archive/sprite-delivery/review/assembly_straight_outlined.png)

### assembly_tight_turn_outlined.png

![assembly_tight_turn_outlined.png](../assets/13/13b4fcd9a1ff8d50748d52e5582d33578ba2545f2b3d41e107103bb870af967e.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/review/assembly_tight_turn_outlined.png](../../versions/foxtrot/art/archive/sprite-delivery/review/assembly_tight_turn_outlined.png)

### attachment_guide.png

![attachment_guide.png](../assets/cf/cf2f0b6b343d7d6f48a0a0bb73ea02ce9aaaefd5c1eeb9dac51db1c04e24f7fa.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/review/attachment_guide.png](../../versions/foxtrot/art/archive/sprite-delivery/review/attachment_guide.png)

### down_to_left.png

![down_to_left.png](../assets/fe/fecdbea3b886556dd4c392d2ba583a50d0413d439b777a6b15bb4dbba4fee160.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/review/down_to_left.png](../../versions/foxtrot/art/archive/sprite-delivery/review/down_to_left.png)

### straight.png

![straight.png](../assets/26/2647b2f5c0685e65e63e3b7b00bf80d3906a4b2cde159f7daa93b9a113b383dd.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/review/straight.png](../../versions/foxtrot/art/archive/sprite-delivery/review/straight.png)

### straight_2x.png

![straight_2x.png](../assets/1c/1c3a04d5b9b842c5d51abbb743364c7f3e711a6ee964334d0424cebe22c066f2.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/review/straight_2x.png](../../versions/foxtrot/art/archive/sprite-delivery/review/straight_2x.png)

### body_strip.png

![body_strip.png](../assets/78/786adcd352e2a51416b6f75d713ad4ccd84bb2e9d9fdf65f733d55888c4ddf58.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/runtime/body_strip.png](../../versions/foxtrot/art/archive/sprite-delivery/runtime/body_strip.png)

### straight_down.png

![straight_down.png](../assets/bc/bcef667e0e53e5a5c4542fa23ed112eb291c9f37b39eccd57551df38e490d499.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/runtime/heads/straight_down.png](../../versions/foxtrot/art/archive/sprite-delivery/runtime/heads/straight_down.png)

### straight_left.png

![straight_left.png](../assets/4a/4a0064b3926462a523027e0a98dde6d7a9be2bb8b53e2e2f5d7f12f917ff6da7.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/runtime/heads/straight_left.png](../../versions/foxtrot/art/archive/sprite-delivery/runtime/heads/straight_left.png) · [versions/foxtrot/art/archive/sprite-delivery/runtime/heads/turn_down_to_left_03.png](../../versions/foxtrot/art/archive/sprite-delivery/runtime/heads/turn_down_to_left_03.png)

### straight_right.png

![straight_right.png](../assets/d6/d69af133771e37854610b4a267dd6e495bc6cfa491eafa014e9d8c2182d0ddf7.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/runtime/heads/straight_right.png](../../versions/foxtrot/art/archive/sprite-delivery/runtime/heads/straight_right.png)

### straight_up.png

![straight_up.png](../assets/72/72043d8458b0142f77e976ccba98dcb07953e195e928e15c1b1b43c5eb9d0e9e.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/runtime/heads/straight_up.png](../../versions/foxtrot/art/archive/sprite-delivery/runtime/heads/straight_up.png)

### turn_down_to_left_01.png

![turn_down_to_left_01.png](../assets/89/8939c405e82378cf7ebf1d7f4c6f1a36b3449ae7da619115f22f8a16e05af5d0.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/runtime/heads/turn_down_to_left_01.png](../../versions/foxtrot/art/archive/sprite-delivery/runtime/heads/turn_down_to_left_01.png)

### turn_down_to_left_02.png

![turn_down_to_left_02.png](../assets/39/396463da3a62def25df990d84a9d8f427aba91056635e63055c126c1b94e29ae.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/runtime/heads/turn_down_to_left_02.png](../../versions/foxtrot/art/archive/sprite-delivery/runtime/heads/turn_down_to_left_02.png)

### tail.png

![tail.png](../assets/c7/c752853ad449ed6c5ac08538e11cff4a44c13d0569866f470e08e18affbb37a6.png)

Live source: [versions/foxtrot/art/archive/sprite-delivery/runtime/tail.png](../../versions/foxtrot/art/archive/sprite-delivery/runtime/tail.png)

### diagonal-four-panel-comparison.png

![diagonal-four-panel-comparison.png](../assets/66/66a2fc988295e61d84ee0d276f876d23c03ff440b5003a89ce888a9f9da4a8d6.png)

Live source: [versions/foxtrot/art/review/sluice-source-left-down-v1/diagonal-four-panel-comparison.png](../../versions/foxtrot/art/review/sluice-source-left-down-v1/diagonal-four-panel-comparison.png)

### diagonal-pixel-diff.png

![diagonal-pixel-diff.png](../assets/da/da327e283fc29b94b5785a9a012bc688673f259b313f689c9acc86d2a3b03d3f.png)

Live source: [versions/foxtrot/art/review/sluice-source-left-down-v1/diagonal-pixel-diff.png](../../versions/foxtrot/art/review/sluice-source-left-down-v1/diagonal-pixel-diff.png)

### down-four-panel-comparison.png

![down-four-panel-comparison.png](../assets/e2/e204d39cfd1ba442104aa5c4b1693abd842b26ee1fafcc400897388017f2e136.png)

Live source: [versions/foxtrot/art/review/sluice-source-left-down-v1/down-four-panel-comparison.png](../../versions/foxtrot/art/review/sluice-source-left-down-v1/down-four-panel-comparison.png)

### down-pixel-diff.png

![down-pixel-diff.png](../assets/b6/b6f1801ea9bb490650b588c9e7c1c53393c45728cf1cb4657b29421ab8623cd8.png)

Live source: [versions/foxtrot/art/review/sluice-source-left-down-v1/down-pixel-diff.png](../../versions/foxtrot/art/review/sluice-source-left-down-v1/down-pixel-diff.png)

### left-four-panel-comparison.png

![left-four-panel-comparison.png](../assets/89/8923132195e8831ab74c5253f131d958c705ddf247d634e9e30477205fc2d6c4.png)

Live source: [versions/foxtrot/art/review/sluice-source-left-down-v1/left-four-panel-comparison.png](../../versions/foxtrot/art/review/sluice-source-left-down-v1/left-four-panel-comparison.png)

### left-pixel-diff.png

![left-pixel-diff.png](../assets/96/96fff70c827d69e96a7b2a733d1a3a4377e46cf302589e13fe5b0c88f1613cc3.png)

Live source: [versions/foxtrot/art/review/sluice-source-left-down-v1/left-pixel-diff.png](../../versions/foxtrot/art/review/sluice-source-left-down-v1/left-pixel-diff.png)

### tail-clear.png

![tail-clear.png](../assets/9a/9a4ade514deb3f25956c3aa8489d11b44d0ee83a9fe3812bc400dc953042f1fd.png)

Live source: [versions/foxtrot/art/review/sluice-source-left-down-v1/tail-clear.png](../../versions/foxtrot/art/review/sluice-source-left-down-v1/tail-clear.png)

### timeline-frame-40.png

![timeline-frame-40.png](../assets/fe/fed1421d38d567668f6aef2edb24696b2d87046875f662873ae912796666caee.png)

Live source: [versions/foxtrot/art/review/sluice-source-left-down-v1/timeline-frame-40.png](../../versions/foxtrot/art/review/sluice-source-left-down-v1/timeline-frame-40.png)

### diagonal-left-down-reference.png

![diagonal-left-down-reference.png](../assets/e5/e56e194aa4441d0171ab00710989171c415ddb79cc0a9cd285e91193a0c03933.png)

Live source: [versions/foxtrot/art/runtime/sluice-source-milestone-v1/diagonal-left-down-reference.png](../../versions/foxtrot/art/runtime/sluice-source-milestone-v1/diagonal-left-down-reference.png)

## Sources, prompts and reports

- [SKILL.md](../assets/a2/a2fd9bc6b6a26bf5c6fcbf30f4f08c48e3123cf1d162cda88e9eada8495d95ee.md.txt) — [.agents/skills/sinaps-delivery/SKILL.md](../../.agents/skills/sinaps-delivery/SKILL.md)
- [deploy-charlie.yml](../assets/9c/9c0c3491dcc7805f59d9a8242c0589dd4f0cf92da26825945c622b7683682c18.yml) — [.github/workflows/deploy-charlie.yml](../../.github/workflows/deploy-charlie.yml)
- [quality.yml](../assets/4d/4d9a5c0f56e6502a1780a696b4757ffe70dbc0d277cdb6285bdc8d88b547923c.yml) — [.github/workflows/quality.yml](../../.github/workflows/quality.yml)
- [.gitignore](../assets/65/65d84169571b896d8bfb40d581c713fdc0528fd20d4beaf1780a3d024d606cbb) — [.gitignore](../../.gitignore)
- [AGENTS.md](../assets/1e/1e8a62a50d9269ca264e15210e2541ddad4f7f253a9e568e15213f413ab7a012.md.txt) — [AGENTS.md](../../AGENTS.md)
- [CONTRIBUTING.md](../assets/b5/b5e8aca7ef876bc2a9ca7f4115375792c3b2680a2ac4df8dba795fdbe0ce7a39.md.txt) — [CONTRIBUTING.md](../../CONTRIBUTING.md)
- [README.md](../assets/5f/5f6d3277e5c8848c205469303fa97922b444c6f089a326fb39196e7b42c1dac2.md.txt) — [README.md](../../README.md)
- [README.md](../assets/60/60086559d5a763af428ce9f43de453bb695111d9d229bc40328625e08ee08ddd.md.txt) — [art/original-snake-directions-v1/README.md](../../art/original-snake-directions-v1/README.md)
- [README.md](../assets/ed/ed988f445346ec7c76cd0a24d3c324e706761d3f209a66a17708058c24081a5e.md.txt) — [art/raised-head-original-gameplay-v1/README.md](../../art/raised-head-original-gameplay-v1/README.md)
- [0001-evidence-based-delivery.md](../assets/4c/4cad52207941891fd2097218d2ac5b1355374dc1eef1e1184000963602698c64.md.txt) — [docs/decisions/0001-evidence-based-delivery.md](../../docs/decisions/0001-evidence-based-delivery.md)
- [0003-charlie-3d-prototype.md](../assets/91/91fb6d932c97004c361bb59b695cc6c3a06ca173e63b96a7982060b341e868c4.md.txt) — [docs/decisions/0003-charlie-3d-prototype.md](../../docs/decisions/0003-charlie-3d-prototype.md)
- [0004-directional-bandana.md](../assets/89/897e31a29a73a300cd52711b35a82e7da2fb9820aea7646c77fc892dc3ff9bb5.md.txt) — [docs/decisions/0004-directional-bandana.md](../../docs/decisions/0004-directional-bandana.md)
- [AGENTS.md](../assets/86/86bfaf92b08288b6f58b0d7bde8db2b4cbac700c729eb9edd6d265d3673e5143.md.txt) — [history/AGENTS.md](../AGENTS.md)
- [history.py](../assets/0b/0be1b1fc61fabc6dd90bbe0db1b166f1eadb7ad26c6759b146f8df0a320463e6.py) — [history/tools/history.py](../tools/history.py)
- [test_history.py](../assets/b4/b49a717d621ce7d44d28cd09200b8e859c183dbe3782ea9c4fa2918b4a52497c.py) — [history/tools/test_history.py](../tools/test_history.py)
- [README.md](../assets/3c/3c961b69a7a56e42f456edd85914cbe0c9cb870e400aaa3f52a570777f176f37.md.txt) — [versions/README.md](../../versions/README.md)
- [SKILL.md](../assets/c2/c24b71291f35f252462f00d61ec0760310a3a17508ebe3c746492266f0079af9.md.txt) — [versions/epsilon/.agents/skills/sinaps-delivery/SKILL.md](../../versions/epsilon/.agents/skills/sinaps-delivery/SKILL.md)
- [openai.yaml](../assets/ac/acb36227749f10a4f86e9c0ec4eb8866ad3653f4db77e740b7d200bbe6d55f6f.yaml) — [versions/epsilon/.agents/skills/sinaps-delivery/agents/openai.yaml](../../versions/epsilon/.agents/skills/sinaps-delivery/agents/openai.yaml)
- [AGENTS.md](../assets/24/2423b9948a52e6f568872f85cfcf237d5f36907bd56eceacb0969c8908404738.md.txt) — [versions/epsilon/AGENTS.md](../../versions/epsilon/AGENTS.md)
- [ANIMATION-RETROSPECTIVE.md](../assets/1a/1a39fb54c5813094082aab4b38fdfca93233b9eeb28bfd9013ad69fcb71f373e.md.txt) — [versions/epsilon/ANIMATION-RETROSPECTIVE.md](../../versions/epsilon/ANIMATION-RETROSPECTIVE.md)
- [COORDINATION.md](../assets/15/1564d773516263499400d448bb13d391323db2a0abee587c353c27277b68d502.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [FOOD-AND-BIOMES.md](../assets/3d/3d9f0bb7bebe4b96e2ee2134acbab702b629fbea738bec2ca3d6af3037b85f00.md.txt) — [versions/epsilon/FOOD-AND-BIOMES.md](../../versions/epsilon/FOOD-AND-BIOMES.md)
- [PLAN.md](../assets/be/be072f759d237a1404eb4fe9e3ae59843fd06e0ce411ccb4dd0721cfec86bd84.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/4f/4f78311a0af8fd36b7b648eef7f0d9cd2fae0e80f858f3e6ddcdc0aa845e0ba6.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/c2/c270795449fed8f886b62b465d9ca462dca7d07ef275d3d3d53ac1336441b6a1.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [STACK.md](../assets/84/84085f4199eb9052180b0676072d021a2ffa51d7af0111f2d97a7bbc4b503c79.md.txt) — [versions/epsilon/STACK.md](../../versions/epsilon/STACK.md)
- [README.md](../assets/b5/b5b4c0a729fd34708098ec3a80281e0cb174b1d225020c39974bd33c9fdb8199.md.txt) — [versions/epsilon/art/README.md](../../versions/epsilon/art/README.md)
- [README.md](../assets/9d/9dd985b8183bc43804f6506781dbdcd2073ec85958f8a32b301a5601164e36f9.md.txt) — [versions/epsilon/art/previews/round-09-biome-food/README.md](../../versions/epsilon/art/previews/round-09-biome-food/README.md)
- [README.md](../assets/6e/6e0b163683d6d26021c575f58d020475aed57312eba46d40acdb06543abe1c7a.md.txt) — [versions/epsilon/art/previews/round-10-interface/README.md](../../versions/epsilon/art/previews/round-10-interface/README.md)
- [README.md](../assets/06/0624b888a445b4a03d584ef2f33c9aa109760d0dbd8a9a178fdb8411c80fdb56.md.txt) — [versions/epsilon/art/previews/round-11-reference/README.md](../../versions/epsilon/art/previews/round-11-reference/README.md)
- [README.md](../assets/56/56b478ae67ba8713c5d0a833b807133be9d0841219ceda069caf072aff5523d4.md.txt) — [versions/epsilon/art/previews/round-12-coordination/README.md](../../versions/epsilon/art/previews/round-12-coordination/README.md)
- [README.md](../assets/67/678f4aa93deefc3eb0196dc231d7fc0e870161d680706cf8b847ddc5e103967d.md.txt) — [versions/epsilon/art/previews/round-12-coordination/charlie/README.md](../../versions/epsilon/art/previews/round-12-coordination/charlie/README.md)
- [README.md](../assets/a9/a9df6bb81cc6a17627cf0b4055ee52577da5ad91e1401aa1a6c0731636a2c09f.md.txt) — [versions/epsilon/art/previews/round-13-directional/README.md](../../versions/epsilon/art/previews/round-13-directional/README.md)
- [README.md](../assets/70/70e23f23d9fa26fa7f37f4301c2b7e771c92bceb3d652d79fb47c249d05ace5f.md.txt) — [versions/epsilon/art/previews/round-14-arena/README.md](../../versions/epsilon/art/previews/round-14-arena/README.md)
- [README.md](../assets/9f/9f1b6a41e3676ce644fb76a239748fb0fdade921076d5d989dbd970340c3a270.md.txt) — [versions/epsilon/art/previews/round-17-arena/canopy-v2/README.md](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/README.md)
- [README.md](../assets/1c/1c4dcc96091d6efde0a902310618ccbe2dc6f2ad44ada9984d2561e197f2fcc1.md.txt) — [versions/epsilon/art/previews/round-17-arena/reference-pose/README.md](../../versions/epsilon/art/previews/round-17-arena/reference-pose/README.md)
- [README.md](../assets/f5/f510d2bc4996758e625acf51cb75f9dc18f4b8ff0c0b1aee66e7cf30f4b380db.md.txt) — [versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/README.md](../../versions/epsilon/art/previews/round-17-arena/wall-shadow-v11/README.md)
- [README.md](../assets/d1/d1dd6d78553bf39ec6d0322b1f93a580e365a155c847b0f7e045c73a95734909.md.txt) — [versions/epsilon/art/previews/round-18-motion/README.md](../../versions/epsilon/art/previews/round-18-motion/README.md)
- [README.md](../assets/9a/9a0453ef57bf6ccee9d6ec5191421f7fc82231393344dd1171a13dc1751c371e.md.txt) — [versions/epsilon/art/previews/round-19-preproduction/README.md](../../versions/epsilon/art/previews/round-19-preproduction/README.md)
- [README-exploratory.md](../assets/8d/8d162fe89f2b3bcee21586c808b0293c8745c0fffe8ff81e2ba3ad6cef97db07.md.txt) — [versions/epsilon/art/previews/round-19-preproduction/food/README-exploratory.md](../../versions/epsilon/art/previews/round-19-preproduction/food/README-exploratory.md)
- [README-initial.md](../assets/01/010a36c589915be47018c064dec0d10f02ae16b71afb78f83af58548a735e260.md.txt) — [versions/epsilon/art/previews/round-19-preproduction/food/README-initial.md](../../versions/epsilon/art/previews/round-19-preproduction/food/README-initial.md)
- [README.md](../assets/49/49e0ed11484abf91dbb30cb2700c6148435382d714d064c2c7e9c466ca311f61.md.txt) — [versions/epsilon/art/previews/round-19-preproduction/mechanisms/README.md](../../versions/epsilon/art/previews/round-19-preproduction/mechanisms/README.md)
- [README.md](../assets/c5/c5ae64c47cafdf1daeb5d183b2d098361af4d33c2824be01ebb6cbb47910b2eb.md.txt) — [versions/epsilon/art/previews/round-19-web-proof/README.md](../../versions/epsilon/art/previews/round-19-web-proof/README.md)
- [pixel-comparison.json](../assets/e6/e68926a26377129e049b2f1c180d43ad9a8dd11808fad9ede88b7cef9a31eee8.json) — [versions/epsilon/art/previews/round-19-web-proof/v1/pixel-comparison.json](../../versions/epsilon/art/previews/round-19-web-proof/v1/pixel-comparison.json)
- [README.md](../assets/1a/1accc42554ea56e9f982a157d38f431aa6d34f612f37bfe81efca2d626ab64b6.md.txt) — [versions/epsilon/art/previews/round-21-snake-v2/README.md](../../versions/epsilon/art/previews/round-21-snake-v2/README.md)
- [README.md](../assets/03/03cae70f93962168c0e8fef8313cb948de8a6347145f909fda2a3f2246e9baed.md.txt) — [versions/epsilon/art/previews/round-21-snake-v3/README.md](../../versions/epsilon/art/previews/round-21-snake-v3/README.md)
- [README.md](../assets/79/79cf82b95c3c6cde91f4747b834da08b0f825c8787ed8b35f9be6ff20ea78e5b.md.txt) — [versions/epsilon/art/previews/round-21-snake/README.md](../../versions/epsilon/art/previews/round-21-snake/README.md)
- [README.md](../assets/62/62fe6d8b3ade63e6243439a10b5e402f42d24a320736c416d1d04b5a056b7032.md.txt) — [versions/epsilon/art/previews/round-22-snake-turn-fit/README.md](../../versions/epsilon/art/previews/round-22-snake-turn-fit/README.md)
- [README.md](../assets/96/96efe9a01397d7a034137c35b19c390e83a9caba02397098b6e2b15c8106fcf5.md.txt) — [versions/epsilon/art/previews/round-23-portal-warp/README.md](../../versions/epsilon/art/previews/round-23-portal-warp/README.md)
- [stone-preservation-v1.json](../assets/78/7882716c7fa9e764130ce7a8558a4f3576aeeab896da885d8f7ddf9aa6c296d7.json) — [versions/epsilon/art/previews/round-23-portal-warp/stone-preservation-v1.json](../../versions/epsilon/art/previews/round-23-portal-warp/stone-preservation-v1.json)
- [README.md](../assets/01/01da87dde5950a0d7ab091a86289511469f91b22df6fd752cb63ddab50c30e9d.md.txt) — [versions/epsilon/art/previews/round-24-snake-continuity/README.md](../../versions/epsilon/art/previews/round-24-snake-continuity/README.md)
- [README.md](../assets/c2/c2fc98a1876449094ff9a76f4a45bd773d636b93aea7935e30a58e4b5fd129ef.md.txt) — [versions/epsilon/art/previews/round-25-snake-head-turn/README.md](../../versions/epsilon/art/previews/round-25-snake-head-turn/README.md)
- [README.md](../assets/3a/3a6d21202c0c8b23ed5409e446c130500e11bd02001252a2acaf10b4ec5d14e3.md.txt) — [versions/epsilon/art/previews/round-26-snake-heads/README.md](../../versions/epsilon/art/previews/round-26-snake-heads/README.md)
- [README.md](../assets/fc/fc0d0f0e6194d4103ed7dc2e23f3c84ce8cb2c26f74ccd6af01158705155eabf.md.txt) — [versions/epsilon/art/previews/round-27-snake-collar/README.md](../../versions/epsilon/art/previews/round-27-snake-collar/README.md)
- [README.md](../assets/ed/edfdd4c0aade61472d4c587a60d6a38eaf9478cee3713404f2e73352a4f8524b.md.txt) — [versions/epsilon/art/previews/round-28-bandana/README.md](../../versions/epsilon/art/previews/round-28-bandana/README.md)
- [README.md](../assets/5a/5aa6525a88ef23f23e60061d9d7162aa6f48eee40d20fa99a797269b4061d424.md.txt) — [versions/epsilon/art/previews/round-29-rear-join/README.md](../../versions/epsilon/art/previews/round-29-rear-join/README.md)
- [README.md](../assets/de/deb385482784cf44c5f0de22675ebb8852c2362785cd63d31b6bd258eb3b0e71.md.txt) — [versions/epsilon/art/previews/round-30-skull-collar/README.md](../../versions/epsilon/art/previews/round-30-skull-collar/README.md)
- [README.md](../assets/69/698798c2a41888f08dc8423d133d678282821994403108d1eaecbcd6aa10676d.md.txt) — [versions/epsilon/art/previews/round-31-front-seam/README.md](../../versions/epsilon/art/previews/round-31-front-seam/README.md)
- [README.md](../assets/5f/5f33fde16d5e14e1f87822bfa6ec7264cc35ffeba0f2711b4c6aea67c3773ba1.md.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/README.md](../../versions/epsilon/art/previews/round-32-head-locked-bandana/README.md)
- [README.md](../assets/13/13e6e6fbb94fc82a296863470f9da767456db26b16693b52bcbe9ff52abed3e8.md.txt) — [versions/epsilon/art/previews/round-33-bandana-master/README.md](../../versions/epsilon/art/previews/round-33-bandana-master/README.md)
- [README.md](../assets/07/0774efe89153fdbfebae89b4917c0e25e090930fb1ce01f25a19b79c37833bcf.md.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/README.md](../../versions/epsilon/art/previews/round-34-neck-shoulder/README.md)
- [README.md](../assets/ef/efadf6a22aa067a41b3dac44bb5664dcbf74f273034e4a0cdda559e9d45b035b.md.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/README.md](../../versions/epsilon/art/previews/round-37-belly-jaw/README.md)
- [README.md](../assets/3c/3c7f6bdd7638d52504611a94268991f78f9f33b2c198a878b7bf459be435b5d1.md.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/README.md](../../versions/epsilon/art/previews/round-38-charlie-3d/README.md)
- [appearance-v2.md](../assets/bc/bcfb2d3ca093a3d556e6a915f8675da9141a6988af8ff56283033956bfd9cdc0.md.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/appearance-v2.md](../../versions/epsilon/art/previews/round-38-charlie-3d/appearance-v2.md)
- [README.md](../assets/c5/c57da0bfd8e813651678960078cb753af0a1bf388ffff3ce303739480e1616e3.md.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/README.md](../../versions/epsilon/art/previews/round-39-charlie-artwork/README.md)
- [README.md](../assets/f6/f65f792fa3d9656b721f89d4d597888e0748768386b60c093a5a177ca874d802.md.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/README.md](../../versions/epsilon/art/previews/round-40-charlie-2d-master/README.md)
- [delivery-source-sha256-v3.json](../assets/b7/b780e845a340a6ee64c99bb34f9943a834b56a8f4f51e8a7751acf083e2e0a64.json) — [versions/epsilon/art/previews/round-40-charlie-2d-master/delivery-source-sha256-v3.json](../../versions/epsilon/art/previews/round-40-charlie-2d-master/delivery-source-sha256-v3.json)
- [frame-archives-v3.json](../assets/8c/8cfb460e37d16017eac61b68fd019694f1ba751f05c5eed3d1ec4858a705bc9b.json) — [versions/epsilon/art/previews/round-40-charlie-2d-master/frame-archives-v3.json](../../versions/epsilon/art/previews/round-40-charlie-2d-master/frame-archives-v3.json)
- [README.md](../assets/44/44eae63d1052447511c6d195b4c1b73056860e5aa7faa84913a3203ccbbe96f2.md.txt) — [versions/epsilon/art/previews/round-41-charlie-head-attitude/README.md](../../versions/epsilon/art/previews/round-41-charlie-head-attitude/README.md)
- [preserved-source-check-v1.json](../assets/c3/c34b2df579d0666a4efc4d98db7568281bf86fc5e7ad953e00b4eba01135a2f7.json) — [versions/epsilon/art/previews/round-41-charlie-head-attitude/preserved-source-check-v1.json](../../versions/epsilon/art/previews/round-41-charlie-head-attitude/preserved-source-check-v1.json)
- [README.md](../assets/ae/ae427f9ccca63feb298ca05cb836e557c70ab7b8e1f45eb89971603d1b450823.md.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/README.md](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/README.md)
- [frame-archives-final-v6.json](../assets/97/9706c13bc86f4b59be22a7fa94b6d4806fadbf8a46feab54be15623ca7047daa.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/frame-archives-final-v6.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/frame-archives-final-v6.json)
- [independent-source-sha256-v4-after.json](../assets/12/124f1fc9ae9e9f87eec79940bac303dc67ce24a8b55e2f6faea24d3301d33988.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v4-after.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v4-after.json)
- [independent-source-sha256-v4-before.json](../assets/29/29da7094e263a130b2e6e87b42c5068de82d8fb3bff44daf9ecf4c5b3f589330.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v4-before.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v4-before.json)
- [independent-source-sha256-v6-after.json](../assets/07/072e2758fbd49e6f1362aa027ccafb750138a257f6b021454cd46b951084c2fe.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v6-after.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v6-after.json)
- [independent-source-sha256-v6-before.json](../assets/a3/a3edc6b70f7c688b1f3e7acec0dc2b1ebc32a09873306707225a23512a54d61a.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v6-before.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v6-before.json)
- [independent-visual-review-v2.json](../assets/53/5314d827f7e4489105f90cce79ca71681aa7b7cf2feba9b31433c2f02ab28ebf.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-visual-review-v2.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-visual-review-v2.json)
- [independent-visual-review-v6.json](../assets/a9/a91af1979c632aa42cc82b7a0b88ea2f3db2e682b839a481cdba72e796747f7f.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-visual-review-v6.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-visual-review-v6.json)
- [preserved-sources-final-v6.json](../assets/63/638a967ec44215b1798d5858a2fb0c1af4ae38cff1e5ff08674d2a2e3adb48d7.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/preserved-sources-final-v6.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/preserved-sources-final-v6.json)
- [frame-archive-v1.json](../assets/14/1468359e0256723faacd4dfec7610d513c25bb0fd77e74a8c661342e8a3e53c6.json) — [versions/epsilon/art/previews/round-43-charlie-head-led/frame-archive-v1.json](../../versions/epsilon/art/previews/round-43-charlie-head-led/frame-archive-v1.json)
- [preserved-sources-v1.json](../assets/c3/c3db42c14b34cbda59f52dd3e7dc6d293feeac0fc81d52ed5e2a86135d9c07c8.json) — [versions/epsilon/art/previews/round-43-charlie-head-led/preserved-sources-v1.json](../../versions/epsilon/art/previews/round-43-charlie-head-led/preserved-sources-v1.json)
- [review-baseline-v1.json](../assets/82/827119e877e50332c5bdeb575942aeab42411e3fb8ff0d797b42516644f3adf5.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-baseline-v1.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-baseline-v1.json)
- [review-material-checks-v1.json](../assets/17/17f071212ccffe113a678f1a106e84134121fe588434ce02ac4f240cddbd2a80.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v1.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v1.json)
- [review-material-checks-v2.json](../assets/2b/2b044d79050167f29bfef00a7b92b7236b694701c46e7cc6c42b4b15cd0cce17.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v2.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v2.json)
- [review-material-checks-v3.json](../assets/24/24b6c835c1361cf1bd9adbbb9231e66547991881f18f299d8ad9909723600ef1.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v3.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v3.json) · [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v4.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v4.json)
- [review-preservation-v1.json](../assets/aa/aa1cb3f230deb11ebc9b3073f8849402564da1e860b9e7083e5eb981c346d656.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-preservation-v1.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-preservation-v1.json)
- [art-reference-review-v1.json](../assets/55/557730983ca841e87ffaba3175c582a79cee8b65554e4234d7782e7e0605b069.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/art-reference-review-v1.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/art-reference-review-v1.json)
- [cohesion-regression-checks-source-restored-v1.json](../assets/96/965c5c185fa49098fda0d9961836c8d26740ae2fba384b002b9ef132f8d43fe9.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/cohesion-regression-checks-source-restored-v1.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/cohesion-regression-checks-source-restored-v1.json)
- [review-preservation-v1.json](../assets/e6/e6b86999527d9fdf6b8889de546ea772047b7a20525505ff9a412da0b6d1bd4e.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-preservation-v1.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-preservation-v1.json)
- [review-visual-v2.json](../assets/98/98cf5ea3dee2f375902d13ad47afa549475604154f533dfbd9b1883b909e3fad.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-visual-v2.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-visual-v2.json)
- [review-visual-v4.json](../assets/1d/1d1337e15c1a02224c2510eb9e8d30a1e7282a8a2a44d1a0c45e14b16da38fac.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-visual-v4.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-visual-v4.json)
- [direction-diagnosis-v1.json](../assets/e5/e58f9ff2e0f257af3a5395a9697e141c59edc3b6dbd6bf504a465530d1434c12.json) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-diagnosis-v1.json](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-diagnosis-v1.json)
- [review-preservation-v1.json](../assets/55/55b725fd74e714c0c5b776ebed04c81e7939811de2e0126864c77fb565c32557.json) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/review-preservation-v1.json](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/review-preservation-v1.json)
- [review-preservation-v1.json](../assets/8e/8e941d6fccf2ee20c6b57c30de39956bf14c14aff3406a7f26acf6e6cc0837d8.json) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-preservation-v1.json](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-preservation-v1.json)
- [review-visual-v1.json](../assets/ec/ecc05d9417456207112a47b5e04986c1bfd6749aaa750907e4d9a43aa8c1c6fc.json) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-visual-v1.json](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-visual-v1.json)
- [README.md](../assets/80/802b677f769e9e03b94ceff5da805f4c0775658d21ed979e368353273bc1336a.md.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/README.md](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/README.md)
- [preservation-v5.json](../assets/20/20fec274b20c448e613280a6fc2ea2e24d2eca3f0e5ff0eefe574845b27d461b.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/preservation-v5.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/preservation-v5.json)
- [README.md](../assets/b9/b9a5d5420a6f8abc8a3ac2e4bc23c235ad7088a0a47e06a43d911b518102ae85.md.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/README.md](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/README.md)
- [preservation-v2.json](../assets/23/23d342f24e16787378dd2397bff0d398eebfd33c801675a071d246aadc6d5571.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/preservation-v2.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/preservation-v2.json)
- [README.md](../assets/89/892742a3f0503de8820d11b617685c4bd427f53480edecf8ff96212b101e5166.md.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/README.md](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/README.md)
- [diagnosis-source-preservation-v1.json](../assets/e8/e8ac23daf2843f3cd9c798f8edb19dcc795f7e8934851b6ac03e51b6cb2e25a5.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-preservation-v1.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-preservation-v1.json)
- [diagnosis-summary-v1.json](../assets/65/656a20f489de522db35ee4fe934f8fc5777b0bbb06d4f6ef11779252ae68badc.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-summary-v1.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-summary-v1.json)
- [preservation-v2.json](../assets/75/751f7d6432b8a995b8d7056cebaefb0947f5c6ef8fdaa77ba5c77ba81f52332c.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/preservation-v2.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/preservation-v2.json)
- [README.md](../assets/51/5156e5a9cd4105e5801659a02ab280a2ecead288aa09329dfd381cedcbfc7eea.md.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/README.md](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/README.md)
- [preservation-v1.json](../assets/bb/bb6b7266f24513355cd3520702919c2651059f328995c391ad100b2b05496725.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/preservation-v1.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/preservation-v1.json)
- [review-visual-v2.json](../assets/da/dac949d244d247bc1a3d07f6f83d46d98ea50951ef08b11de2036dd136c91674.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-visual-v2.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-visual-v2.json)
- [README.md](../assets/78/7824833b4e09c4d42913b7681b8f5f6e35a9e06e7a00c6590dff7c592a396ca7.md.txt) — [versions/epsilon/art/previews/round-52-charlie-map/README.md](../../versions/epsilon/art/previews/round-52-charlie-map/README.md)
- [pack-probe-helper-v1.gd](../assets/e5/e591fbf0bf91b92258ec1c9be8593f2383f461997fc4c9c7431fac54ebdced6a.gd) — [versions/epsilon/art/previews/round-52-charlie-map/pack-probe-helper-v1.gd](../../versions/epsilon/art/previews/round-52-charlie-map/pack-probe-helper-v1.gd)
- [preservation-v1.json](../assets/aa/aae51e5d6300151bc12e5aa14de058354bc6b45fa3392c689a2259748c76c7ef.json) — [versions/epsilon/art/previews/round-52-charlie-map/preservation-v1.json](../../versions/epsilon/art/previews/round-52-charlie-map/preservation-v1.json)
- [preservation-v3.json](../assets/a5/a5671ba1690283c6b07fb5f9d92198f8392e00591b83e5db7a59a466b5a4f8f5.json) — [versions/epsilon/art/previews/round-52-charlie-map/preservation-v3.json](../../versions/epsilon/art/previews/round-52-charlie-map/preservation-v3.json)
- [protected-source-check-v2.json](../assets/08/08a991874a468ee1bc1b0900ecb95b7c36a03b9ecf8ea2826459ff1e4e3e6da2.json) — [versions/epsilon/art/previews/round-53-charlie-grounded-tail/protected-source-check-v2.json](../../versions/epsilon/art/previews/round-53-charlie-grounded-tail/protected-source-check-v2.json)
- [preservation-v3.json](../assets/05/05962df82fd9b759e610852a1f345982bd16510b9788d01a6a3a86031dd2d0db.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/preservation-v3.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/preservation-v3.json)
- [preservation-v4.json](../assets/e8/e8965c95dc63d511dde62f6fa72e353dc9beb768a0afdd464b8d0b61437264ab.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/preservation-v4.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/preservation-v4.json)
- [review-checks-v2.json](../assets/b1/b1e42f3f87672413b29c8a26f2c0f63abcb60bcb0d124bcca9ac3a7e463662c9.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v2.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v2.json) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v3.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v3.json)
- [review-checks-v4.json](../assets/7e/7e46a6938eabb1e7da4bfe9aa4b9f19242bc819126a0dbcd07349bfc9f5b3ac4.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v4.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v4.json)
- [README.md](../assets/59/595fee132f9fd199abadd4d8580dd1d40253bfd7e25b34f51b55197ee5da6975.md.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/README.md](../../versions/epsilon/art/previews/round-54-charlie-outline/README.md)
- [capture-trial-v1.gd](../assets/40/403fe116058729f5d79ae14310b6d0138670a173604f4947ce9a3e045c7c8ef3.gd) — [versions/epsilon/art/previews/round-54-charlie-outline/capture-trial-v1.gd](../../versions/epsilon/art/previews/round-54-charlie-outline/capture-trial-v1.gd)
- [preservation-v1.json](../assets/b1/b10745c73f180eb1a42f313545a4cce15142d49f1d089f0219ea31365ecf455c.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/preservation-v1.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/preservation-v1.json)
- [review-checks-v1.json](../assets/d3/d37f770b7adf60a7f839baab6d8637666614baaaf523fea620d7cc77191a88b1.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-checks-v1.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-checks-v1.json)
- [review-checks-v2.json](../assets/f8/f881597a53b539081f40557466cdfe997b42eab590602f3e13f9088dee3ca326.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-checks-v2.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-checks-v2.json)
- [review-checks-v3.json](../assets/27/272b102eb2381c092b3b502f6f555d3e7c7f03a72431a168722d69bd507e7a68.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/review-checks-v3.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/review-checks-v3.json)
- [trial2-capture-directory.json](../assets/28/281b2d3e42c944a045e3e7a103642934c2f4ed4cfbe1bcbab6667f2bd29c8c51.json) — [versions/epsilon/art/previews/round-54-charlie-shadow-style/trial2-capture-directory.json](../../versions/epsilon/art/previews/round-54-charlie-shadow-style/trial2-capture-directory.json)
- [protected-art-check-v3.json](../assets/fa/fa4a7ccdb1c0ece5c44f70ffcfae2b54403e01f1edccd31d67d6dc87819e88f7.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/protected-art-check-v3.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/protected-art-check-v3.json)
- [source-check-all-baseline-v3.json](../assets/22/220edb7d2d3e68d02f74b01a867371e03a27905d292610ee71d01084d8978677.json) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/source-check-all-baseline-v3.json](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/source-check-all-baseline-v3.json)
- [review-checks-v1.json](../assets/79/794a93559003f9f8cc97daac2717cb4ab1025a0a45127f3498d93e3f0535d893.json) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-checks-v1.json](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-checks-v1.json)
- [README.md](../assets/4a/4a682279435d8d2af9dac1e57729168e6ac56e6b915590117a5e1c2e58dde85f.md.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/README.md](../../versions/epsilon/art/previews/round-55-whole-snake-outline/README.md)
- [protected-source-v1.json](../assets/c7/c7efad0af6819cb49f0268f32ebfb363fcd68b01e95ca9b7108d6209e002e3b7.json) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/protected-source-v1.json](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/protected-source-v1.json)
- [README.md](../assets/1a/1aad5740d7b7f1e2a28561967e86a23e6278c8647f8667f12d32a7bb21208737.md.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/README.md](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/README.md)
- [check_protected_sources.py](../assets/99/99526034c777916f218ade88d1c7f461de0e562401cb3a9be835d2091a605388.py) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/check_protected_sources.py](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/check_protected_sources.py)
- [protected-sources-v3.json](../assets/f6/f6e8610156bef2d064ba577caf8b5a49266a26f56bc047d80d01fecd8c60c921.json) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/protected-sources-v3.json](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/protected-sources-v3.json)
- [pack-probe-v1.gd](../assets/a2/a274b2ba2e3b86e677a13a092c0bf4c895fcc4c572cc4235538b6365a5cb87d8.gd) — [versions/epsilon/art/previews/round-57-charlie-bandana/pack-probe-v1.gd](../../versions/epsilon/art/previews/round-57-charlie-bandana/pack-probe-v1.gd)
- [pack-probe.gd](../assets/1d/1d7918b999efa473067b9fb1493bd3f29e64faac1facc35c2dc24eb7a47b17bb.gd) — [versions/epsilon/art/previews/round-57-charlie-bandana/pack-probe.gd](../../versions/epsilon/art/previews/round-57-charlie-bandana/pack-probe.gd)
- [protected-sources-v1.json](../assets/96/9666e16d29cc8943035452984ddf0ba976277f4f89a5d745157cbacfbbc80ebd.json) — [versions/epsilon/art/previews/round-57-charlie-bandana/protected-sources-v1.json](../../versions/epsilon/art/previews/round-57-charlie-bandana/protected-sources-v1.json)
- [archive-frames.py](../assets/3f/3f3db3256ce44b13f25d9a16031b04e9f0ad3965e5af2143ed4924c08da932fa.py) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/archive-frames.py](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/archive-frames.py)
- [protected-source-v1.json](../assets/22/22a588a14fcca4a9ce907dde9ffd727ddec07cd2a11ba73a131a9b0a8c201a34.json) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/protected-source-v1.json](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/protected-source-v1.json)
- [pack-probe.gd](../assets/57/57a6858017eea7d61426b5d3f0d1fb8f0afad4bd7c95de029b39727492631eda.gd) — [versions/epsilon/art/previews/round-58-charlie-bandana/pack-probe.gd](../../versions/epsilon/art/previews/round-58-charlie-bandana/pack-probe.gd)
- [artifact-checks-v1.json](../assets/3b/3b14eaaab0e8b69bdff78ce45d1c3cb042bf78bac001dbcd07228ea51c318b66.json) — [versions/epsilon/art/previews/round-59-bandana-masters/artifact-checks-v1.json](../../versions/epsilon/art/previews/round-59-bandana-masters/artifact-checks-v1.json)
- [artifact-checks-v2.json](../assets/a7/a793a87043cc59a6cdea9ae1dc208b9f0804267b6328a1998f29487461168d21.json) — [versions/epsilon/art/previews/round-59-bandana-masters/artifact-checks-v2.json](../../versions/epsilon/art/previews/round-59-bandana-masters/artifact-checks-v2.json)
- [README.md](../assets/21/2131cf69db5855e99212e43e7248fbb52fce31b6c5393e02f47c5a8faa1e3163.md.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/README.md](../../versions/epsilon/art/previews/round-60-bandana-directional/README.md)
- [pack-probe.gd](../assets/54/54741394a488068fb84a6a37761253c81ab69391136c6ed77ef17fe7e7fd6ae2.gd) — [versions/epsilon/art/previews/round-60-bandana-directional/pack-probe.gd](../../versions/epsilon/art/previews/round-60-bandana-directional/pack-probe.gd)
- [protected-sources-v1.json](../assets/91/91bc6f9ecaefce0ca9be9bd408f80e2843a2046e4565d86cb9cb6ce380bdf4c6.json) — [versions/epsilon/art/previews/round-60-bandana-directional/protected-sources-v1.json](../../versions/epsilon/art/previews/round-60-bandana-directional/protected-sources-v1.json)
- [study-checks-v1.json](../assets/c3/c3597d762f2ae20b78cd1052c616e31a53e93b6734d8d9c51b73285ff1e72ab8.json) — [versions/epsilon/art/previews/round-61-bandana-study/study-checks-v1.json](../../versions/epsilon/art/previews/round-61-bandana-study/study-checks-v1.json)
- [verify-study.py](../assets/71/711d91844648abf59834cc190eef3fad4135005ca8854017c24aecc9cd6e8cc9.py) — [versions/epsilon/art/previews/round-61-bandana-study/verify-study.py](../../versions/epsilon/art/previews/round-61-bandana-study/verify-study.py)
- [pack-probe-v2.gd](../assets/4c/4c6ea818a09c9a431071d708a49ec237ab741937caad4aa2dfa9b73db31b9e76.gd) — [versions/epsilon/art/previews/round-62-bandana-game/pack-probe-v2.gd](../../versions/epsilon/art/previews/round-62-bandana-game/pack-probe-v2.gd)
- [pack-probe.gd](../assets/f3/f333fd477d5bc643b74383b26c3497a116440738bf712973956b1d6b5589692a.gd) — [versions/epsilon/art/previews/round-62-bandana-game/pack-probe.gd](../../versions/epsilon/art/previews/round-62-bandana-game/pack-probe.gd)
- [protected-charlie-v1.json](../assets/04/041d5f7b003fd92cfbfe08f5f38d47ff261108a6dc5d1959eba9f1d28cd88340.json) — [versions/epsilon/art/previews/round-62-bandana-game/protected-charlie-v1.json](../../versions/epsilon/art/previews/round-62-bandana-game/protected-charlie-v1.json)
- [protected-charlie-v2.json](../assets/5c/5cce667d2d0ebb2e2feeecc83fb357708f280643851e6f45575b47e6b8d8bb14.json) — [versions/epsilon/art/previews/round-62-bandana-game/protected-charlie-v2.json](../../versions/epsilon/art/previews/round-62-bandana-game/protected-charlie-v2.json)
- [protected-charlie-v3.json](../assets/d2/d2b0f4544dbff5b693a7f2a75e1463ccd1b99eb3276de565e410d8b1092725e3.json) — [versions/epsilon/art/previews/round-62-bandana-game/protected-charlie-v3.json](../../versions/epsilon/art/previews/round-62-bandana-game/protected-charlie-v3.json)
- [worker-source-fingerprints-v1.json](../assets/52/52ea231f6edac5ec47d2bf5131e6109d02ac98da02749b916bd8620eb22ff782.json) — [versions/epsilon/art/previews/round-62-bandana-game/worker-source-fingerprints-v1.json](../../versions/epsilon/art/previews/round-62-bandana-game/worker-source-fingerprints-v1.json)
- [east-pigment-measurements-v1.json](../assets/f4/f4b40134f54603b458a7d271507aff336a7aebf6161fa978db3575f23d7d8989.json) — [versions/epsilon/art/previews/round-65-charlie-paint-contrast/east-pigment-measurements-v1.json](../../versions/epsilon/art/previews/round-65-charlie-paint-contrast/east-pigment-measurements-v1.json)
- [README.md](../assets/ec/ecbf5fa1fd9382067bbfedde52fad746f25baa01ec08a48275550a43d969d715.md.txt) — [versions/epsilon/art/source/README.md](../../versions/epsilon/art/source/README.md)
- [provenance-v1.json](../assets/d1/d1ab670d531f0d0c11ffb88c7034f9131f3c1838c9855687d28b8843b7177ef8.json) — [versions/epsilon/art/source/round-23-portal-warp/provenance-v1.json](../../versions/epsilon/art/source/round-23-portal-warp/provenance-v1.json)
- [source-art-v1.json](../assets/43/439f78d5cdfca3eaaa96d2964e18174ea0424cb7db6789e56bdf47ef9e53205d.json) — [versions/epsilon/art/source/round-60-bandana-directional/source-art-v1.json](../../versions/epsilon/art/source/round-60-bandana-directional/source-art-v1.json)
- [generation-manifest-v1.json](../assets/16/1624e4431bd6d2c043f279496f374202e15af949f29f32dfadcdb095e606ad4e.json) — [versions/epsilon/art/source/round-61-bandana-study/generation-manifest-v1.json](../../versions/epsilon/art/source/round-61-bandana-study/generation-manifest-v1.json)
- [source-art-v1.json](../assets/76/76ce794cdef23f63661432cc97481cc2bfaad99a23c4767a67b0d56af560ae5d.json) — [versions/epsilon/art/source/round-62-bandana-game/source-art-v1.json](../../versions/epsilon/art/source/round-62-bandana-game/source-art-v1.json)
- [FACTORY.md](../assets/7a/7ad729cfa6d079cbffc1b92133bae7e5f6062c7cd8ee4cedf877f3965c442cfd.md.txt) — [versions/epsilon/docs/engineering/FACTORY.md](../../versions/epsilon/docs/engineering/FACTORY.md)
- [capture_charlie_outline.gd](../assets/ec/ecde953c53110e5d3ecd514a7e2a02c303b051fb2d35b8cfaff65cbd32294de0.gd) — [versions/epsilon/tests/capture_charlie_outline.gd](../../versions/epsilon/tests/capture_charlie_outline.gd)
- [capture_organic_turn.gd](../assets/88/88f88a5f089253e14ad68b42b84fd650a42b0dec858836474e003afee5ef6660.gd) — [versions/epsilon/tests/capture_organic_turn.gd](../../versions/epsilon/tests/capture_organic_turn.gd)
- [test_bandana_directional.gd](../assets/40/40bc196757e8ddea1c66110a3adaed1e936c124a832a5fdddcd0b098677b545e.gd) — [versions/epsilon/tests/test_bandana_directional.gd](../../versions/epsilon/tests/test_bandana_directional.gd)
- [test_map_shadow.gd](../assets/69/69600d30dbeea8cfcfd20af478c3a7946047da422f3e7fdb2f74770229a6d662.gd) — [versions/epsilon/tests/test_map_shadow.gd](../../versions/epsilon/tests/test_map_shadow.gd)
- [test_pixel_cohesion.gd](../assets/fa/fa88bdf1c62172ea40ef80000fe8fe0b01230b2f7dc3ca5344ddee4650d11cea.gd) — [versions/epsilon/tests/test_pixel_cohesion.gd](../../versions/epsilon/tests/test_pixel_cohesion.gd)
- [test_sprite_lab.gd](../assets/12/126c767d127d87e60504b9114f90f491de298563df1b4f0ff12a7d8476aad91a.gd) — [versions/epsilon/tests/test_sprite_lab.gd](../../versions/epsilon/tests/test_sprite_lab.gd)
- [charlie_2d_archive.py](../assets/69/69301d69bddbe45c3b20c75758533e5a2258d2ee916a186bad07c95c3b6316b8.py) — [versions/epsilon/tools/charlie_2d_archive.py](../../versions/epsilon/tools/charlie_2d_archive.py)
- [charlie_2d_perspective_archive.py](../assets/e5/e5ead5a31554befacd7c13960866fab0e329a24d6ae5b3816c0a22e1b7b2ef12.py) — [versions/epsilon/tools/charlie_2d_perspective_archive.py](../../versions/epsilon/tools/charlie_2d_perspective_archive.py)
- [charlie_artwork_cohesion_archive.py](../assets/d1/d1c40494da71c0c3791b4133a5984da04f025ddfe6dd7de59af1669dea06955c.py) — [versions/epsilon/tools/charlie_artwork_cohesion_archive.py](../../versions/epsilon/tools/charlie_artwork_cohesion_archive.py)
- [charlie_east_turn_join_archive.py](../assets/6f/6f66b4232c2108a97663399798b0d637bd090d2b4a9caa98595883e3d9380c95.py) — [versions/epsilon/tools/charlie_east_turn_join_archive.py](../../versions/epsilon/tools/charlie_east_turn_join_archive.py)
- [charlie_grounded_neck_archive.py](../assets/1f/1f28a4e738059139ad4588a58408d3bed801df323291186d0ab5270902385d79.py) — [versions/epsilon/tools/charlie_grounded_neck_archive.py](../../versions/epsilon/tools/charlie_grounded_neck_archive.py)
- [charlie_head_led_archive.py](../assets/80/80234a596ddbfa3b3754a3c4b7792bf652838c81b50dfd21653df40e33f1f765.py) — [versions/epsilon/tools/charlie_head_led_archive.py](../../versions/epsilon/tools/charlie_head_led_archive.py)
- [charlie_higher_posture_archive.py](../assets/9a/9a595c48c76646b639e0dc83743e3e4880583bad4bc192d4fbe8d1cc923e7109.py) — [versions/epsilon/tools/charlie_higher_posture_archive.py](../../versions/epsilon/tools/charlie_higher_posture_archive.py)
- [charlie_map_archive.py](../assets/5a/5a9970edd7013e50d2fdf45a74f9c047cd62a0d393aed308642f7f48ef011495.py) — [versions/epsilon/tools/charlie_map_archive.py](../../versions/epsilon/tools/charlie_map_archive.py)
- [charlie_map_pack_probe.gd](../assets/29/296717b912403f228adc2b5899829367c4a8592f5e9243ee0253dfbf7025ed7e.gd) — [versions/epsilon/tools/charlie_map_pack_probe.gd](../../versions/epsilon/tools/charlie_map_pack_probe.gd)
- [charlie_map_shadow_archive.py](../assets/31/31ee06377a4474560a94eb0196ddb983d4dff97cc0855248245833fa85027527.py) — [versions/epsilon/tools/charlie_map_shadow_archive.py](../../versions/epsilon/tools/charlie_map_shadow_archive.py)
- [charlie_neck_seam_archive.py](../assets/9d/9db59aea6dabf5d3b87f104098a479d1cb1e5f2105a56957fa4a587e2f1f9ee6.py) — [versions/epsilon/tools/charlie_neck_seam_archive.py](../../versions/epsilon/tools/charlie_neck_seam_archive.py)
- [charlie_organic_turn_archive.py](../assets/e2/e2db214a1ef43e583d6da8c476a6a52663bdf9bab9ca6c7fb14a667fcc21b0ac.py) — [versions/epsilon/tools/charlie_organic_turn_archive.py](../../versions/epsilon/tools/charlie_organic_turn_archive.py)
- [charlie_pixel_cohesion_archive.py](../assets/d8/d8eed5f9c315b9c2d7e0f26314160573dca76c417fe37c71b79f92f32d1a70a3.py) — [versions/epsilon/tools/charlie_pixel_cohesion_archive.py](../../versions/epsilon/tools/charlie_pixel_cohesion_archive.py)
- [charlie_raised_head_tail_archive.py](../assets/b2/b23216c05dc2a1a4985a3dd2bbe2b6ff59e9c81445ddbb939bcd1303c94540aa.py) — [versions/epsilon/tools/charlie_raised_head_tail_archive.py](../../versions/epsilon/tools/charlie_raised_head_tail_archive.py)
- [factory.py](../assets/80/801a33afabc4ebfb1e68aa8322ec1b5c17892f0e0f48e7ceb0a62c10989a6529.py) — [versions/epsilon/tools/factory.py](../../versions/epsilon/tools/factory.py)
- [tail_wobble_archive.py](../assets/57/570c75cec99b3294ae605fc507e72d3edba0e84bdcfb6cb685774f974d152f0a.py) — [versions/epsilon/tools/tail_wobble_archive.py](../../versions/epsilon/tools/tail_wobble_archive.py)
- [test_factory.py](../assets/92/92818ee4301ef9b8e411980a4333e17bffbe88d2ab911eb5fe95f89e9cf6ed75.py) — [versions/epsilon/tools/test_factory.py](../../versions/epsilon/tools/test_factory.py)
- [SKILL.md](../assets/3b/3b5095ba6deb17c1dab306c538cc243417152eeaa4fbcd92a017158a99be9714.md.txt) — [versions/foxtrot/.agents/skills/foxtrot-animation/SKILL.md](../../versions/foxtrot/.agents/skills/foxtrot-animation/SKILL.md)
- [PLAN.md](../assets/76/76275ef926d0e336224135ee96fb86df6f619063dae3b983c21eb0cb4eca78d8.md.txt) — [versions/foxtrot/PLAN.md](../../versions/foxtrot/PLAN.md)
- [README.md](../assets/7d/7de14835c9aad52169b563ae3a7e8d1e855e6dc2ae9d0583e9d6ca9eb2b3f6ca.md.txt) — [versions/foxtrot/README.md](../../versions/foxtrot/README.md)
- [README.md](../assets/e1/e10e6866dc43c1b2fc26a3b87d3f56e1f9fd1ef99d701410a1144ea41bf38018.md.txt) — [versions/foxtrot/animation/README.md](../../versions/foxtrot/animation/README.md)
- [east-south-east-native-fixture-v1.json](../assets/73/73037ebc48bce4f85809c78854f58c2bbe1b4d1fd818c8d28eac3b15fc114ad2.json) — [versions/foxtrot/animation/east-south-east-native-fixture-v1.json](../../versions/foxtrot/animation/east-south-east-native-fixture-v1.json)
- [east-to-south-crown-rim-v6.json](../assets/d5/d5d2cc4bc8dd9d792d0761fd5480ae1581243496ab10ca82d85c99c305b95021.json) — [versions/foxtrot/animation/east-to-south-crown-rim-v6.json](../../versions/foxtrot/animation/east-to-south-crown-rim-v6.json)
- [east-to-south-five-held-v1.json](../assets/51/51340c196f46359bfa572de374a666bed1681dda7a41393ca20390f1ed064dc0.json) — [versions/foxtrot/animation/east-to-south-five-held-v1.json](../../versions/foxtrot/animation/east-to-south-five-held-v1.json)
- [east-to-south-full-turn-art-v19-review.md](../assets/f0/f08f417aabcb55a12d204ef36d90aa569f6024ed386c4a1b0824ec39248becb4.md.txt) — [versions/foxtrot/animation/east-to-south-full-turn-art-v19-review.md](../../versions/foxtrot/animation/east-to-south-full-turn-art-v19-review.md)
- [east-to-south-held-v2.json](../assets/f4/f4f6b3d2ab50e16e3e605d7da1f61ca266ce24cea0f502e27db273ef74097f9a.json) — [versions/foxtrot/animation/east-to-south-held-v2.json](../../versions/foxtrot/animation/east-to-south-held-v2.json)
- [east-to-south-ink-v3.json](../assets/0f/0f61cfd10360f0a41b15397d6314799af5ac018fef8d41def45fce4893c37e78.json) — [versions/foxtrot/animation/east-to-south-ink-v3.json](../../versions/foxtrot/animation/east-to-south-ink-v3.json)
- [east-to-south-outline-v4.json](../assets/6b/6bed28efef08e701d2a8ab05c0538bf5287ae4925b7584ce48d969a7cb94cb73.json) — [versions/foxtrot/animation/east-to-south-outline-v4.json](../../versions/foxtrot/animation/east-to-south-outline-v4.json)
- [east-to-south-shared-outline-v5.json](../assets/86/86f9da05e1cf9e7029fb42d9c22d971c1800f024b6ae3c3f511d2b8c5345b4a3.json) — [versions/foxtrot/animation/east-to-south-shared-outline-v5.json](../../versions/foxtrot/animation/east-to-south-shared-outline-v5.json)
- [east-to-south-v1.json](../assets/64/64df145b18f02f232a4d50584f9a8b81b3bbf45dce62d63125af7d89710b1032.json) — [versions/foxtrot/animation/east-to-south-v1.json](../../versions/foxtrot/animation/east-to-south-v1.json)
- [source-turn-refinement.md](../assets/07/0715e2ffc3510fb80638c9569b671467a9101d44bf6ee126740f12c7b51a7e51.md.txt) — [versions/foxtrot/animation/source-turn-refinement.md](../../versions/foxtrot/animation/source-turn-refinement.md)
- [.gdignore](../assets/e3/e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855.txt) — [versions/foxtrot/art/archive/.gdignore](../../versions/foxtrot/art/archive/.gdignore)
- [README.md](../assets/3c/3ce816119f0fbeba7e3ff29b591d79b2e7060191c2ae224687a622358bc81575.md.txt) — [versions/foxtrot/art/archive/README.md](../../versions/foxtrot/art/archive/README.md)
- [SINAPS-Foxtrot-sprite-set.zip](../assets/c3/c30710d2a2976b739ee3470843fdf9761d4af7c4621fdaa7eec2227d79975d50.zip) — [versions/foxtrot/art/archive/sprite-commission/SINAPS-Foxtrot-sprite-set.zip](../../versions/foxtrot/art/archive/sprite-commission/SINAPS-Foxtrot-sprite-set.zip)
- [placement.json](../assets/bf/bfcae9d12a1810bec9023e2fbef87483b814f3d132cf38faa97762fd97a870bf.json) — [versions/foxtrot/art/archive/sprite-commission/placement.json](../../versions/foxtrot/art/archive/sprite-commission/placement.json)
- [README.md](../assets/1c/1cda4ee50c0dfc6edfeec827b392ea477e9b585ec18288048b2fd08c7ddb23ca.md.txt) — [versions/foxtrot/art/review/sluice-source-left-down-v1/README.md](../../versions/foxtrot/art/review/sluice-source-left-down-v1/README.md)
- [README.md](../assets/2f/2f8f3695c422361bff9c6fa0759c95310be5a2390f93e59f40d60f1b3936da1f.md.txt) — [versions/foxtrot/art/review/sluice-source-right-down-v1/README.md](../../versions/foxtrot/art/review/sluice-source-right-down-v1/README.md)
- [natural_sluice_guides.gd](../assets/57/572e86493b6f70f955a8b4bf88d24a352d146b8bd341d024d0f7944af857dc3e.gd) — [versions/foxtrot/natural_sluice_guides.gd](../../versions/foxtrot/natural_sluice_guides.gd)
- [sluice_source_left_down.tscn](../assets/85/85b39f287ca8ceae669c94876b982713aa49faf96eb5de58a7e5008d0381bfed.tscn) — [versions/foxtrot/sluice_source_left_down.tscn](../../versions/foxtrot/sluice_source_left_down.tscn)
- [sluice_source_milestone.gd](../assets/8a/8a03d63d1154622926745074f53d302a3e664b053ed91374d4d2990ab4b63ccd.gd) — [versions/foxtrot/sluice_source_milestone.gd](../../versions/foxtrot/sluice_source_milestone.gd)
- [capture_source_milestone.gd](../assets/f7/f7fcfe992d11e2705e687dd494d75c5333fe6b631ae63b83d863dae06b460ea8.gd) — [versions/foxtrot/tools/capture_source_milestone.gd](../../versions/foxtrot/tools/capture_source_milestone.gd)
- [compose_source_turn_review.py](../assets/44/44c4eef569dc8a97ecce0df5ffef43a6e20d895b3bc3ce87572219276d05563f.py) — [versions/foxtrot/tools/compose_source_turn_review.py](../../versions/foxtrot/tools/compose_source_turn_review.py)
- [prepare_right_down_reference.py](../assets/9c/9c65f952d0e37c5b902204917d6a515ebca0c3ec098f7874ed2d85512bd1751d.py) — [versions/foxtrot/tools/prepare_right_down_reference.py](../../versions/foxtrot/tools/prepare_right_down_reference.py)
- [AGENTS.md](../assets/2e/2e565daf8c45582ca019f71829346d3bc267c59370bd7b26ec45042d003660b7.md.txt) — [versions/zeta/AGENTS.md](../../versions/zeta/AGENTS.md)
- [reuse-manifest.json](../assets/a9/a9bf117e0e870e52c29bf43a9e9856cbb954a8e5eb2d8524b476d87e39018402.json) — [versions/zeta/public/assets/reuse-manifest.json](../../versions/zeta/public/assets/reuse-manifest.json)
- [prepare-assets.mjs](../assets/7c/7cd5ce6362cc631002ac16f5978f5b68e5ff59fc645b169033750eeef6fe3223.mjs) — [versions/zeta/tools/prepare-assets.mjs](../../versions/zeta/tools/prepare-assets.mjs)

## Related documentation

- [README.md](../../versions/README.md)
- [README.md](../../versions/epsilon/README.md)

## Archive record

316 source files, 303 distinct file contents. [Entry metadata](../entries/versions-folder-reorganization.json) · [Snapshot hashes and provenance](../index.json)
