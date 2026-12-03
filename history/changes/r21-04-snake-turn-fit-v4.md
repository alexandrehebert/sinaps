# Snake v4: align the skull and neck through turns

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-03-approved-head-v3.md) · [Next change](r21-05-snake-continuity-v5.md)

Reduce the rendered skull to 85% scale and seat it on the curved neck, with the collar following the same skin surface.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Aim the rigid face from a shared neck seat to the head anchor. Bend and taper the end of the continuously textured ribbon into the skull, and fit the collar and its two tips 48 px behind the head on the same geometry.

Preserve the original East artwork, all directional paintings and the grid path. The runtime head is uniformly 15% smaller. Keep the material coordinates anchored during growth and use the same skin geometry for bare and dressed turns.

Record the next feeding pass in the coordination guide: progressively lift the head and open the jaw on approach, pounce at accepted contact, and recover smoothly from the current pose if prey disappears.

## Verification

All 17 Godot suites and 42 native macOS capture states pass. Checks cover 1,081 rig states, 188 view-boundary states, all 2,018 approved source pixels, 495 scaled rigid mesh samples and 1,394 native face samples. All 1,323 exposed skin samples retain their color across 16 fixed-pose view switches, and all 12 held-growth skin pixels match exactly. Both 438-frame H.264 replays pass decode, dimension and duration checks at 24 fps. Artistic approval, gameplay steering and real-device checks remain open.

```sh
SINAPS_CHECK_REPORT_DIR=/tmp/sinaps-turn-check epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_snake_approved_head.gd --audio-driver Dummy -- --record
swiftc -O -module-cache-path /tmp/sinaps-turn-swift-cache epsilon/tools/encode_coordination_video.swift -o /tmp/sinaps-turn-encode
/tmp/sinaps-turn-encode /tmp/sinaps-snake-motion-v4 epsilon/art/previews/round-22-snake-turn-fit/snake-motion-v4.mp4 24
/tmp/sinaps-turn-encode /tmp/sinaps-snake-motion-v4-comparison epsilon/art/previews/round-22-snake-turn-fit/skin-cloth-comparison-v4.mp4 24
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session snake-turn-fit
```

## Videos

### skin-cloth-comparison-v4.mp4

<video controls preload="metadata" src="../assets/3d/3dae39a0d0698fe0379edd03d398d9f2f26e8fa9cccf51be726b26ffb61c9b8b.mp4" poster="../assets/b4/b41a25b4286a43ebb17ad5592a882acd9db52175a9b6f216810495d303a44b08.png"></video>

[Open video](../assets/3d/3dae39a0d0698fe0379edd03d398d9f2f26e8fa9cccf51be726b26ffb61c9b8b.mp4)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/skin-cloth-comparison-v4.mp4](../../versions/epsilon/art/previews/round-22-snake-turn-fit/skin-cloth-comparison-v4.mp4)

### snake-motion-v4.mp4

<video controls preload="metadata" src="../assets/27/272c554321ce277333997c45f15a7a3b53eeea21d6f6dcb71aeadff16827cde1.mp4" poster="../assets/03/03d2239084e4f5e5d12660615d89977bccbe9c7e56a3957abd90707e4fb9fd2c.png"></video>

[Open video](../assets/27/272c554321ce277333997c45f15a7a3b53eeea21d6f6dcb71aeadff16827cde1.mp4)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/snake-motion-v4.mp4](../../versions/epsilon/art/previews/round-22-snake-turn-fit/snake-motion-v4.mp4)

## Images and artwork

### anticipation-v4.png

![anticipation-v4.png](../assets/d7/d724ffff8e82112487d5688cd264f036bcb364c83faa351e41a6cc20aaa5b892.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/anticipation-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/anticipation-v4.png)

### approved-v3-v4-comparison.png

![approved-v3-v4-comparison.png](../assets/3b/3ba6c336a77ec4401dc695277db93e80506727495c7dc7874965de0f4ae92db4.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/approved-v3-v4-comparison.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/approved-v3-v4-comparison.png)

