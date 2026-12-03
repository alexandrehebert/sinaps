# Use grid placement in the current native and browser arena

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r20-05-web-proof-build-guide.md) · [Next change](r21-01-biome-mechanism-preproduction.md)

Replace the illustration-derived browser default with a frozen cell-centered arena sharing the motion renderer, and make it the native project and arena-launcher default.

Status: verified grid placement. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre rejected original illustration coordinates for the current implementation. Arena now instantiates the same grid-route renderer as Motion study, freezes its initial state and centers each food by its measured edible-volume rectangle on its logical cell. The head and tail begin on cell centers; body straights follow cell-center axes and rounded turns stay inside their designated corner cells. Historical comparison tools and archived reference artwork remain preserved.

Arena and Motion study now use identical initial geometry, textures, anchors, route and shadow projection. Switching to motion starts from this state; returning to Arena resets food, growth, digestion and pose and disables advancement. Guides display the actual grid/path without changing placement. English/French labels now identify Arena and its grid-aligned state. Both the native main scene and root arena launcher open the shared wrapper.

The strengthened Godot test validates all food main-volume centers and walkable cells, initial head/tail anchors, actual rendered section axes at six motion states, frozen state stability, identical initial routes, reset-on-return, responsive translated controls and focus pause. Native captures show zero differing RGBA pixels between Arena and paused zero-time Motion study at the 744 × 764 panel and 48 px logical cell scale.

All fifteen shared Godot suites pass. Nine browser checks pass in Chromium 158.0.8127.18 against the final export, including stationary default Arena pixels and exact restoration after moving, explicit pause/resume and focus behavior, guides/shadows, French layouts and interrupted-download touch retry. The native default launch also succeeds.

The v2 payload is 39,394,255 bytes with a 10,400,163-byte deterministic gzip estimate; the retained ZIP is 10,401,735 bytes. All new captures, source changes, useful reports and package are frozen in this entry. Documentation and scoped visual instructions now make logical grid placement authoritative for current implementation while retaining the approved reference for scale and appearance.

An initial shared-suite run encountered an independently changing directional manifest/test contract; a subsequent run passes after that concurrent work became coherent. The initial native capture helper had a type-inference error corrected before successful captures. Those diagnostic logs are retained separately from final passing evidence. No unrelated directional source was edited in this change.

This corrects arena presentation and default entry points. The scene remains an East-profile movement review rather than the playable solo loop. Real-phone acceptance, new artistic approval, collision-validated steering, clean-checkout reconstruction and byte reproducibility remain open; the v1 cache-free proof was not repeated for this placement correction.

## Verification

PASS: all15 shared Godot suites with no engine/script errors in the final run; grid-specific geometry, food pivots, shared initial pose, frozen/reset and responsive/focus checks; native capture and native default launch; full decoded RGBA equality between Arena and initial Motion study; final pinned Web export and nine Chromium browser checks with no unexpected runtime errors. Expected network failures are recorded for retry scenarios. Initial capture-helper and concurrently changing directional checks are retained separately and superseded by final passing reports. History build and scoped factory gate pass. Phone/artistic/gameplay acceptance and clean-checkout/byte-reproducibility checks remain separate.

```sh
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_web_review.gd
python3 epsilon/tools/export_web.py
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_web_review.gd --audio-driver Dummy > epsilon/art/exports/engine-validation/web-grid-v2/native-capture.txt 2>&1
epsilon/tools/godot.sh --path epsilon --audio-driver Dummy --quit-after 30 > epsilon/art/exports/engine-validation/web-grid-v2/native-main.txt 2>&1
SINAPS_CHECK_REPORT_DIR=epsilon/art/exports/engine-validation/web-grid-v2 epsilon/tools/check_godot.sh > epsilon/art/exports/engine-validation/web-grid-v2/all-suites.txt 2>&1
SINAPS_PLAYWRIGHT_MODULE=/Users/axoune/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright SINAPS_CHROMIUM=/Users/axoune/Library/Caches/ms-playwright/chromium_headless_shell-1254/chrome-headless-shell-mac-arm64/chrome-headless-shell node epsilon/tools/check_web.cjs http://127.0.0.1:8765/ epsilon/art/previews/round-19-web-proof/v2/browser-final
git diff --check
python3 history/tools/history.py build
python3 tools/factory.py verify --session epsilon-web-grid-v2
```

