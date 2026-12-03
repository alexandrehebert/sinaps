# Build and verify the Epsilon Web review proof

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r20-03-documentation-housekeeping.md) · [Next change](r20-05-web-proof-build-guide.md)

Package the fixed Twilight Forest arena and East motion study with a pinned single-threaded Godot toolchain, responsive English/French controls, localized startup progress and retry, and explicit resume after browser focus loss.

Status: verified desktop proof. Change date: 2026-11-28.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

The Web feature selects a separate responsive wrapper while the native project keeps its existing main arena. A 744 × 764 SubViewport retains the current 48 px art grid; only the displayed panel scales. Control layouts reflow at narrow portrait and landscape widths, including translated minimum-size changes. Motion controls retain the shared scene behavior and pause through actual browser/canvas focus events.

The pre-engine HTML loader starts after an explicit gesture, reports real download progress or an indeterminate state, handles failed engine-script and package downloads with localized retry, and hands off only after Godot renders the review frame. It has no audio content, PWA cache or playable-solo flow.

The exporter validates the exact Godot version and official template SHA-256, explicitly packages dynamic scripts, scenes, art, JSON and French translations, uses fresh output staging, rejects engine errors despite zero exit codes, and records hashes and compressed-size estimates. Disabling alpha-border repair in generated PNG import recipes preserves faint authored edge colors without editing source artwork.

The current fifteen Godot suites and eleven exporter unit tests pass. The shared suite includes two directional-animation suites delivered independently. Clean and guide native panels match the retained current wall-shadow-v11 reference in every decoded RGBA pixel. Desktop headless Chromium 158.0.8127.18 passes seven browser checks for both the normal export and cache-free rebuild, including pause/resume pixels, blur, translated controls, guides/shadows, interrupted downloads and touch-emulated retry.

A separate build from 156 selected source files copies no Godot cache, PNG import metadata, original source artwork or previews. Both packs contain the same 293 resource paths; matching directory metadata covers art, scripts/shaders, JSON and French translation. Serialized scenes and generated UID/import data differ, so the two builds are not byte-identical. This reproduces an export from a cache-free source copy, not from an actual clean Git checkout.

The retained normal package contains 39,386,655 payload bytes, with a 10,398,624-byte deterministic gzip estimate. Normal local startup reached the review in about 2.2 seconds; this does not establish phone performance. Real iPhone/Android checks, visual approval, throttled-network measurements, reduced-motion review, audio activation when sound is introduced, storage behavior and the playable solo loop remain open.

Exact final and intermediate captures, package, reports and maintained sources are frozen here. Earlier failed browser/startup/layout checks were corrected before the final recorded passes. The local delivery scope was refined to the actual Web-owned sources, documentation and evidence after independent concurrent art work appeared; all original starting hashes were preserved.

## Verification

PASS: pinned normal export and cache-free source-copy export; 15 shared Godot suites; 11 exporter unit tests; native clean/guide panel comparison with zero differing RGBA pixels; seven Chromium browser checks for each final build, with no unexpected runtime errors. Interrupted-download scenarios have expected recorded network errors and successful retry. Initial restricted suite hit the documented macOS CA error and was rerun successfully outside the sandbox. Rendering fidelity, artistic approval, real-phone acceptance and bit reproducibility are separate; only the desktop/cache-free proof is delivered. Full clean-checkout, iPhone/Android, reduced motion, throttled network, audio and gameplay checks remain open. Final history build and scoped factory gate pass.