### bite-v4.png

![bite-v4.png](../assets/a0/a01d6121e3480826764eee7468535137c33f5809ed079c06a4afffe83f80f712.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/bite-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/bite-v4.png) · [versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-feeding-0-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-feeding-0-v4.png)

### growth-v4.png

![growth-v4.png](../assets/fd/fd9fcde826a8a90d2dd97b4f4f5aa0f929457bc8c662e5098ec43c810552a679.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/growth-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/growth-v4.png)

### length-1-turn-bare-v4.png

![length-1-turn-bare-v4.png](../assets/f9/f9a0eee0dc56aee65efde0e8688c9e9bb5b91122554f62bf8058446c6b08d486.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/length-1-turn-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/length-1-turn-bare-v4.png)

### length-1-turn-v4.png

![length-1-turn-v4.png](../assets/b4/b4f92210ebe6b0007e278f0c18834669a56e0829cafa4ca8fd37694a24789d6e.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/length-1-turn-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/length-1-turn-v4.png)

### length-2-turn-bare-v4.png

![length-2-turn-bare-v4.png](../assets/ad/adb471321911fee62620c75438a9788985a9f1b9e995a0fc7a729d10c39aa1ce.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/length-2-turn-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/length-2-turn-bare-v4.png)

### length-2-turn-v4.png

![length-2-turn-v4.png](../assets/9c/9c14c375636bc953c67971d82d2264d2e156cb5e37058e37bbf9bf76e0c67b6f.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/length-2-turn-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/length-2-turn-v4.png)

### length-3-turn-bare-v4.png

![length-3-turn-bare-v4.png](../assets/82/822ec997ac8d660f6e3eef81b723268bfe3e856a9e751d5593946e9b96e39f95.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/length-3-turn-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/length-3-turn-bare-v4.png)

### length-3-turn-v4.png

![length-3-turn-v4.png](../assets/0e/0ed1f59400da3f09e638de69a357344ac74eb95bacfccca24987ba22f98d6752.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/length-3-turn-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/length-3-turn-v4.png)

### length-6-turn-bare-v4.png

![length-6-turn-bare-v4.png](../assets/80/80eb693c5d921c468cf19e77a0343ccb23c1f37f605bf6894cc9039f71434926.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/length-6-turn-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/length-6-turn-bare-v4.png)

### length-6-turn-v4.png

![length-6-turn-v4.png](../assets/70/70be0d306bafa42054a452920832f68e12917f129acbac49b726bd0a6c9763d3.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/length-6-turn-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/length-6-turn-v4.png)

### neck-growth-early-bare-v4.png

![neck-growth-early-bare-v4.png](../assets/42/42d8e418f1f7994d9d30434dfdacca0a9421328481b3de8f4871f2fd936bc090.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/neck-growth-early-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/neck-growth-early-bare-v4.png)

### neck-growth-late-bare-v4.png

![neck-growth-late-bare-v4.png](../assets/2f/2fc968ecb34e9c1c7ab58d53e6a4d07a03ee55b9c60f3a6d36434e19151e24ab.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/neck-growth-late-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/neck-growth-late-bare-v4.png)

### recovery-v4.png

![recovery-v4.png](../assets/82/8278c7eab11963bb5b5c6e6e9387c756c2b5cd33bd859027ebb873730a5e90f7.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/recovery-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/recovery-v4.png)

### route-0-feeding-1-v4.png

![route-0-feeding-1-v4.png](../assets/0a/0a9a6cddd9ec09c3a65f31e27765bb1f829a2f69bb1f5c618c4b8798a0fce602.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-feeding-1-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-feeding-1-v4.png)

### route-0-feeding-2-v4.png

![route-0-feeding-2-v4.png](../assets/01/017e3b66bc5e4750be429f556a108960c0b48a0d190a46aebc2c10a166f1f673.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-feeding-2-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-feeding-2-v4.png)

