# Food-style outline on the whole snake v3

The user requested the same outline treatment as food across the entire snake, including head and tail. V3 replaces the previous inner green line with the food renderer's actual outer silhouette recipe:

- Combined head/neck/body/tail alpha core: at least 0.55.
- One native pixel outside that core, checking the four cardinal neighbors.
- Shared plum tint `#211426`.
- Side/top ink opacity 0.60; lower ink opacity 0.84.
- Original painted snake composited over the additional ink, exactly as food is drawn over its outline.

`ArenaRaster` now names the existing food constants without changing their values. The rig passes those same constants to the live CanvasGroup shader. Food retains its existing algorithm and rendering. The whole assembled snake receives the treatment before compositing onto the map, so covered head/body joins do not gain an internal ring. Shadows and guides remain outside this group.

Original head/body surface paint and source PNGs are preserved. Existing partially transparent head paint remains intact: this change matches the food outline algorithm without converting the head artwork to binary source alpha. The current rounded tail shape and occupied movement rail are unchanged. A matching border does not establish exact anatomical or all-view artwork likeness.

## Native comparison

All paired views show **previous inner outline left / food-style outer outline right**, using the actual forest map at 48 px cells. Enlargements use nearest sampling and preserve aspect ratio.

- [Head before/after, 6×](head-before-after-6x-v1.png)
- [Rounded tail cap before/after, 6×](tail-before-after-6x-v1.png)
- [Whole East snake, 3×](angle-0-before-after-3x-v1.png)
- [Left-turn midpoint, 3×](turn-0-2-before-after-3x-v1.png) · [right-turn midpoint](turn-1-2-before-after-3x-v1.png)
- [Heads at 32 headings, 2×](head-contours-32-headings-v1.png) · [tail caps, 3×](tail-caps-32-headings-v1.png)
- [Native map before](map-before-v1.png) · [after](map-after-v1.png)

Six static directions, ten turn samples and one/two/ten-cell examples produce 19 paired map poses, with additional focused head/tail comparisons. Inspection shows a more substantial plum border outside the muzzle/crown and cream underside, with the same dark stepping around the rounded tail tip.

## Actual checks

- Required `versions/epsilon/tools/check_godot.sh`: all 18 suites pass.
- Native `capture_food_style_snake_outline.gd`: at each of 32 headings, render the assembled snake without contour, call the actual food `ArenaRaster.silhouette_ink` function on that image, and compare the premultiplied paint-over-ink result against the live shader.
- Maximum alpha error 0.002661 and RGB error 0.002052: both below one RGBA8 byte. The assertions allow one alpha byte and two RGB bytes for renderer rounding.
- Across 32 headings: 9,985 outer pixels gain coverage, including 1,609 leading-head pixels and 728 near the tail cap. Each heading has explicit head and cap additions. Zero core-paint changes and zero changes outside the food recipe.
- Exact native pause and stable owned runtime source hashes pass. Native macOS Compatibility renderer on Apple M1 Pro.
- Current map integration test, copied with only its report destination changed: 226,887 checks / 495 poses / 204,435 triangles pass.
- [Protected-source hashes](protected-sources-v3.json): 70 art, head/body surface, tail-profile and path files match the original task baseline. An initial broader check detected a concurrent `map_shadow.gd` update; that file is outside this task's ownership and was left to its owning chat. Food-oracle probes hide the shadow and compare snake paint alone.
- [Independent read-only review](independent-review-v3.txt): no blocking issue; confirms exterior placement, food tint/opacities, paint-over-ink order and full head/tail coverage.

Artistic approval and Web/phone validation remain open. The deferred cream jaw/belly alignment issue is separate. No commit, push or deployment is performed.