```sh
python3 epsilon/tools/export_web.py
python3 -m unittest discover -s epsilon/tools -p 'test_export_web.py' > epsilon/art/exports/engine-validation/web-proof-v1/exporter-unit-tests.txt 2>&1
SINAPS_CHECK_REPORT_DIR=epsilon/art/exports/engine-validation/web-proof-v1 epsilon/tools/check_godot.sh > epsilon/art/exports/engine-validation/web-proof-v1/all-suites.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_web_review.gd --audio-driver Dummy > epsilon/art/exports/engine-validation/web-proof-v1/native-review.txt 2>&1
python3 epsilon/tools/check_clean_web.py
SINAPS_PLAYWRIGHT_MODULE=/Users/axoune/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright SINAPS_CHROMIUM=/Users/axoune/Library/Caches/ms-playwright/chromium_headless_shell-1254/chrome-headless-shell-mac-arm64/chrome-headless-shell node epsilon/tools/check_web.cjs
SINAPS_PLAYWRIGHT_MODULE=/Users/axoune/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright SINAPS_CHROMIUM=/Users/axoune/Library/Caches/ms-playwright/chromium_headless_shell-1254/chrome-headless-shell-mac-arm64/chrome-headless-shell node epsilon/tools/check_web.cjs http://127.0.0.1:8766/ epsilon/art/previews/round-19-web-proof/v1/browser-clean-final
git diff --check
python3 history/tools/history.py build
python3 tools/factory.py verify --session epsilon-web-proof-v1
```

## Images and artwork

### desktop-en.png

![desktop-en.png](../assets/64/64fa9b2ff0d7bc5443c0082544778dfdbe160fdd51ab4cb73c1428288538913a.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/desktop-en.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/desktop-en.png)

### desktop-fr.png

![desktop-fr.png](../assets/96/96bfa6217809ac3498c24cb9724cc484def697d004abe75d8535998387c1b6b8.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/desktop-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/desktop-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/desktop-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/desktop-fr.png)

### landscape-fr.png

![landscape-fr.png](../assets/68/68dd47fccb9e6db1a0c9a2d28cba683682dd2fcd86ce99f31063dd1ccba66ba3.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/landscape-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/landscape-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/landscape-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/landscape-fr.png)

### loader-index-js-failed.png

![loader-index-js-failed.png](../assets/4a/4aee7dc830290f6bcbe7d21cca4961bbb1d17463f6c07bc5dd09cb3869653b07.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/loader-index-js-failed.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/loader-index-js-failed.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/loader-index-js-failed.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/loader-index-js-failed.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/loader-index-js-failed.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/loader-index-js-failed.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/loader-index-js-failed.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/loader-index-js-failed.png)

### loader-index-js-retry-ready.png

![loader-index-js-retry-ready.png](../assets/c2/c24a00958d72257595b885080f26982d7efd54cf28f8de8b80ec254558ae5e4a.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/loader-index-js-retry-ready.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/loader-index-js-retry-ready.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/portrait-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/portrait-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/loader-index-js-retry-ready.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/loader-index-js-retry-ready.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/loader-index-js-retry-ready.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/loader-index-js-retry-ready.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/loader-index-js-retry-ready.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/loader-index-js-retry-ready.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/portrait-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/portrait-fr.png)

### loader-index-pck-failed.png

![loader-index-pck-failed.png](../assets/58/585669b26d9c6f21319427916f610ef4e4e1b6d38f204c71fc6adc40f537432c.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/loader-index-pck-failed.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/loader-index-pck-failed.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/loader-index-pck-failed.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/loader-index-pck-failed.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/loader-index-pck-failed.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/loader-index-pck-failed.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/loader-index-pck-failed.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/loader-index-pck-failed.png)

### loader-index-pck-retry-ready.png

![loader-index-pck-retry-ready.png](../assets/b9/b9824de18806c18b61079b7428f8c79ec12aac6ec84ecf34ce58d5b9011b2882.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/loader-index-pck-retry-ready.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/loader-index-pck-retry-ready.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/loader-index-pck-retry-ready.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/loader-index-pck-retry-ready.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/loader-index-pck-retry-ready.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/loader-index-pck-retry-ready.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/loader-index-pck-retry-ready.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/loader-index-pck-retry-ready.png)

### motion-guides-fr.png

![motion-guides-fr.png](../assets/c6/c625366145d1d3cbefd994c085e303bdf03fbcd88cd20d7182e9658d8ff7b058.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/motion-guides-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/motion-guides-fr.png)

### motion-paused-fr.png