## Images and artwork

### arena-guides-fr.png

![arena-guides-fr.png](../assets/80/809a788e6540abd9b8670f577dea05dbeadbc1c1d6c2092ff02c3855b785267d.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/arena-guides-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/arena-guides-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v2/browser/arena-guides-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser/arena-guides-fr.png)

### desktop-en.png

![desktop-en.png](../assets/ca/ca9d93c3629e0232d11aea492c71b25356d2e910ecb36d7d805551b67e67f9b6.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/desktop-en.png) · [versions/epsilon/art/previews/round-19-web-proof/v2/browser/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser/desktop-en.png)

### desktop-fr.png

![desktop-fr.png](../assets/2c/2c99d65f62278b47d43edcd7200361f4c743b7498269b32c73ec1d063c774bfd.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/desktop-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/desktop-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v2/browser/desktop-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser/desktop-fr.png)

### landscape-fr.png

![landscape-fr.png](../assets/92/9294f8d951a0a8655a5c86931b696f51ddfa4b9fd2caf963ad59fb15c57441c5.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/landscape-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/landscape-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v2/browser/landscape-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser/landscape-fr.png)

### loader-index-js-failed.png

![loader-index-js-failed.png](../assets/4a/4aee7dc830290f6bcbe7d21cca4961bbb1d17463f6c07bc5dd09cb3869653b07.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/loader-index-js-failed.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/loader-index-js-failed.png) · [versions/epsilon/art/previews/round-19-web-proof/v2/browser/loader-index-js-failed.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser/loader-index-js-failed.png)

### loader-index-js-retry-ready.png

![loader-index-js-retry-ready.png](../assets/2e/2e74723938dd50b74a288334bbfed461ae2936e67600df779879a03b84d48310.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/loader-index-js-retry-ready.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/loader-index-js-retry-ready.png) · [versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/portrait-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/portrait-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v2/browser/loader-index-js-retry-ready.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser/loader-index-js-retry-ready.png) · [versions/epsilon/art/previews/round-19-web-proof/v2/browser/portrait-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser/portrait-fr.png)

### loader-index-pck-failed.png

![loader-index-pck-failed.png](../assets/58/585669b26d9c6f21319427916f610ef4e4e1b6d38f204c71fc6adc40f537432c.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/loader-index-pck-failed.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/loader-index-pck-failed.png) · [versions/epsilon/art/previews/round-19-web-proof/v2/browser/loader-index-pck-failed.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser/loader-index-pck-failed.png)

### loader-index-pck-retry-ready.png

![loader-index-pck-retry-ready.png](../assets/a7/a7dd99e2fc05597841b705adf7cde577d79c187fc62d1fb1e7322f3398d692f6.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/loader-index-pck-retry-ready.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/loader-index-pck-retry-ready.png) · [versions/epsilon/art/previews/round-19-web-proof/v2/browser/loader-index-pck-retry-ready.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser/loader-index-pck-retry-ready.png)

### motion-guides-fr.png

![motion-guides-fr.png](../assets/82/82d94a8bb954451b583ac1a5abcf4c6c9b80666b566853617a7ba5d01b956aaa.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/motion-guides-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/motion-guides-fr.png)

### motion-paused-fr.png

![motion-paused-fr.png](../assets/2d/2d026efcb7f57577ca60e512685f1ade56d5ff1ab5ddaa3041aa7bd058d59aab.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/motion-paused-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/motion-paused-fr.png)

### motion-restarted-fr.png

![motion-restarted-fr.png](../assets/ab/abe3ff6b297f3dc5409ee77594cbb8fb605cf9c12876f68a0734c73cb7ada1ce.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/motion-restarted-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/motion-restarted-fr.png)

### narrow-fr.png

![narrow-fr.png](../assets/03/03d231a9e989e6b0d87e552e32c628837a3d840a0576be129e79b3ff73469f3b.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/narrow-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/narrow-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v2/browser/narrow-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser/narrow-fr.png)

### motion-guides-fr.png