### route-0-feeding-3-v4.png

![route-0-feeding-3-v4.png](../assets/b1/b13d8cc482ead440320ed909f5d7f34304514e22e8224a398f047d7c2d27abcb.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-feeding-3-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-feeding-3-v4.png)

### route-0-turn-0-bare-v4.png

![route-0-turn-0-bare-v4.png](../assets/a0/a0d9b16d7cc6af92a9af402821145acbbdf47bded9955969af9d207648133cf6.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-0-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-0-bare-v4.png)

### route-0-turn-0-v4.png

![route-0-turn-0-v4.png](../assets/b9/b968871e31bb86373ecd5c10e4187243af4ba561d9d806afabaaeea966d47371.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-0-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-0-v4.png)

### route-0-turn-1-bare-v4.png

![route-0-turn-1-bare-v4.png](../assets/35/3591a90cca6dd48481545b3e27cb3ed7a7772e1ce69fe97608731a240415c77c.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-1-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-1-bare-v4.png)

### route-0-turn-1-v4.png

![route-0-turn-1-v4.png](../assets/fb/fb1c20682747f6bf673a81c8ae18639d53354af256fbdf98078e5a6a872c0547.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-1-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-1-v4.png)

### route-0-turn-2-bare-v4.png

![route-0-turn-2-bare-v4.png](../assets/f6/f670b580e4ea15a9e6743ada2c5e58fcf8738edf050072e30c4a06fcfa7df7c8.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-2-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-2-bare-v4.png)

### route-0-turn-2-v4.png

![route-0-turn-2-v4.png](../assets/42/42fb4c57bc657c2151779a53772a0e70a2ba78bfd1d433d4c8f135d58ff5fec1.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-2-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-2-v4.png)

### route-0-turn-3-bare-v4.png

![route-0-turn-3-bare-v4.png](../assets/f8/f8043b093c38d7c6a8ddfbe8f35deb0f0eab47977cfd84a5174ca76aa8c80a79.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-3-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-3-bare-v4.png)

### route-0-turn-3-v4.png

![route-0-turn-3-v4.png](../assets/cd/cd03597eaef24938b0177c7e7af6e83f13d928731df88db63ebf94bf040bed0a.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-3-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-0-turn-3-v4.png)

### route-1-feeding-0-v4.png

![route-1-feeding-0-v4.png](../assets/9d/9d2a577cdbf0892f7b309f32c917ee8498cf5b2a24a119429886a1e2d906e564.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-feeding-0-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-feeding-0-v4.png)

### route-1-feeding-1-v4.png

![route-1-feeding-1-v4.png](../assets/6b/6b35751baa76c45e66041bc3e8175783f134dab7a37738a6d79a8e9c8cf2aa1a.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-feeding-1-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-feeding-1-v4.png)

### route-1-feeding-2-v4.png

![route-1-feeding-2-v4.png](../assets/10/10e9618833b8b22c1ef433e27a152fb2cbb944c0b9c73f2d96a3c85e35a8d326.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-feeding-2-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-feeding-2-v4.png)

### route-1-feeding-3-v4.png

![route-1-feeding-3-v4.png](../assets/97/97b4023bc41ab5653f6296a5df9ee7ec536131f1207a600249e46b7df50f3279.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-feeding-3-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-feeding-3-v4.png)

### route-1-turn-0-bare-v4.png

![route-1-turn-0-bare-v4.png](../assets/aa/aaac906cb1ac1446e751937d1eae88f7310a7ad87c73801a6da2319a42a90ad3.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-0-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-0-bare-v4.png)

### route-1-turn-0-v4.png

![route-1-turn-0-v4.png](../assets/d5/d5bde2b6d058290ae4912edda2a2c2f75f33e405d105a490bb35ee9925f7059c.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-0-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-0-v4.png)

### route-1-turn-1-bare-v4.png

