# Snake v7: draw a head-only turnaround at the approved size

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-06-snake-head-turn-v6.md) · [Next change](r21-08-snake-neck-collar-v8.md)

Add 32 skull-and-jaw poses, let the body ribbon draw the whole neck, and fit the bandana closer to the skull.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Use the exact approved 64 × 43 px East skull at 1×. Pack 31 additional drawings from a 24-position turnaround and a supplementary eight-pose sheet focused on eye visibility. Register the sockets and muzzle around the original head pivot, and preserve the source sheets and prompts.

Remove the painted neck from the head assets. The continuous body ribbon follows the corner and reaches beneath the posterior skull. The bandana is 5 px closer to the head. The two cloth tips remain attached at exact collar mesh vertices.

Capture both turn orders with and without the bandana. Retain the existing review bite timing, use the existing East jaw insert, derive the other visible jaw inserts from the cream rim, and leave progressive prey anticipation for its own pass.

## Verification

The 32-direction export passed and all 17 Godot suites and 27 history and factory unit tests passed. Engine checks include 1,081 mesh poses, 752 view-boundary states, 408 dressed and bare states, 183 shared skin joins, 2,018 byte-exact approved East pixels and 363 native-scale head mesh samples. Native macOS readback covered every authored angle and 64 turn samples in paired dressed and bare captures. The isolated head and neck overlapped by at least 97 pixels in sampled turns and by at least 98 at authored headings. The 876-frame replay decoded at 640 × 320, 24 fps and 36.500 seconds. Visual approval and real-device gameplay verification remain open.

```sh
epsilon/tools/godot.sh --headless --path epsilon --script res://tools/pack_snake_head_only.gd
SINAPS_CHECK_REPORT_DIR=/tmp/sinaps-head-only-check epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_snake_head_only.gd --audio-driver Dummy -- --record
/tmp/sinaps-turn-encode /tmp/sinaps-head-only-v7 epsilon/art/previews/round-26-snake-heads/head-only-turns-v7.mp4 24
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session snake-head-only
```

## Videos

### head-only-turns-v7.mp4

<video controls preload="metadata" src="../assets/9f/9fafd18ab931554807e2f858a569eab0713904c80edf731b463b2df7b7123000.mp4" poster="../assets/90/90d27af7f6015e5a9e09a9780e0d88cf4cbc8e0966eead5e6a98a3e948d98f10.png"></video>

[Open video](../assets/9f/9fafd18ab931554807e2f858a569eab0713904c80edf731b463b2df7b7123000.mp4)

Live source: [versions/epsilon/art/previews/round-26-snake-heads/head-only-turns-v7.mp4](../../versions/epsilon/art/previews/round-26-snake-heads/head-only-turns-v7.mp4)

## Images and artwork

### e-closed.png

![e-closed.png](../assets/f4/f428ef2a66f6fdee21fb70a0507ad4e3fc8097480f0dda378727fedbb8f12dce.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/e-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/e-closed.png)

### e-open.png

![e-open.png](../assets/41/4172e12914fc9c486f8f558bf2a08101db42231d5a56f69caaeb7279e311d354.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/e-open.png](../../versions/epsilon/art/exports/snake-rig-v7/e-open.png)

### view-030-closed.png

![view-030-closed.png](../assets/08/08960069a82e79150914d45d311279bbab0805363f692598cba3a700da0687ca.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-030-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-030-closed.png)

### view-030-open.png

![view-030-open.png](../assets/d4/d42ad7167de8640ade992634c1222f0330ebec080341e40de151073dddc59188.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-030-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-030-open.png)

### view-060-closed.png

![view-060-closed.png](../assets/90/9065217db1f969c18b5291e74bf9ca703bc2a290a7ab1ea10466df1a6cae3617.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-060-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-060-closed.png)

### view-060-open.png

![view-060-open.png](../assets/b4/b42f092ae7cd6426ed7396837a18b410795f31965c57d4f21c180c5f4432c303.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-060-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-060-open.png)

### view-090-closed.png

![view-090-closed.png](../assets/cb/cb5cdbae5304991e55cf9e7ea495db604501d4864e57e3c972e3ef3459136e39.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-090-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-090-closed.png)

### view-090-open.png