![motion-guides-fr.png](../assets/5b/5b1640d43de4c81880d838933750e298af50341c3c199f0705e11759eddafe6b.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser/motion-guides-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser/motion-guides-fr.png)

### motion-paused-fr.png

![motion-paused-fr.png](../assets/82/82dcca9d264ef38aaa4d620db4cf0903f6880acd8cae7c181103eec927305748.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser/motion-paused-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser/motion-paused-fr.png)

### motion-restarted-fr.png

![motion-restarted-fr.png](../assets/81/813616d85238fcd50df2e6f2255aa96a64d56d5ef7986c4bb396aaac733a6103.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/browser/motion-restarted-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser/motion-restarted-fr.png)

### arena-panel-guides.png

![arena-panel-guides.png](../assets/b1/b10c148f200bb570c0f1bb17821c10e2e3d11458b35d05a514fedda0d7169e70.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/native/arena-panel-guides.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/native/arena-panel-guides.png)

### arena-panel.png

![arena-panel.png](../assets/88/88e358c1909fb9a1fd17808f9f34efd3b2236c847ea05f1deecd27cda057eb78.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/native/arena-panel.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/native/arena-panel.png) · [versions/epsilon/art/previews/round-19-web-proof/v2/native/motion-start-panel.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/native/motion-start-panel.png)

### desktop-en.png

![desktop-en.png](../assets/4b/4be4913892d3b4db82bd36a8383f9853638e28a91d5e60d2a3eb5319344d5695.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/native/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/native/desktop-en.png)

### landscape-fr.png

![landscape-fr.png](../assets/5c/5c8393bfca895308c89e13be89e947d974a4cf03f9e95ba640393dc5dba6917b.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/native/landscape-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/native/landscape-fr.png)

### narrow-fr.png

![narrow-fr.png](../assets/bf/bf17de810aa28f329c16236558c81cde4cabb20bf02afe34690e628555fd6dc1.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/native/narrow-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/native/narrow-fr.png)

### portrait-en.png

![portrait-en.png](../assets/f1/f149b29e83a34ba6fcd350b4c53bf63cc0a62bb0f934d415ff00628ec3b106d0.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/native/portrait-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/native/portrait-en.png)

### portrait-fr.png

![portrait-fr.png](../assets/41/418d70b7de527726fa27edbefc35312690d7d247bd183bc8fa832fd812c0134f.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/native/portrait-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/native/portrait-fr.png)

### portrait-motion-fr.png

![portrait-motion-fr.png](../assets/2e/2e43b53ea542425a346c2b0ee11ce82bafcaa3f97dec875d5070c938f8e076e4.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v2/native/portrait-motion-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v2/native/portrait-motion-fr.png)

## Sources, prompts and reports