![route-1-turn-1-bare-v4.png](../assets/99/99f89374128e7aa11747e88a286bd2b153d3c5576fd4070ddf71790ed51c62be.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-1-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-1-bare-v4.png)

### route-1-turn-1-v4.png

![route-1-turn-1-v4.png](../assets/ca/ca80e9e4809dbc3bd268f1eeb36dff9fe0fd5ecb27f00ec22c93ab43e2060032.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-1-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-1-v4.png)

### route-1-turn-2-bare-v4.png

![route-1-turn-2-bare-v4.png](../assets/c0/c0e653d499017a46b7e873dedd98851a104c92dd0ee558757d2f9f03b70a60a7.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-2-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-2-bare-v4.png)

### route-1-turn-2-v4.png

![route-1-turn-2-v4.png](../assets/9a/9ae14b4a4606595b9f23185bef009ff7d2840996c1becbe1e2b5d489e7e1d92b.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-2-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-2-v4.png)

### route-1-turn-3-bare-v4.png

![route-1-turn-3-bare-v4.png](../assets/53/53e215b68db8dcc07b8b3c0765cfe547cf427e40394ccfdf90613d62e6d4f0ee.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-3-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-3-bare-v4.png)

### route-1-turn-3-v4.png

![route-1-turn-3-v4.png](../assets/ec/ec984a29c4e6845c8998900b3c6f8b33c484d4115d23cd0b4160874bbf066afb.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-3-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/route-1-turn-3-v4.png)

### skin-cloth-comparison-v4.proof.png

![skin-cloth-comparison-v4.proof.png](../assets/b4/b41a25b4286a43ebb17ad5592a882acd9db52175a9b6f216810495d303a44b08.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/skin-cloth-comparison-v4.proof.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/skin-cloth-comparison-v4.proof.png)

### snake-motion-v4.proof.png

![snake-motion-v4.proof.png](../assets/03/03d2239084e4f5e5d12660615d89977bccbe9c7e56a3957abd90707e4fb9fd2c.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/snake-motion-v4.proof.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/snake-motion-v4.proof.png)

### start-bare-v4.png

![start-bare-v4.png](../assets/e8/e8ffa04720598c672296c316551b28a1aa0135f70153295af5036b33209c00d5.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/start-bare-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/start-bare-v4.png)

### start-v4.png

![start-v4.png](../assets/38/382245cb9dcf3a9eba65d8f5926fcbb99a34003b582f66c3944fd019c8cb3593.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/start-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/start-v4.png)

### stopped-early-v4.png

![stopped-early-v4.png](../assets/1c/1c06df36c19660bf02b673d5477b8b67e180613c4f732483a7ff73816d446b1a.png)

