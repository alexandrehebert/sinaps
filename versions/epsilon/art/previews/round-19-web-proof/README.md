# Grid-aligned arena · Web proof v2

**Arena now uses logical grid placement in both the browser and native entry points.** Charlie's body follows the same cell-centered path as Motion study, and each food's main edible volume is centered on its logical cell. Arena freezes the initial state; Motion study advances that same renderer and route. Switching back restores the initial geometry and food. Original illustration coordinates are historical comparison data and are no longer selected by the active arena.

The panel remains 744 × 764 with 48 px logical cells, the fitted East head, continuous body and tail, existing paint and shadows. Rounded turns stay inside their designated corner cells. Movement interpolates between cell centers. **Grid** toggles the visible guides; placement is grid-aligned with the guides on or off.

![Cell-centered native Arena with guides](v2/native/arena-panel-guides.png)

[Download Web grid v2](v2/sinaps-web-grid-v2.zip) · [Final browser checks](v2/browser-final/browser-report.json) · [Native Arena/motion pixel check](v2/native/grid-pixel-check.json)

## Open or rebuild

The running local review is available at [localhost](http://127.0.0.1:8765/). Refresh it, choose **Open review**, and use **Arena** or **Motion study**. English and French controls support guides, shadows, pause/resume and restart. Browser backgrounding pauses motion; returning requires explicit Resume. Language selection is session-only.

The native project and [arena launcher](../../../Launch-arena.command) open the same grid arena. Run from the repository root:

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon presentation/web_review.tscn
python3 versions/epsilon/tools/export_web.py
python3 -m http.server 8765 --bind 127.0.0.1 --directory versions/epsilon/.tools/web-proof-v1
```

The export command retains its existing temporary output directory. The retained v1 and v2 ZIPs are separate immutable packages. Extract all files together and serve the directory through HTTP on localhost or HTTPS on a host; direct file opening does not run the engine.

Use the exact engine and template pins in [web-toolchain.json](../../../tools/web-toolchain.json): Godot `4.6.3.stable.official.7d41c59c4` and the matching single-threaded release template. Obtain the official [export-template archive](https://github.com/godotengine/godot-builds/releases/download/4.6.3-stable/Godot_v4.6.3-stable_export_templates.tpz), verify its SHA-256, and extract `templates/web_nothreads_release.zip` into `versions/epsilon/.tools/web-templates/4.6.3.stable/`. The exporter checks the inner template hash before building. This Compatibility build requires WebGL 2.0 and WebAssembly and does not require cross-origin isolation headers. [Godot Web export documentation](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_for_web.html)

The existing loader remains visible from the explicit start gesture through the first rendered Godot frame, with measured or indeterminate progress and localized retry after engine-script or package download failure. This is an art/movement review, with no playable-solo rules, audio, PWA cache or offline installation behavior.

## Verified v2 evidence

- All **15 shared Godot suites** pass. The strengthened Web suite checks food-volume centers and walkable cells, initial head/tail centers, actual body-section grid axes at six motion states, frozen stability, identical initial geometry and route in both modes, reset on return, translated controls, responsive bounds and explicit focus resume. [Suite reports](../../exports/engine-validation/web-grid-v2/)
- Native clean Arena and paused initial Motion study frames are **identical in every RGBA pixel** at 744 × 764. The capture also records guides, English/French desktop, narrow portrait and landscape states. The default native project launches the corrected Arena successfully. [Native captures](v2/native/) · [Pixel report](v2/native/grid-pixel-check.json)
- **Nine Chromium 158.0.8127.18 browser checks** pass against the rebuilt package. They check stationary Arena pixels, exact restoration of those pixels after motion, pause/resume and focus, guides/shadows, packaged French text, resized layouts, interrupted downloads and touch-emulated retry. No unexpected script, resource or JavaScript errors occur. [Final report](v2/browser-final/browser-report.json)

The v2 payload is **39,394,255 bytes**, with a deterministic gzip estimate of **10,400,163 bytes**. The retained ZIP is 10,401,735 bytes. Local startup reached the review in approximately 1.8 seconds on this machine; this is not a phone or network-performance target. Hosting must enable compression to approach the gzip estimate. [Build hashes and sizes](v2/build-report.json)

![Browser Arena in French](v2/browser-final/desktop-fr.png)

![Portrait Arena](v2/browser-final/portrait-fr.png)

## Repeat the checks

```sh
SINAPS_CHECK_REPORT_DIR=versions/epsilon/.tools/web-grid-check-reports versions/epsilon/tools/check_godot.sh
node versions/epsilon/tools/check_web.cjs http://127.0.0.1:8765/ versions/epsilon/.tools/web-grid-browser-results
```

The browser check uses Playwright. If needed, install `playwright@1.62.1` under `versions/epsilon/.tools/browser-check` and install its Chromium binary. `SINAPS_PLAYWRIGHT_MODULE` and `SINAPS_CHROMIUM` can select existing installations. On Codex/macOS, use the documented outside-sandbox Godot/browser launch path. Native captures use `versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_web_review.gd --audio-driver Dummy`; choose a fresh output version before repeating retained captures.

## Retained history and limits

[V1's package](v1/sinaps-web-proof-v1.zip), [desktop report](v1/browser-v5/browser-report.json), [cache-free rebuild](v1/clean-rebuild-report.json) and [pack comparison](v1/pack-comparison.json) remain archived. They record the earlier illustration-based default and the initial export/toolchain proof, including eleven exporter unit tests. The cache-free rebuild evidence applies to v1; it was not repeated for this grid-placement correction. V2's earlier browser run is retained in [browser](v2/browser/), followed by the final package run in [browser-final](v2/browser-final/).

Real iPhone Safari and Android Chrome acceptance, slow/cached loading measurements, safe areas, reduced-motion review, audio activation when sound exists, storage, a clean Git checkout build and byte reproducibility remain open. The playable solo still needs collision-validated steering, joystick, selection/result flow and arena loading. Corrected placement does not grant new artistic approval to pending artwork or wall/canopy corrections.
