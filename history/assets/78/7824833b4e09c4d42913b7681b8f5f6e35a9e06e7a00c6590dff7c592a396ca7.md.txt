# Charlie on the Twilight Forest map — v3

The user selected the new2D prototype for integration. Epsilon’s main project Run and `versions/epsilon/Launch-arena.command` now open the current head-led Charlie on the approved Twilight Forest map, with the existing centered food, walls and canopy. The standalone Charlie workshop and all earlier scenes remain available.

## Open and inspect

- [Native map movie](charlie-map-v3.mp4): eight seconds,24fps,744×764, both turn senses, clean map with food and shadows.
- [Clean map](review-map-clean-v3.png), [guides on map](review-map-guides-v3.png), [desktop with2×detail](review-desktop-detail-v3.png), [all current checks](review-checks-v3.json).
- Three routes: Forest loop, Reverse loop, Tight turns. Lengths1/2/3/6/10 cells; three remains the default.
- Space pause/resume; R restart; . frame-step; timeline scrubs and pauses; speed¼/½/1/2.
- D Charlie/path/food guides; G full grid; O shadows; V live2×detail on wide windows. Subtle motion remains toggleable.
- Arena mode freezes the same current renderer. Charlie·2D replays it. Focus loss pauses and requires explicit resume.

## Deferred: one continuous cream surface

The white jaw and cream belly are one anatomical element, not two independent colour patches. Their boundary must stay aligned through turns. The existing alpha feather can fade jaw cream onto green while the body cream starts elsewhere. This defect remains open. A future surface-fit pass should stretch/compress the local flexible neck or its UV mapping to register the actual jaw and belly boundary, without a rigid head-attached neck. Integration does not fix or approve that seam.

## Integration

`charlie_map_arena.gd` extends the approved arena-v4 environment and places the existing head-led rig in a transparent672×576 board viewport at the existing origin. Native tile size remains48px, head maximum48px, body26px, local head rise6px/32px and current tail/wobble remain unchanged. No bandana. Food occupies its original measured edible-body cell centers. Three deterministic rails avoid configured wall/food centers. They demonstrate movement in context; food is not consumed and arbitrary steering/collision/feeding are not implemented here.

`map_shadow.gd` uses the actual ground body sections and selected-head footprint, removing elevation from the floor cast. Body/head casts stay screen-south3/13px, in the approved plum tint with a3pxGPU raster. The standalone rig footprint is disabled to avoid duplication. Existing food/wall/canopy shadows remain in their renderer. The detail view samples the same map viewport, not a second simulated Charlie.

The default project and native launcher use `charlie_map_review.tscn`; historical `web_review.tscn` stays intact. The selected-scene Web preset includes the new scenes and exact runtime original imagery, omitting historical preview archives. A raw-first image adapter keeps checkout PNG pixels exact and falls back to imported textures inside exported packs. The first isolated pack probe caught the old raw-only loading failure; final native pack loading passes with all36decoded runtime images, including derived East, exactly matching checkout RGBA hashes. This checks packaging/resource compatibility, not browser/WebGL or phone rendering.

## Evidence and limits

Final independent integration review passes231,540checks/495poses/209,088triangles, exact skull/body attachment, configured route placement, food centering, all current controls, modes, pause/focus and scrub/reset. Native guide/shadow toggles change pixels and restore the exact frame; pause is exact; source hashes stay stable. The export adapter leaves all14staticPNGs and192movieframes byte-identical to the preceding native pass. Desktop window layouts390×844,844×390 and1200×900 keep checked controls inside the window; this is not actual-phone verification. All18required Godot suites pass.

v1 assertions passed but clean-exit logs exposed an unparented status Label; v2 fixes ownership and picker synchronization. v3 adds the export-aware loader. All576authoritativePNGframes across three passes are CRC/source-SHA archived. Final H264 dimensions/duration/decoded proof are verified. The initial restricted importer’s editor-settings permission warning and the first failed pack probe remain with their real outcomes; they are not passing final evidence.87original art, material, path and historical scene states match the task baseline; the only pre-existing head-led code edits are the export-aware image loader calls. The main native launcher was observed running process11171 with a cleanstartup log on macOSGodot4.6.3Compatibility/M1Pro.

Exact all-angle artwork likeness, continuous cream alignment, playable steering, food contact/growth/collision envelopes, arena artistic approval and browser/phone acceptance remain open. No commit, push or deployment.