![view-090-open.png](../assets/68/682112d96b9bf6fc8f6cfe8d8b4d757549ebe542628287f5aff6bc38518a1388.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-090-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-090-open.png)

### view-105-closed.png

![view-105-closed.png](../assets/24/2475c682ee046c274b529340ff97fd181b8c8d51a1780b432cf526d483e17494.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-105-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-105-closed.png)

### view-105-open.png

![view-105-open.png](../assets/4d/4d7e32f9dfa523d8d02c98666d155caed79d56776bd48ce66714b134c084b714.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-105-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-105-open.png)

### view-120-closed.png

![view-120-closed.png](../assets/d6/d6d6d6374081b863103dd5417af8d1042ecd06e0799e18461acc039b5eebe259.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-120-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-120-closed.png)

### view-120-open.png

![view-120-open.png](../assets/95/9578f63e3beba161f783d87a2659c321ef7e92d037a43b0291728c1452619c6c.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-120-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-120-open.png)

### view-135-closed.png

![view-135-closed.png](../assets/8a/8ade181770b6ef1d9f330fbfb836f953077b04e14fb6caacc4e039f9d2a502e8.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-135-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-135-closed.png)

### view-135-open.png

![view-135-open.png](../assets/78/78e9994992ad0d721ff71ffdb84e88cf0aba8000fd5d3f83074abd56e8593eae.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-135-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-135-open.png)

### view-150-closed.png

![view-150-closed.png](../assets/4f/4ff8d2bad733aba470777b4cea67720fe0e5316a270ae3740d6265eec0feb07f.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-150-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-150-closed.png)

### view-150-open.png

![view-150-open.png](../assets/98/9883671d7cf5d93e5144ffc328ef7774c7025c2802a9e5f700d89351fcdcfca6.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-150-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-150-open.png)

### view-180-closed.png

![view-180-closed.png](../assets/a8/a800db5cc035672ca60af1c1ed5d3466211d4bfddc4de26d3c42435bbf69a177.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-180-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-180-closed.png)

### view-180-open.png

![view-180-open.png](../assets/84/843ed50e9ce4298fe4c4e86c98e9c10fd7f8b5c911b564dab09ef3f06f681405.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-180-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-180-open.png)

### view-195-closed.png

![view-195-closed.png](../assets/47/4728e42e2c408158f290431c1c2ecc0373476b1280164ae4ac16fe9b022bea49.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-195-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-195-closed.png)

### view-195-open.png

![view-195-open.png](../assets/7b/7b880dc8e6e6f960246dab6fdb833519466b95b2a879e913c823ec2fe422671c.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-195-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-195-open.png)

### view-210-closed.png

![view-210-closed.png](../assets/64/649b5b76a53230dee162a0dbf57e66f6d721f26afd214cdaa54a8d50ecb055dd.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-210-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-210-closed.png)

### view-210-open.png

![view-210-open.png](../assets/21/215f71c6b8f6d745b9ab05784efaca938a474c2ecee0b18c90ca1e2202de7f9f.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-210-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-210-open.png)

### view-240-closed.png

![view-240-closed.png](../assets/54/54aeb075c5d890401be7074f93c79cd4e6c6054fc8bf2a33479f641fa068e812.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-240-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-240-closed.png)

### view-240-open.png

![view-240-open.png](../assets/f8/f87b6f4e56b1812c055ec35322862446e5847ddabe425ba2569d2d41cfbf236a.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-240-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-240-open.png)

### view-255-closed.png

![view-255-closed.png](../assets/88/8873b4d17562b07a0b5e3c4da2d8113f868c0b3ac376ec3a3e4787dd0885f448.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-255-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-255-closed.png)

### view-255-open.png

![view-255-open.png](../assets/ef/efbbd76bac0650723b5bedcb06927d417df948cfeaa306831441823617ddef36.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-255-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-255-open.png)

### view-270-closed.png

![view-270-closed.png](../assets/26/264bf6c9f90d547642d3d2b02d4fed7d835aa03043a79bc6284ae2f5c4d4f068.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-270-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-270-closed.png)

### view-270-open.png

![view-270-open.png](../assets/3e/3ec82bd549f7361f2adfc146b9a1143489edc3572d89cac55c1a12b435db76d2.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-270-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-270-open.png)