![motion-paused-fr.png](../assets/d3/d3bfa6c80edb8a021ed47fd6f6098689c384afe00b0eb81a8229e69307f49c3a.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/motion-paused-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/motion-paused-fr.png)

### motion-restarted-fr.png

![motion-restarted-fr.png](../assets/81/813616d85238fcd50df2e6f2255aa96a64d56d5ef7986c4bb396aaac733a6103.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/motion-restarted-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/motion-restarted-fr.png)

### narrow-fr.png

![narrow-fr.png](../assets/b5/b5db6198cd8ff7d043439fefb2c78015c22e28865189433730ed7a57073dc011.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/narrow-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/narrow-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/narrow-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/narrow-fr.png)

### desktop-en.png

![desktop-en.png](../assets/f4/f477327d662f3182b209e4f3b14a33652c7c5f6b57991f988df09c01f8b790d9.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/desktop-en.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v2/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v2/desktop-en.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v3/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v3/desktop-en.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/desktop-en.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser/desktop-en.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser/motion-paused-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser/motion-paused-fr.png)

### desktop-fr.png

![desktop-fr.png](../assets/65/6502944125afc0477d91b090f8b6451365514b0b9b4349212ce0c94f929f10c6.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/desktop-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/desktop-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v2/desktop-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v2/desktop-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v3/desktop-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v3/desktop-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/desktop-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/desktop-fr.png)

### landscape-fr.png

![landscape-fr.png](../assets/bc/bc7ffc6ebdcb661b0194d2e9b2db555248e850d3c4dc20376b4422ba8dd76737.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/landscape-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/landscape-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/landscape-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/landscape-fr.png)

### motion-guides-fr.png

![motion-guides-fr.png](../assets/2f/2fb4bf21b3ff42df39ef87b89f342453a72c3876447295460d04a1e06086f035.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/motion-guides-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/motion-guides-fr.png)

### motion-paused-fr.png

![motion-paused-fr.png](../assets/38/38aab600825a229565985f813d0efd855c38b16c11e8e42674ce3bf5782299a5.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/motion-paused-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/motion-paused-fr.png)

### motion-restarted-fr.png

![motion-restarted-fr.png](../assets/4c/4cd3524a60db34ea74529570f1c58e126fe5843935c353e87ba5627152ca674f.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/motion-restarted-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/motion-restarted-fr.png)

### narrow-fr.png

![narrow-fr.png](../assets/c2/c271cc6b6008d2ba9c2ecbcf8ceef08e05950a1a828d96481c90fe7880b75280.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/narrow-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/narrow-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/narrow-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/narrow-fr.png)

### portrait-fr.png

![portrait-fr.png](../assets/ea/ea9dd69dff8f5785eaeb6a7e9d4e6952273ae2cb3a647f207e01b660f5e67494.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/portrait-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/portrait-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/portrait-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/portrait-fr.png)

### browser-smoke-desktop.png

![browser-smoke-desktop.png](../assets/57/57078d923049d65ea11d192dd22a9eb231bf08a5825691dcfcef3f7068e77abd.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-smoke-desktop.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-smoke-desktop.png)

### motion-paused-fr.png

![motion-paused-fr.png](../assets/cb/cb6676e0efad7237e3abf60e8f4289445179739acf0c64241139499ccf764316.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v2/motion-paused-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v2/motion-paused-fr.png)

### motion-paused-fr.png

![motion-paused-fr.png](../assets/78/78a5c2f2221ea78b1c508cd466e001aba8479e67158c30501d15733775b6a98d.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v3/motion-paused-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v3/motion-paused-fr.png)

### motion-guides-fr.png

![motion-guides-fr.png](../assets/b4/b427e21af0ca1c03420f2aa0a7b91c3e5818568be5e7a85437fb0f184556982f.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/motion-guides-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/motion-guides-fr.png)

### motion-paused-fr.png

![motion-paused-fr.png](../assets/92/92b87a5eeddfbf6783b81016563cdb743e73f449624db54b1759812a7a191d2d.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/motion-paused-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/motion-paused-fr.png)

### motion-restarted-fr.png

