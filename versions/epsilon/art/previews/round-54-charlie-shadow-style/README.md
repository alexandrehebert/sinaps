# Charlie map shadow style v1

Mandatory visual contract: Charlie’s shadow belongs to the same world as the food, walls and canopy. Shadow intensity, plum hue, pixel scale and stepped falloff are as important as anatomy and source artwork. Compare at native 48px-cell scale on the whole approved Twilight Forest map, then inspect turns and joins at nearest-neighbor enlargement. A faint smooth substitute is not acceptance.

The live shadow imports ArenaRaster’s #160f22 tint, 3px block size and opacity levels [0, .16, .30, .46, .65, .82]. Grounded body core is .82 and cast strength .65 before clustering. The shader uses the same 3x3 mean/strongest blend (24% strongest) and midpoint palette thresholds as the static environment renderer. Final RGBA8 maximum is 209/255. Walls retain their existing 86% scaling; density may vary with footprint and elevation, but Charlie has no separate washed-out palette. Do not flatten every object to identical silhouettes or opacity everywhere.

One unified body/head mask and one final opacity pass remain. World-south offset, continuous yaw footprint, actual ground/tail anchoring and height-aware contact are retained. No stacked translucent skull/body copies. Source paint, motion and deferred cream jaw/belly registration are unchanged by this task.

## Evidence

- [Whole map](review-map-after-v1.png), [before](review-map-before-v1.png).
- [East comparison](review-east-before-after-4x-v1.png): previous faint shadow left / shared map treatment right, identical current Charlie.
- [Turn movie](shadow-style-v3.mp4): 8 seconds, both turn senses, native above and 3x below. H.264 is lossy; [192 native PNG frames](native-frames-v3.zip) are authoritative.
- Final native style-v3: 32 headings; palette membership and exact 3x3 blocks for every sampled pixel; 81,774 nonzero samples; maximum .819607854. Fixed-yaw authored-face independence, pause, toggle restoration, unchanged shadow-off actor/map and stable source hashes pass.
- Final component v3: 76,519 checks / 384 poses over 32 headings, four lengths, three lifts. All 18 required engine suites pass, reports in engine-checks-v1.
- Initial headless trial used unsupported uniform-array default syntax: compiler failed despite geometry assertions passing. trial1 sources/log/status and review-checks-v1 are retained as invalid engine evidence. Removing that default (uniform initialized from shared ArenaRaster constants) fixes compilation. Component v3 and native style-v3 are final. The intermediate native v2 refused to overwrite an older temporary frame directory; its failure is retained. Final capture uses a unique directory.

Parallel soft-tail work is preserved. Context-v2 rig/tail sources retain the common actor used here; this comparison evaluates only shadows, not an older full application. Native macOS Godot 4.6.3 Compatibility / Apple M1 Pro checked. Artistic approval and browser/phone rendering remain open. No game rule changes.

Native v1 passed but subsequent parallel tail work changed actor sources. Its 192 frames remain archived separately. Final style-v3 source hashes match the current runtime; no mid-capture source changes. Native v2 static checks passed but motion was rejected by the no-overwrite guard. All generated stills/reports are preserved under their exact version names.