Live source: [versions/epsilon/art/previews/round-22-snake-turn-fit/stopped-early-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/stopped-early-v4.png) · [versions/epsilon/art/previews/round-22-snake-turn-fit/stopped-late-v4.png](../../versions/epsilon/art/previews/round-22-snake-turn-fit/stopped-late-v4.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/be/be5b2389af4b93c0e1fa4a111c8dd410f371f6207c70ae04f0321a192f0cc3fd.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/42/42f1cacdf638c11681595fd739ff27e35f95ac6dcac838fbcef71d10d113cee2.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/e3/e30b4d685e08fdd44cc7619c62b4b03b75993516df59a45fbe57d80801939e97.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/83/83dbe148515fc1dfb4c5820aed2e09a78b49ab5d5b18d7a4beda9c4812913ffe.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [README.md](../assets/69/6925e9124cab0513ef40b19b183c313de22e8840cea0cf883cfdb7d612499657.md.txt) — [versions/epsilon/art/README.md](../../versions/epsilon/art/README.md)
- [README.md](../assets/d3/d3da30a459c5837470cb9028b43f135d8508d19905b1c6e87af30cb0154c2215.md.txt) — [versions/epsilon/art/previews/round-22-snake-turn-fit/README.md](../../versions/epsilon/art/previews/round-22-snake-turn-fit/README.md)
- [godot-checks-v4.txt](../assets/d0/d00940f1e9b0360d7701f6068e187dacd50d3b57eaaacce9b9b6c13f5e2f0398.txt) — [versions/epsilon/art/previews/round-22-snake-turn-fit/godot-checks-v4.txt](../../versions/epsilon/art/previews/round-22-snake-turn-fit/godot-checks-v4.txt)
- [native-checks-v4.json](../assets/8b/8b5cf8a71bfee9c861565739418a5b0b72be8872161689e78169719875b8cd2a.json) — [versions/epsilon/art/previews/round-22-snake-turn-fit/native-checks-v4.json](../../versions/epsilon/art/previews/round-22-snake-turn-fit/native-checks-v4.json)
- [skin-cloth-comparison-v4.json](../assets/b5/b54ec3f0a676409986ebf046e9c39e55ed1b5615aca2fb7d82a8d3b373dccecc.json) — [versions/epsilon/art/previews/round-22-snake-turn-fit/skin-cloth-comparison-v4.json](../../versions/epsilon/art/previews/round-22-snake-turn-fit/skin-cloth-comparison-v4.json)
- [snake-motion-v4.json](../assets/ca/caff710fb418f484e066b77a886fc358688cf195b037444036a096ba6764781c.json) — [versions/epsilon/art/previews/round-22-snake-turn-fit/snake-motion-v4.json](../../versions/epsilon/art/previews/round-22-snake-turn-fit/snake-motion-v4.json)
- [snake_review.gd](../assets/02/02a3e6ad808c7e16877e509facd815deb5c874c2dd08e5ca7a41db2f3532cb7d.gd) — [versions/epsilon/presentation/snake_review.gd](../../versions/epsilon/presentation/snake_review.gd)
- [snake_rig.gd](../assets/96/96e2a3c34db1cc961c6a9b62e8cee07590d168a37d9c5be00c259c785441cbe8.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [capture_snake_approved_head.gd](../assets/b5/b5e7cc839791522121d21770a22fbca971a342219c36c62cfd3e04566a4da94d.gd) — [versions/epsilon/tests/capture_snake_approved_head.gd](../../versions/epsilon/tests/capture_snake_approved_head.gd)
- [test_snake_approved_head.gd](../assets/d0/d0bd7eff9db1bcd46b3ee81cc6c6e5af5c4f29be8375f91bc669ee0230745b57.gd) — [versions/epsilon/tests/test_snake_approved_head.gd](../../versions/epsilon/tests/test_snake_approved_head.gd)
- [test_snake_rig.gd](../assets/61/61f6249b807a4ad2c874fc1832725c358dfb3e16a34a4c41e7cb1fd48a09d9cf.gd) — [versions/epsilon/tests/test_snake_rig.gd](../../versions/epsilon/tests/test_snake_rig.gd)
- [test_snake_skin_cloth.gd](../assets/15/151d4154e90ef3d79670a7c63a2e087489866b4a2c73ca179f821e97ac6c657c.gd) — [versions/epsilon/tests/test_snake_skin_cloth.gd](../../versions/epsilon/tests/test_snake_skin_cloth.gd)

## Related documentation

- [Native turn evidence and reproduction](../../versions/epsilon/art/previews/round-22-snake-turn-fit/README.md)
- [Dressed and bare motion comparison](../../versions/epsilon/art/previews/round-22-snake-turn-fit/skin-cloth-comparison-v4.mp4)
- [Approved, v3 and v4 comparison](../../versions/epsilon/art/previews/round-22-snake-turn-fit/approved-v3-v4-comparison.png)
- [Previous approved head correction](r21-03-approved-head-v3.md)

## Archive record

63 source files, 61 distinct file contents. [Entry metadata](../entries/r21-04-snake-turn-fit-v4.json) · [Snapshot hashes and provenance](../index.json)