### view-300-closed.png

![view-300-closed.png](../assets/09/09bcb605b70fe595707eab463a397a8d72489e210a1ac710c46970ab68f071ca.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-300-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-300-closed.png)

### view-300-open.png

![view-300-open.png](../assets/82/82c4e1925ccd77453d916a3673527988b81da81bcad2ecc45a6512e2ccffab41.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-300-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-300-open.png)

### view-330-closed.png

![view-330-closed.png](../assets/c0/c0f552d189356f79f3ddd6fe94c84002135fa65f3b0d83306cb8dac08878763d.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-330-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-330-closed.png)

### view-330-open.png

![view-330-open.png](../assets/b9/b9422f269415f5b6c3374b5883ae0d1d0d0d8bcb9b84f147e89d4b6c9f8bcd63.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-330-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-330-open.png)

### view-360-closed.png

![view-360-closed.png](../assets/13/136c120c09e2342229aa063837202fb38de462e1a43c8199b9aafc0c3359e8c2.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-360-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-360-closed.png)

### view-360-open.png

![view-360-open.png](../assets/85/859f334d49d1fa9a9135d1cf9d23789f6dea553ad6f48969be082491f5255209.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-360-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-360-open.png)

### view-390-closed.png

![view-390-closed.png](../assets/be/bee4e16ff105d94c705b1c9b328e4f4e6e8040b37cf936372cec10c7625b2c6b.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-390-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-390-closed.png)

### view-390-open.png

![view-390-open.png](../assets/92/92c52b52096b11c93e8b007f203379192e698fa57f8f47bd489c19ac328a6455.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-390-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-390-open.png)

### view-420-closed.png

![view-420-closed.png](../assets/c0/c0fc0f42af16343eaf1c1408e89435c6c28e75db0e67eb280e0a6eb576501bb3.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-420-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-420-closed.png)

### view-420-open.png

![view-420-open.png](../assets/1b/1b60153b715dcf206c313e0440c6acadbc788e85dfa9af600a858d26f0f6be03.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-420-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-420-open.png)

### view-450-closed.png

![view-450-closed.png](../assets/91/916bb5d422cf992fdc5d3f727f435793ba8bbcba08b0d45ba283dc5cc7abf0ee.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-450-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-450-closed.png)

### view-450-open.png

![view-450-open.png](../assets/51/515a2af41b76c4690f5d519f054d2bd01e8fb4660254af1591562bcdfdc84565.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-450-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-450-open.png)

### view-465-closed.png

![view-465-closed.png](../assets/5f/5f0eaebb44505e40692f5749abd3d9fafb32a70f982d8d5688b4865e7d49edb8.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-465-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-465-closed.png) · [versions/epsilon/art/exports/snake-rig-v7/view-465-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-465-open.png)

### view-480-closed.png

![view-480-closed.png](../assets/ef/efd5bc1c010f933a8ad602898968f077a87838ac153f1dd4a0ccfe400819084e.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-480-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-480-closed.png) · [versions/epsilon/art/exports/snake-rig-v7/view-480-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-480-open.png)

### view-495-closed.png

![view-495-closed.png](../assets/57/57d027f2d58cf3df88c3f86c213193a15e656ed128836d97fe4bf8c5cfc28dcb.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-495-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-495-closed.png) · [versions/epsilon/art/exports/snake-rig-v7/view-495-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-495-open.png)

### view-510-closed.png

![view-510-closed.png](../assets/d7/d75ddad1ce84919c5cd40b705583e4ba3e7b6aefd32f0fa885c895c58903a55e.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-510-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-510-closed.png) · [versions/epsilon/art/exports/snake-rig-v7/view-510-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-510-open.png)

### view-540-closed.png

![view-540-closed.png](../assets/9a/9ae0e425510155c514fb91fa6e3ff7b158f180d1d5507367046d89b7b73d14db.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-540-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-540-closed.png) · [versions/epsilon/art/exports/snake-rig-v7/view-540-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-540-open.png)

### view-570-closed.png

![view-570-closed.png](../assets/26/26da70f309585395eedf01270129159a10884c80702180e0d4ab0daccfd381cd.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-570-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-570-closed.png) · [versions/epsilon/art/exports/snake-rig-v7/view-570-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-570-open.png)