![motion-restarted-fr.png](../assets/df/df24bc9f85cc783f7551b1876e1a046bb370077fd560483eeffbf983d6471a88.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/motion-restarted-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/motion-restarted-fr.png)

### motion-guides-fr.png

![motion-guides-fr.png](../assets/81/813b23a84b6826fc9a8d072e1d1e21931f40511f3baceebe126dbf691efe52f3.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/motion-guides-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/motion-guides-fr.png)

### motion-paused-fr.png

![motion-paused-fr.png](../assets/58/583c9493398bdf822c14ae11241ad41ab4674bd27e43193ab81f881bbb2821b2.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/motion-paused-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/motion-paused-fr.png)

### motion-restarted-fr.png

![motion-restarted-fr.png](../assets/63/63c2cd1711c28a4297fb102d41d17a10ebb4d93172d357ca3665581551ed0f1a.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/motion-restarted-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/motion-restarted-fr.png)

### desktop-fr.png

![desktop-fr.png](../assets/33/339d4280997731a6fd797d898d3881d19753386d753a91a0e5ca1c107d9f2a8b.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/browser/desktop-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser/desktop-fr.png)

### desktop-en.png

![desktop-en.png](../assets/71/711a503e6eb6064cf90c80493702091eafbffe90e5367e805684ccb1b1685897.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-initial/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-initial/desktop-en.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/native/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native/desktop-en.png)

### fixed-panel-guides.png

![fixed-panel-guides.png](../assets/a4/a49d5d951978c3e8a79a31f536600b70096b82a798500e095c6f98cbcaa5c99f.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-initial/fixed-panel-guides.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-initial/fixed-panel-guides.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/native/fixed-panel-guides.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native/fixed-panel-guides.png)

### fixed-panel.png

![fixed-panel.png](../assets/d6/d6f986a026b0380cf55e7615c2f09683b461d4a28847579cdf6cf9240d9f9538.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-initial/fixed-panel.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-initial/fixed-panel.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/native/fixed-panel.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native/fixed-panel.png)

### portrait-en.png

![portrait-en.png](../assets/97/972456a7f103ca538839fc4e013acc93d05fcc1a3f9c3ae0c42e318b6bc91c77.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-initial/portrait-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-initial/portrait-en.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/native/portrait-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native/portrait-en.png)

### portrait-fr.png

![portrait-fr.png](../assets/49/49167c7209308061bb893db2c0b5d61860f30e7ba6014080f281af4bd64bd674.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-initial/portrait-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-initial/portrait-fr.png)

### portrait-motion-fr.png

![portrait-motion-fr.png](../assets/bf/bf649dbfab322996d66aa7e2edf8aafe6cacd3480362037724ed0376cf422814.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-initial/portrait-motion-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-initial/portrait-motion-fr.png)

### desktop-en.png

![desktop-en.png](../assets/58/580f142747e313827b31a75a9228ea94181c9fbc82c100c172c5edac53f59d8e.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-v2/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v2/desktop-en.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/desktop-en.png)

### fixed-panel-guides.png

![fixed-panel-guides.png](../assets/25/25c6598c658be7f53e6d55a035c1e0383f41be18b77a0ad868c64b2418ab2f20.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-v2/fixed-panel-guides.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v2/fixed-panel-guides.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/fixed-panel-guides.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/fixed-panel-guides.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/fixed-panel-guides.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/fixed-panel-guides.png)

### fixed-panel.png

![fixed-panel.png](../assets/ee/ee548a72e12a036072aceb43561296cb84974cf2e3f14680058cb11a7b1b6fe1.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-v2/fixed-panel.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v2/fixed-panel.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/fixed-panel.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/fixed-panel.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/fixed-panel.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/fixed-panel.png)

### portrait-en.png

![portrait-en.png](../assets/9b/9b37ed0035b8495c69310861729bd4a489a9749603a876278959e320852baf4a.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-v2/portrait-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v2/portrait-en.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/portrait-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/portrait-en.png)

### portrait-fr.png

