# Charlie pixel cohesion v1 — body palette and coarser head pigment

[Open prototype](../../../tools/launchers/Launch-charlie-2d.command) · [Native comparison](comparison-v4.png) · [4× close-up](detail-4x-v4.png) · [Turn replay](matched-turn-v4.mp4) · [Workshop](workshop-v4.png)

Alexandre described the new head-led movement as much better, but found the head's finer texture and greens inconsistent with the body and map. He wants an Octopath-inspired level of pixelisation and suggested the body/map as the reference. This revision leaves the movement, flexible body, map and original PNGs intact and changes head rendering only. No bandana is present.

## Result and comparison

All comparisons show **previous rendering on the left, updated on the right**, at identical position, head scale and underlying artwork. The context is an exact native crop of the approved Twilight Forest map screenshot. It is a visual comparison background, not new arena/lighting integration. The normal workshop retains its inspection grid.

The head uses a six-color green ramp derived from the actual retained body crop: `#1a372e`, `#29503d`, `#3b6d51`, `#568b58`, `#7d9d4a`, `#aaba4f`. Representative colors are actual source pixels nearest six RGB clusters, from the body's green rows 16–33 and x66–314. A strict green-family filter excludes the cream underside. Dark teal shadows and warm olive highlights replace the head's finer muted intermediates.

Green pigment is sampled in approximately **2 native-pixel clusters**, anchored to the local skull rather than the screen. A small luminance contrast expansion restores stronger separation before selecting the shared palette. The original alpha remains exact, preserving the existing silhouette and attachment coverage. Amber eyes, cream jaw and dark facial ink outside the eligible green/luminance family keep their original samples. This is implemented in a reversible Godot shader, not a destructive raster edit or a newly generated head drawing. No ImageGen call or new artwork prompt was used.

The **Body palette** checkbox defaults on in the main workshop. Switch it off to compare the previous head material. Plain movement, guides, routes, lengths, pause/scrub/step and all-direction controls remain. Geometry, UVs, skull/nose positions and sprite transforms are identical across the material toggle. Body pigment, original source assets, grid scale and skull-led flexible-neck motion are unchanged.

## Versions and evidence

- V1 groups pigment but permits cream into the green sampling family. It remains a trial, not final evidence. `trial-v1-head_led_palette.gd` and its shader retain that implementation.
- V2 tightens both palette/source-family filters to preserve cream. V3 uses the same material but corrects the too-tight close-up crop that clipped the East muzzle in earlier detail sheets. V3's more neutral contrast reads flat, especially diagonally.
- V4 retains the strict filter and expands only green luminance before the same six-color selection, restoring brighter olive crown/brow highlights. The independent [visual review](review-visual-v4.json) records improved volume and remaining squared patches/fine protected outlines. This is the final runtime for this entry; V2/V3 remain distinct captured comparisons.
- [Four principal directions](comparison-v4.png), [32 sampled headings](directions-v4.png), [native-size previous](before-v4.png) and [native-size matched](matched-v4.png). The [4× detail](detail-4x-v4.png) uses nearest enlargement.
- [Six-second turn replay](matched-turn-v4.mp4): 144 native 480 × 192 PNG frames at 24fps, half-speed simulation, with a camera translation following the head to keep the join visible. It uses the new material on the existing analytic path. Encoding dimensions, duration and decoded proof pass; H264 is lossy, so the archived PNGs are authoritative. The earlier V3 movie is retained separately.
- All **576 native movie frames** across V1–V4 are archived in four ZIPs with CRC and per-source SHA256 validation: [V1–V3 report](frame-archives-v1.json), [V4 report](frame-archives-v4.json).

## Verification and limits

Independent [final material checks](review-material-checks-v4.json) pass 260 assertions including the report overwrite guard (259 material checks) across 56 poses: 32 head views, eight ordered corner directions, six exact body RGB pigments, and identical vertices/UVs/body sections/head/nose/sprite transforms with the effect on/off. [Preservation checks](review-preservation-v1.json) confirm 70 source files unchanged and five movement/geometry functions byte-identical to the previous archived rig. The first palette provenance test incorrectly compared source alpha against deliberately opaque pigments; the test was corrected to exact RGB plus separate opaque-palette checks. That failed V1 report remains retained and is not passing evidence.

Final [native checks](native-checks-v4.json) confirm exact zero alpha error across eight principal/diagonal angles and identical geometry; 32 heading captures and the full workshop render without shader errors on macOS Godot 4.6.3 Compatibility / Apple M1 Pro. All 18 required Epsilon suites pass in `engine-checks-v1/` and [suites-v1.txt](suites-v1.txt). Native captures are rejected under headless rendering. Native startup and live process are checked when refreshing the prototype; this does not claim manual UI-click acceptance or Web/phone validation.

**Limits:** this is a palette and pigment-density approximation, not an authored large-scale head repaint. Original small anatomical scale shapes, some squared patches and fine protected contours remain; shading is flatter than the source in some directions. Exact Octopath pixel density has not been measured, and the user has not approved the new art. Continuous head/body material flow, exact original likeness, feeding, gameplay steering/collision, lighting integration and Web/phone performance remain separate. Preserve the head-led movement and flexible neck while refining finish; never reintroduce a rigid painted neck to hide the transition.

No commit, push, deployment or external message was performed.