### view-585-closed.png

![view-585-closed.png](../assets/f1/f157fdfac1c3ed9e5413a462cf486de867179017626291944b6c07cbd27c46f4.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-585-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-585-closed.png) · [versions/epsilon/art/exports/snake-rig-v7/view-585-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-585-open.png)

### view-600-closed.png

![view-600-closed.png](../assets/59/59eec3ecdf71df7dc297320056106085ba3e1bdbc09efd164172072e9833e0d6.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-600-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-600-closed.png) · [versions/epsilon/art/exports/snake-rig-v7/view-600-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-600-open.png)

### view-615-closed.png

![view-615-closed.png](../assets/f8/f85a19629cdc9b63530091cb5ab782806c45fcf34083021d918f232b70f9a46b.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-615-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-615-closed.png) · [versions/epsilon/art/exports/snake-rig-v7/view-615-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-615-open.png)

### view-630-closed.png

![view-630-closed.png](../assets/20/20c476b731b384a783d3934b42493dcaea56819118e3ad31ddf2213a68a45dae.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-630-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-630-closed.png)

### view-630-open.png

![view-630-open.png](../assets/b4/b4e9d8f5eff6c2577bcc78c3b83f6831bea84e0fb7c0334d46b7f6f8354c3550.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-630-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-630-open.png)

### view-660-closed.png

![view-660-closed.png](../assets/f2/f21dcd2f128549e9cb545b8ceaca218cf465ac5651a716a5f6faa57ee124c968.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-660-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-660-closed.png)

### view-660-open.png

![view-660-open.png](../assets/d1/d110eea0a9808b9a6c3d9cc26f7155bd765eabc1a8f1713b1ec9a6ea215e8ab1.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-660-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-660-open.png)

### view-690-closed.png

![view-690-closed.png](../assets/12/126369cc04d9b9c4f4e0a4b4183bbdfd78790c2be5db02ffcaf7276b91970a3c.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-690-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-690-closed.png)

### view-690-open.png

![view-690-open.png](../assets/ec/ec06fa83f91ad9997e18846ee8300dfd2d4cdce963a9ec290671448a37d7b686.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-690-open.png](../../versions/epsilon/art/exports/snake-rig-v7/view-690-open.png)

### directions-bandana-v7.png

![directions-bandana-v7.png](../assets/f1/f141f1d7b59c9b4e52faaac3c1cc88c4489db18bdddeba0050051b0950abcff7.png)

Live source: [versions/epsilon/art/previews/round-26-snake-heads/directions-bandana-v7.png](../../versions/epsilon/art/previews/round-26-snake-heads/directions-bandana-v7.png)

### directions-bare-v7.png

![directions-bare-v7.png](../assets/12/12eeb46f1351e11494d89d000eb3db354b7ae83a12e3b0f8d40e469b081ad168.png)

Live source: [versions/epsilon/art/previews/round-26-snake-heads/directions-bare-v7.png](../../versions/epsilon/art/previews/round-26-snake-heads/directions-bare-v7.png)

### head-directions-v7.png

![head-directions-v7.png](../assets/f1/f121913e90472f46a6ec613898ba539fdd4c4be75249d81949b70421c9698806.png)

Live source: [versions/epsilon/art/previews/round-26-snake-heads/head-directions-v7.png](../../versions/epsilon/art/previews/round-26-snake-heads/head-directions-v7.png)

### head-only-turns-v7.proof.png

![head-only-turns-v7.proof.png](../assets/90/90d27af7f6015e5a9e09a9780e0d88cf4cbc8e0966eead5e6a98a3e948d98f10.png)

Live source: [versions/epsilon/art/previews/round-26-snake-heads/head-only-turns-v7.proof.png](../../versions/epsilon/art/previews/round-26-snake-heads/head-only-turns-v7.proof.png)

### route-0-turns-v7.png

![route-0-turns-v7.png](../assets/27/272d4ba73968209d7fba3e94f6ab824556e03da97b5230d83927e3e901e0ab9a.png)

Live source: [versions/epsilon/art/previews/round-26-snake-heads/route-0-turns-v7.png](../../versions/epsilon/art/previews/round-26-snake-heads/route-0-turns-v7.png)