![portrait-fr.png](../assets/54/54a62563e9de3f8475a007ed8b323dd57815287aa72559f3374ba8acb0c67376.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-v2/portrait-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v2/portrait-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/portrait-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/portrait-fr.png)

### portrait-motion-fr.png

![portrait-motion-fr.png](../assets/0a/0a868534e4fdc2bc78d03031a2978d4f91dbfe31fb69c61337300b05fd106ccf.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-v2/portrait-motion-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v2/portrait-motion-fr.png) · [versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/portrait-motion-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/portrait-motion-fr.png)

### landscape-fr.png

![landscape-fr.png](../assets/1b/1badbb7cfd9ae22ef182bc03b20325d9bf157274106103a1c65f2cb1dc0f2652.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/landscape-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/landscape-fr.png)

### narrow-fr.png

![narrow-fr.png](../assets/a6/a67902b59bc932bb4ceac473c75db3f8be357fe0e5afd32ebeedf1f39ac68564.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/narrow-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v3/narrow-fr.png)

### desktop-en.png

![desktop-en.png](../assets/60/6015647e9f186f9f7a1b7f67e513f4fba209dec9f53bccbe0b1cf19aa38ea76d.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/desktop-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/desktop-en.png)

### landscape-fr.png

![landscape-fr.png](../assets/f2/f2efb9274f41ae92abcbc099f40aea719865b5f46bae0a1ea140c386e62ec57b.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/landscape-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/landscape-fr.png)

### narrow-fr.png

![narrow-fr.png](../assets/8b/8bde5e2242af331d01d610466f7456d44255e6cf65fc70de4477e153610dbb88.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/narrow-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/narrow-fr.png)

### portrait-en.png

![portrait-en.png](../assets/f1/f1cb8b83bb01efbedfd27690f0d011a0cb9d8bd781a99bc9772aba89338c7c48.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/portrait-en.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/portrait-en.png)

### portrait-fr.png

![portrait-fr.png](../assets/93/9366c870195ad1c2c1500057f3719c3fb458d31d924a5c5e167f094fcfb8bacd.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/portrait-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/portrait-fr.png)

### portrait-motion-fr.png

![portrait-motion-fr.png](../assets/2e/2e43b53ea542425a346c2b0ee11ce82bafcaa3f97dec875d5070c938f8e076e4.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/portrait-motion-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native-v4/portrait-motion-fr.png)

### portrait-fr.png

![portrait-fr.png](../assets/b9/b90a0aecc0de513176edc6dc2b4da47488df5207e70f76647ed10b7a588a3722.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native/portrait-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native/portrait-fr.png)

### portrait-motion-fr.png

![portrait-motion-fr.png](../assets/ba/baea58a04a60ac9a541dbf5f6da2b03e1f14003018a30671d820309074e69e76.png)

Live source: [versions/epsilon/art/previews/round-19-web-proof/v1/native/portrait-motion-fr.png](../../versions/epsilon/art/previews/round-19-web-proof/v1/native/portrait-motion-fr.png)

## Sources, prompts and reports