- [AGENTS.md](../assets/8b/8b6b19ed6d0eabd69f68c1dd49b6e1d2708d6c6ab9c60f060f05b756ba7720ce.md.txt) — [versions/epsilon/AGENTS.md](../../versions/epsilon/AGENTS.md)
- [ART-DIRECTION.md](../assets/c5/c529fdfa7b15558d9800fc9cf5e76b994791a517b1723bfd5fe0369af629cf7c.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/44/443eaedfbbdbd09758c49f36b57cdc81aa5bc69bd187cf9ee521488a0edb7a91.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [Launch-arena.command](../assets/98/98d59cfa0d4919b506aa9139951b60f4d776d007f24fd9081bf47527e85209cc.command) — [versions/epsilon/Launch-arena.command](../../versions/epsilon/Launch-arena.command)
- [PLAN.md](../assets/b2/b2574ddc694c5c7c7c7cbf7fd347230fc8db838a38f4ffee6d1499695efa7c5a.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/3f/3fb45f62fff6dae47f7518b2ae9375bb17da62482d4e31b02ec02e178dcbf19d.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/84/8434f61c8e774b38120ccbb4849498863d1edfd42b6356719377fa642ab042ba.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [STACK.md](../assets/c3/c31059178a5e421981ad6697712f396aa3e5e573d59fbad5b226f805cd425678.md.txt) — [versions/epsilon/STACK.md](../../versions/epsilon/STACK.md)
- [all-suites-initial-concurrent.txt](../assets/20/201cba7afe3b74beda7bc9ba9f92fe46564ec60010badbbab8202c0e08b1429a.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/all-suites-initial-concurrent.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/all-suites-initial-concurrent.txt)
- [all-suites.txt](../assets/4f/4f658f10a9d22540869c33315af5ec1052b6f0049467a9c959e5fe88456702fb.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/all-suites.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/all-suites.txt)
- [directional-integration-recheck.txt](../assets/a7/a7437e2d2335b40407b583c0c3d0761c5d1e3ca0a3be27882454bec97614500f.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/directional-integration-recheck.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/directional-integration-recheck.txt)
- [native-capture-initial-parse.txt](../assets/85/855e69011b443cd4ac4f9422b0d28cc1164ae049ad5460d26f72d2c5dc46eb81.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/native-capture-initial-parse.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/native-capture-initial-parse.txt)
- [native-capture.txt](../assets/35/35203008f5fd584f582f8fd6b1ef7baf83e64339cf4a491b0dd61ab3b9b45f09.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/native-capture.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/native-capture.txt)
- [native-main.txt](../assets/71/71ffabb4f4423965cf7ed2184aa4ade502642c80aa8beda54b27ae414dd70dcb.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/native-main.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/native-main.txt)
- [test_arena_motion_path.txt](../assets/6a/6a255d5fbfed450a7a75b1b849373f77c6e722de832b7dab358083bb558f60a0.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_arena_motion_path.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/6b/6be3b6439dad4095566a72d080810d587872a814aa6233370e6c983aad14b8f8.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_arena_motion_review.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/ed/ed522bdc200da78cb8ae7065ae81a7c6db5225574fc2fa76001c98f30ce36017.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_arena_review.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/64/647c7d9d487b673fc6ab371526392b083b50050b0ddc7a4dafbfa49797c6ecc2.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_arena_review_v2.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/9e/9e40854e660b895d846a5ddb8bfaf1884a8e2fca7a839d4cf2b5e353a3a6c16d.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_arena_review_v3.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/0e/0ec967a96953740076274e31e28f9aeb0605646f035f2254072ff07ba112e313.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_arena_review_v4.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/99/991a53e85bbb1aa28da97e0a61e1cfda9964beecd3846e0cc12a12a4ec597270.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_coordinated_head.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_coordinated_head.txt)
- [test_coordination.txt](../assets/2b/2b4f8bbdf1552253882cf252c4bf5038eff8efa37235975375372885533f91a5.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_coordination.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_coordination.txt)
- [test_directional_review.txt](../assets/6c/6c368090e7c367f4c0c9d75764f86e05c2660fa5442e9edf7e3aa05c39624743.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_directional_review.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_directional_review.txt)
- [test_food_library.txt](../assets/c2/c2985954d51eed77cc0681583a27dcd135031fc36cfc1577be77c54999750f75.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_food_library.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_food_library.txt)
- [test_reference_scene.txt](../assets/ea/ea230b3e2d8da450e10a071691eb20fbad3d3d868000e1754c080144162733d7.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_reference_scene.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_reference_scene.txt)
- [test_snake_motion_path.txt](../assets/9e/9ed967a4c4bc251d7b36505749261bd8a11b4e4e1b60be46f72d87e7cca4f188.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_snake_motion_path.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/b2/b2b002ee128c8e2d6f44b3aa3a863d17d4b8adeabd93fa2125872c6d478b7bc6.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_snake_rig.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_snake_rig.txt)
- [test_sprite_lab.txt](../assets/b7/b7dfb80ae89832ebe96a12bb5cc70c704329be128771008132c5876daffaa04a.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_sprite_lab.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_sprite_lab.txt)
- [test_web_review.txt](../assets/e6/e6001e5f4b0f3f1b2975a2507181d85b9374a2681f491a16ddeea5c40f220c4d.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/test_web_review.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/test_web_review.txt)
- [web-export.txt](../assets/35/359763379adf23d89f655175423497c7e4f32fe071a0502392869c1bdb2ca025.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/web-export.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/web-export.txt)
- [web-import.txt](../assets/61/61e9b093311c2f8118fcb07f7a527edfa294f6f8a2fd7501aa0cfdb25cf5dd84.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/web-import.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/web-import.txt)
- [web-version.txt](../assets/d9/d9a0dcda42204d1754c6daeb2394c68d89058ec1722d827941238e7cbfd384f2.txt) — [versions/epsilon/art/exports/engine-validation/web-grid-v2/web-version.txt](../../versions/epsilon/art/exports/engine-validation/web-grid-v2/web-version.txt)
- [README.md](../assets/98/98ddef910cb22c85f30f86fe72231c73ca1682192711e74277355cdc550f1365.md.txt) — [versions/epsilon/art/previews/round-19-web-proof/README.md](../../versions/epsilon/art/previews/round-19-web-proof/README.md)
- [browser-report.json](../assets/aa/aa7061d6e09618dc64e309431eaf96b27b805fab34b67885c62bb749619861d5.json) — [versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/browser-report.json](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser-final/browser-report.json)
- [browser-report.json](../assets/7f/7ff013ce079864980ce0a456490d1b70dd2f32253422416d55d20bdd9eb3344c.json) — [versions/epsilon/art/previews/round-19-web-proof/v2/browser/browser-report.json](../../versions/epsilon/art/previews/round-19-web-proof/v2/browser/browser-report.json)
- [build-report.json](../assets/2e/2e2a115a4dce9912c5c2ad15edd2f3379a9a935249df3efb476b9a7e54f35e00.json) — [versions/epsilon/art/previews/round-19-web-proof/v2/build-report.json](../../versions/epsilon/art/previews/round-19-web-proof/v2/build-report.json)
- [grid-pixel-check.json](../assets/57/5711a76cf608c025a66a5ab017dab7def7162f4defd083583466ce4a7e2082dd.json) — [versions/epsilon/art/previews/round-19-web-proof/v2/native/grid-pixel-check.json](../../versions/epsilon/art/previews/round-19-web-proof/v2/native/grid-pixel-check.json)
- [sinaps-web-grid-v2.zip](../assets/bb/bbfd8b6de3b21caeee6a8bcfda4a6e6811717de6449e7738f8a0e477f231f483.zip) — [versions/epsilon/art/previews/round-19-web-proof/v2/sinaps-web-grid-v2.zip](../../versions/epsilon/art/previews/round-19-web-proof/v2/sinaps-web-grid-v2.zip)
- [fr.po](../assets/69/69ade72e98f1f112241defc62d3473724f78d7b6355d6b2b8f29cc96777127f7.po) — [versions/epsilon/localization/fr.po](../../versions/epsilon/localization/fr.po)
- [web_review.gd](../assets/15/15092513ee59d00e3be8a67f4d2472c4d9f803ca8a90ba908c83125d8c23ed98.gd) — [versions/epsilon/presentation/web_review.gd](../../versions/epsilon/presentation/web_review.gd)
- [project.godot](../assets/89/8933965577101bbaa63ad482849db0ecf4234a791bf4c8d3941ee6853b45199e.godot) — [versions/epsilon/project.godot](../../versions/epsilon/project.godot)
- [capture_web_review.gd](../assets/f6/f6dfa71b944804996d4a326696166013af96de82db2216b64846021d9a9d6e46.gd) — [versions/epsilon/tests/capture_web_review.gd](../../versions/epsilon/tests/capture_web_review.gd)
- [test_web_review.gd](../assets/e1/e11ccb883ef2a0556f81eaa1f23990d7e52a93912b9ed730e801d3246f2ee6db.gd) — [versions/epsilon/tests/test_web_review.gd](../../versions/epsilon/tests/test_web_review.gd)
- [check_web.cjs](../assets/98/98a24375391cc1f5d6645d8b682d9e43dca6101cf177704eac87519bb3147565.cjs) — [versions/epsilon/tools/check_web.cjs](../../versions/epsilon/tools/check_web.cjs)

## Related documentation

- [Grid-aligned v2 package and verification guide](../../versions/epsilon/art/previews/round-19-web-proof/README.md)

## Archive record

79 source files, 67 distinct file contents. [Entry metadata](../entries/r20-06-grid-aligned-web-arena-v2.json) · [Snapshot hashes and provenance](../index.json)