### route-1-turns-v7.png

![route-1-turns-v7.png](../assets/ce/ce047be9e23b4c5084d081e630e91146c8742d1d7e57d93463369c0890769443.png)

Live source: [versions/epsilon/art/previews/round-26-snake-heads/route-1-turns-v7.png](../../versions/epsilon/art/previews/round-26-snake-heads/route-1-turns-v7.png)

### occlusion-8-v1.png

![occlusion-8-v1.png](../assets/79/792958bd3608d5d07a030321b7c5d3338f1cd7c3bf7027247474a8f719c44aa5.png)

Live source: [versions/epsilon/art/source/round-26-snake-heads/occlusion-8-v1.png](../../versions/epsilon/art/source/round-26-snake-heads/occlusion-8-v1.png)

### turnaround-24-v1.png

![turnaround-24-v1.png](../assets/fc/fcdfff0082f4877141a36b3683606ee4752a5f9845a1eca27c7b210c8ce0f1b8.png)

Live source: [versions/epsilon/art/source/round-26-snake-heads/turnaround-24-v1.png](../../versions/epsilon/art/source/round-26-snake-heads/turnaround-24-v1.png)

### turnaround-reference.png

![turnaround-reference.png](../assets/cd/cd2b8dedf1ddb6d835aae004dc693bc40af8af8a4029c416934a266d17990ac9.png)