- [GAME-DESIGN.md](../assets/95/95d3dca3c8f24075d2c5066047faf40dc88ed707be2c9409388197c4857e1cf5.md.txt) — [versions/epsilon/GAME-DESIGN.md](../../versions/epsilon/GAME-DESIGN.md)
- [PLAN.md](../assets/17/174be5752cf5bf22f7cb0889bb2ded50af0b5bd65122cbf5b11c4f1e86fcc5ee.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/f6/f6b4fc678b2de0bc1675d6fb7af8200f446f3894ad2696a9d03fc47b7c9259f5.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/6e/6ea56fce10a852d0d04b7522fe4b656c402f0a14e10606f9eb078b0352ebb7ab.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [STACK.md](../assets/78/7852d7f8b2db67db0745066d908b82d192c424012c39aef5afe7aad992e9dc7d.md.txt) — [versions/epsilon/STACK.md](../../versions/epsilon/STACK.md)
- [all-suites.txt](../assets/de/de520e7574a556212852363a8f3b6c31bfacb77508c627028b2d9140717c1ecf.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/all-suites.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/all-suites.txt)
- [exporter-unit-tests.txt](../assets/37/378835dfcd1a3745d724bbc79aa32b8ce02046db20c8d9d4d5c73615d1fe5954.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/exporter-unit-tests.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/exporter-unit-tests.txt)
- [native-review.txt](../assets/4f/4f7c2c5191a141831db965c0d3ee91a5d9726773297eabcda42cb6b03f50fcc2.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/native-review.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/native-review.txt)
- [test_arena_motion_path.txt](../assets/2c/2c9d4196434116f353ffcb126f3eca163311ed51b35a44b5fd2dc7788551b95e.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_arena_motion_path.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/35/35b8ceef4d7e132a657380e330d363a6bc4f3b63315f24aac37a830488c7642d.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_arena_motion_review.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/81/81e22c17aa732f751c324a5e4ae600e2f9094185e5c7cd742ee65e96f7f3a051.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_arena_review.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/ad/add83b3ba56a35e488cad27bfc62e5bc2b16ad0554291e9ff2a6f6ed23beb660.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_arena_review_v2.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/00/0038ceece078833dd362bf024338b0c8f6e55864b9f6eaebbf649a73fded513a.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_arena_review_v3.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/8e/8e7f3ab55f6113c12ad9d19498a6bb99e4141be0a805840616e5178367ca010d.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_arena_review_v4.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/c4/c4bd3ab4d97b761f82b97c6e12bad33f1c0e9475da362beb1cce5b6d8941cc53.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_coordinated_head.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/ae/aed0ec8f3bd0140a9cc8ecf9a4e5bc9842ebb73213d929a89952ca670b45928f.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_coordination.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/03/03fe18e2048b66f719d82b0496eefafd0a262ae1ce426eb8f1d212a4a5dedde8.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_directional_review.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/ac/ac2eb6c63d9ad3c4c9fb12190de69217f30b22f6f15b074197bc759a11fd76ad.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_food_library.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_food_library.txt)
- [test_reference_scene.txt](../assets/48/48c54a09e49177e40cbf740f97dd715acba71386ddf6a19d9123f65f4f836004.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_reference_scene.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_reference_scene.txt)
- [test_snake_motion_path.txt](../assets/93/93d884eef5f0b935d5006a6e51ba159e3bc1e0ef28ff76b392accffa815c67b3.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_snake_motion_path.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/1b/1b5f2a05c26db99f9917b4b8d642ba81df4b37ea4585a1bb09bf14b89b64370e.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_snake_rig.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_snake_rig.txt)
- [test_sprite_lab.txt](../assets/3c/3c6266e9a86396a3707cca1c740382c97ca1ce71a2ec7b0a9f99befb7d5e2cd0.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_sprite_lab.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/80/809c82ce5ee2c6f6a617a5f2408416d6aa5fe5f3fdf970cfb9fd70dce384cb0d.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/test_web_review.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/test_web_review.txt)
- [web-export.txt](../assets/e7/e75a49267bfe3e9f08619d3aef48b83578e57dc50f87346a8b5e9c5f4e563bec.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/web-export.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/web-export.txt)
- [web-import.txt](../assets/b3/b343664fa7a0254c6e72785012297bfbbe3f3aa36ffed1243a2db9dab329232c.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/web-import.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/web-import.txt)
- [web-reimport.txt](../assets/36/363d028f2b00181f91c8d06a5cd5f231e1ed3f45ec890bc80937d936ca79e319.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/web-reimport.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/web-reimport.txt)
- [web-version.txt](../assets/3b/3bc75933bd305f3e4864d3eb77009a8175f2b4693bc2e3a34faa498f2f6ebb53.txt) — [versions/epsilon/art/exports/engine-validation/web-proof-v1/web-version.txt](../../versions/epsilon/art/exports/engine-validation/web-proof-v1/web-version.txt)
- [browser-report.json](../assets/d5/d5a67a73d71e8b42db9fc09e8171f13b453a1570b2d10b220929a4ad20cd1e5d.json) — [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/browser-report.json](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean-final/browser-report.json)
- [browser-report.json](../assets/8d/8de6c37ff36adf20dcd9daedef115abedb3f1c721547cf714b0521a6124887a4.json) — [versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/browser-report.json](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-clean/browser-report.json)
- [browser-report.json](../assets/0d/0d51122cc9323dd3ca32072df616bcda442bde1ca559c30e8e5436bf07a1977d.json) — [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v2/browser-report.json](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v2/browser-report.json)
- [browser-report.json](../assets/3b/3b94487a3034b5f2a0851a43fc2c58438526b6267ff79b4debf93ccbddbb2d84.json) — [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v3/browser-report.json](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v3/browser-report.json)
- [browser-report.json](../assets/a6/a62637458f84928ee408a0bbc38190c7397f008c649392f91f69966414ca6c74.json) — [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/browser-report.json](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v4/browser-report.json)
- [browser-report.json](../assets/c0/c05a7a9093ba7b9b3d564ad6377fd71195d0f2e8047824a39e2d446eca98b66c.json) — [versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/browser-report.json](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser-v5/browser-report.json)
- [browser-report.json](../assets/09/09c4c1b8c8b72e409c0ac2545445c6843b5b8733de880864e04149b25d59f4e8.json) — [versions/epsilon/art/previews/round-19-web-proof/v1/browser/browser-report.json](../../versions/epsilon/art/previews/round-19-web-proof/v1/browser/browser-report.json)
- [build-report.json](../assets/f9/f915fa8259d9f7d225ac6f87474dada22cbe9d27b2e8c1f5862d7ac81213a97b.json) — [versions/epsilon/art/previews/round-19-web-proof/v1/build-report.json](../../versions/epsilon/art/previews/round-19-web-proof/v1/build-report.json)
- [clean-rebuild-report-initial.json](../assets/bc/bcb6baad38d2183054df489684f11fed1abb6a3bdca88c0090833cf91fa03f0b.json) — [versions/epsilon/art/previews/round-19-web-proof/v1/clean-rebuild-report-initial.json](../../versions/epsilon/art/previews/round-19-web-proof/v1/clean-rebuild-report-initial.json)
- [clean-rebuild-report.json](../assets/91/91e7c7b88ea3ee5434ea2245b81d2ef18be19b66c67dc8abe2ba2b81ff1007e5.json) — [versions/epsilon/art/previews/round-19-web-proof/v1/clean-rebuild-report.json](../../versions/epsilon/art/previews/round-19-web-proof/v1/clean-rebuild-report.json)
- [pack-comparison-initial.json](../assets/61/6154fe224954ba7fce247558e3094beea938debcadbcc317cc39065cde9da415.json) — [versions/epsilon/art/previews/round-19-web-proof/v1/pack-comparison-initial.json](../../versions/epsilon/art/previews/round-19-web-proof/v1/pack-comparison-initial.json)
- [pack-comparison.json](../assets/79/791b376acfdc5533e9748ec25753fdcfd525fc06dfb2a4813899aeac200b29df.json) — [versions/epsilon/art/previews/round-19-web-proof/v1/pack-comparison.json](../../versions/epsilon/art/previews/round-19-web-proof/v1/pack-comparison.json)
- [pixel-comparison.json](../assets/7a/7ab2d0f45476fc764532f5624453bbf503c912876c508c57da1e4b8d9fb281e6.json) — [versions/epsilon/art/previews/round-19-web-proof/v1/pixel-comparison.json](../../versions/epsilon/art/previews/round-19-web-proof/v1/pixel-comparison.json)
- [sinaps-web-proof-v1.zip](../assets/6b/6b852ac85ef021f0c76a16dc26c99ce71ef3f07be0e085ff067a1e947d5b9a35.zip) — [versions/epsilon/art/previews/round-19-web-proof/v1/sinaps-web-proof-v1.zip](../../versions/epsilon/art/previews/round-19-web-proof/v1/sinaps-web-proof-v1.zip)
- [export_presets.cfg](../assets/c3/c384d7efdf3f047bc4832f9e2d0a1f7d0a599932a4cfb4287e90540c9d164cf1.cfg) — [versions/epsilon/export_presets.cfg](../../versions/epsilon/export_presets.cfg)
- [fr.po](../assets/7f/7f480ecda5f4619b7fbb3bc43a6c86db86d900cf7c44bb509c189427386d7c59.po) — [versions/epsilon/localization/fr.po](../../versions/epsilon/localization/fr.po)
- [review_shell.html](../assets/ea/eab8900d68c388bc03dc0acd326e928533d9e1ab9c46a05130f41f5f4c237cb6.html) — [versions/epsilon/presentation/web/review_shell.html](../../versions/epsilon/presentation/web/review_shell.html)
- [web_review.gd](../assets/41/41b265d86b45823c587497816234f3b1dc50bc3db2dfda069cdd781353dab4b4.gd) — [versions/epsilon/presentation/web_review.gd](../../versions/epsilon/presentation/web_review.gd)
- [web_review.tscn](../assets/ae/aee40ea032eac751df0f9fcd6ffcbf9f2b350ffbe108f16d8c9a2413e4af1ade.tscn) — [versions/epsilon/presentation/web_review.tscn](../../versions/epsilon/presentation/web_review.tscn)
- [project.godot](../assets/9b/9b518e11072d5b1020bee9a9539d35d1b6101bfe5131ea6b6c2ee2edc845b6c9.godot) — [versions/epsilon/project.godot](../../versions/epsilon/project.godot)
- [capture_web_review.gd](../assets/b8/b8ba3fa5a5da86d0594e11ea27dbd20228d0fee510d52b9015b61e102a757fd4.gd) — [versions/epsilon/tests/capture_web_review.gd](../../versions/epsilon/tests/capture_web_review.gd)
- [test_web_review.gd](../assets/14/14e29b4dac8e08e79abab42a6913e062331f61451295efe27f17ab564eea81bb.gd) — [versions/epsilon/tests/test_web_review.gd](../../versions/epsilon/tests/test_web_review.gd)
- [check_clean_web.py](../assets/05/05f1b3dcbf3ba750c59b068f2c532f0040668a42a28a6b77a995f684538987d3.py) — [versions/epsilon/tools/check_clean_web.py](../../versions/epsilon/tools/check_clean_web.py)
- [check_godot.sh](../assets/13/13b123da333bab12ccd675e4cbdad656baa032b7b98fa9e1902cfac05b0f48bb.sh) — [versions/epsilon/tools/check_godot.sh](../../versions/epsilon/tools/check_godot.sh)
- [check_web.cjs](../assets/93/93dd34e501501b436348bb61f96c02cc86d21e678e19bc633fafcb17100c44b3.cjs) — [versions/epsilon/tools/check_web.cjs](../../versions/epsilon/tools/check_web.cjs)
- [export_web.py](../assets/8c/8c1484b8ddf2479e935dfd077897c180a17c062450c60b8f64c664294e701c06.py) — [versions/epsilon/tools/export_web.py](../../versions/epsilon/tools/export_web.py)
- [test_export_web.py](../assets/bf/bff47b51152e597fa72b147ced9bf2cb79bac4eee8fb3aa7ef2f55d5ca3bebe1.py) — [versions/epsilon/tools/test_export_web.py](../../versions/epsilon/tools/test_export_web.py)
- [web-toolchain.json](../assets/90/90c3dc2510618b210d23d7078f30589e2077dd1aa9cc4e12b5c01ae854b71784.json) — [versions/epsilon/tools/web-toolchain.json](../../versions/epsilon/tools/web-toolchain.json)

## Related documentation

- [Web proof build and evidence guide](../../versions/epsilon/art/previews/round-19-web-proof/README.md)
- [Current Epsilon roadmap](../../versions/epsilon/PLAN.md)

## Archive record

147 source files, 106 distinct file contents. [Entry metadata](../entries/r20-04-epsilon-web-proof-v1.json) · [Snapshot hashes and provenance](../index.json)