Live source: [versions/epsilon/art/source/round-26-snake-heads/turnaround-reference.png](../../versions/epsilon/art/source/round-26-snake-heads/turnaround-reference.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/69/699790413c5b03ec4afa14ff1bbb2204c3449d45dd82b898f86dc2567621808a.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/ac/acaf761997dfb12b96a5a4eb99f2a51c8688d438bcfa66ca077f32dcb38a1962.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/55/55272a07aeddad98c521f22747379473579b5a44fbaf8b1f801fbbe96047c3b7.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/b6/b66af3732a3e0fc5ffa3f0869fb8cbe6c7be4d659347de14356cda954095c3f5.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [README.md](../assets/23/2313ccdc083be55601101d6dbfd948b6e8823b59fff99146353ea3834587c923.md.txt) — [versions/epsilon/art/README.md](../../versions/epsilon/art/README.md)
- [manifest.json](../assets/67/67bc46c1502515398aa3dc4546178ce486a3d95962d657fa0a65cb73bb96b7c1.json) — [versions/epsilon/art/exports/snake-rig-v7/manifest.json](../../versions/epsilon/art/exports/snake-rig-v7/manifest.json)
- [README.md](../assets/84/84f5c4572cba6cc9bcf509256f53be39300875f86e276dfc5c4a108f077d313d.md.txt) — [versions/epsilon/art/previews/round-26-snake-heads/README.md](../../versions/epsilon/art/previews/round-26-snake-heads/README.md)
- [godot-checks-v7.txt](../assets/e0/e0c536dd3ca6ffeebc4308b53e60d05cf2c8a30ad9fd14114b5b245b884b8159.txt) — [versions/epsilon/art/previews/round-26-snake-heads/godot-checks-v7.txt](../../versions/epsilon/art/previews/round-26-snake-heads/godot-checks-v7.txt)
- [head-only-turns-v7.json](../assets/8c/8ce0fdcbc7039633a09ee0ec9ffe7fd7e876e973fb8057173022e6edd411a615.json) — [versions/epsilon/art/previews/round-26-snake-heads/head-only-turns-v7.json](../../versions/epsilon/art/previews/round-26-snake-heads/head-only-turns-v7.json)
- [native-checks-v7.json](../assets/34/340f3f4a29e494a62516a03bad98cb8dd4b38dabf62bb7af42c6547d44ae2aef.json) — [versions/epsilon/art/previews/round-26-snake-heads/native-checks-v7.json](../../versions/epsilon/art/previews/round-26-snake-heads/native-checks-v7.json)
- [occlusion-8-v1.prompt.txt](../assets/4f/4f6bb195a58e7bf1d4abb56e13a38eeb6451213f9562b44ba18b1d38f0cb6079.txt) — [versions/epsilon/art/source/round-26-snake-heads/occlusion-8-v1.prompt.txt](../../versions/epsilon/art/source/round-26-snake-heads/occlusion-8-v1.prompt.txt)
- [turnaround-24-v1.prompt.txt](../assets/3d/3d3eb6374193d5e38b46f9a3d53a14e9271135743933445cf4047a65bbcfa73d.txt) — [versions/epsilon/art/source/round-26-snake-heads/turnaround-24-v1.prompt.txt](../../versions/epsilon/art/source/round-26-snake-heads/turnaround-24-v1.prompt.txt)
- [snake_neck.gdshader](../assets/d4/d47632877d3b3eebe2218bfa0c2ebb6ac061a70f2e03514d3e3ec74ac8bd89ea.gdshader) — [versions/epsilon/presentation/snake_neck.gdshader](../../versions/epsilon/presentation/snake_neck.gdshader)
- [snake_review.gd](../assets/72/725e95520af8d0c500866d5ca79993bd0b2c6889a7c8acfe51b4fcf4f9274d19.gd) — [versions/epsilon/presentation/snake_review.gd](../../versions/epsilon/presentation/snake_review.gd)
- [snake_rig.gd](../assets/b2/b28595419638cf7ad6a5a69ab24d49974aef9dc9e55ff9fc3b48f17d1642df41.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [capture_snake_approved_head.gd](../assets/c6/c6e1031f0edc20e392db4cf5b6c31ae2fc86878e4246795bd5e8a39cd0ec6bb8.gd) — [versions/epsilon/tests/capture_snake_approved_head.gd](../../versions/epsilon/tests/capture_snake_approved_head.gd)
- [capture_snake_continuity.gd](../assets/65/65e8a028430893e15a685a434ef283d8d013a0decef05d6cf5c9ed921045790b.gd) — [versions/epsilon/tests/capture_snake_continuity.gd](../../versions/epsilon/tests/capture_snake_continuity.gd)
- [capture_snake_head_only.gd](../assets/2b/2bc01f533d0bac421fff3db7c8886951b3ba65873ee30328519c659234dce7ed.gd) — [versions/epsilon/tests/capture_snake_head_only.gd](../../versions/epsilon/tests/capture_snake_head_only.gd)
- [capture_snake_head_turn.gd](../assets/37/37877e033f5cddb987b971e0c8b352b1ca6b851aab4fe8318d9bb4c8478b10c8.gd) — [versions/epsilon/tests/capture_snake_head_turn.gd](../../versions/epsilon/tests/capture_snake_head_turn.gd)
- [test_snake_approved_head.gd](../assets/ce/ce972738e4a58822e28f8b66479c36a8948f44c5fb0902f7020514ab2ed70462.gd) — [versions/epsilon/tests/test_snake_approved_head.gd](../../versions/epsilon/tests/test_snake_approved_head.gd)
- [test_snake_rig.gd](../assets/3c/3ce9f10c219c67bcd7c5dd356a3dc16c558bc5bc92da6859f55cd50f2ea2f746.gd) — [versions/epsilon/tests/test_snake_rig.gd](../../versions/epsilon/tests/test_snake_rig.gd)
- [test_snake_skin_cloth.gd](../assets/84/846dc2c9b6e014606ab299238545d9b7cc31837fa240a1f902d79dd5c6f457fd.gd) — [versions/epsilon/tests/test_snake_skin_cloth.gd](../../versions/epsilon/tests/test_snake_skin_cloth.gd)
- [pack_snake_head_only.gd](../assets/b9/b9607223bafb2eda9e9853557f4e8b41616f9ba6ed9487de78b4f986b6275759.gd) — [versions/epsilon/tools/pack_snake_head_only.gd](../../versions/epsilon/tools/pack_snake_head_only.gd)

## Related documentation

- [Dressed and bare replay](../../versions/epsilon/art/previews/round-26-snake-heads/head-only-turns-v7.mp4)
- [All 32 isolated heads](../../versions/epsilon/art/previews/round-26-snake-heads/head-directions-v7.png)
- [Art, capture and reproduction notes](../../versions/epsilon/art/previews/round-26-snake-heads/README.md)

## Archive record

97 source files, 88 distinct file contents. [Entry metadata](../entries/r21-07-snake-head-only-v7.json) · [Snapshot hashes and provenance](../index.json)
