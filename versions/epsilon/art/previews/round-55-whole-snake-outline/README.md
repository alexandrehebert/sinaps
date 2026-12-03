# Whole-snake artwork contour v2

The outline request covers the whole snake. The preceding pass only added body/neck edge ink and left the head's existing painted border alone. It also measured the two sides of the ribbon rather than the assembled silhouette. V2 replaces that partial treatment with one outline around the complete exposed head, neck, body and rounded tail tip.

The rig now renders its flexible ribbon and head together in a CanvasGroup. A shared shader measures the resulting alpha boundary using four adjacent native pixels and applies the same dark green ink inside that boundary. Covered overlaps do not become an internal collar. The group follows Godot's documented premultiplied-buffer conversion: [CanvasGroup reference](https://docs.godotengine.org/en/4.6/classes/class_canvasgroup.html). The original body volume shading and head surface shaders remain responsible for interior paint. Shadows and guides remain outside the group. Plain mode disables the contour.

No source PNGs, head surface shader, tail profile, movement paths or shadow materials are changed. The contour covers the rounded cap produced by the other tail task without reshaping it.

## Native comparison

Pairs show the previous body-only pass on the left and the complete-snake contour on the right, on the actual approved forest map at 48px cells.

- [Head before/after, 6×](head-before-after-6x-v2.png): crown, muzzle and lower jaw all receive the common contour.
- [Tail cap before/after, 6×](tail-before-after-6x-v2.png): the same ink follows the terminal cap and both taper sides.
- [East whole snake, 3×](angle-0-before-after-3x-v2.png)
- [Left-turn midpoint, 3×](turn-0-2-before-after-3x-v2.png) · [right-turn midpoint](turn-1-2-before-after-3x-v2.png)
- [Heads at 32 sampled headings, 2×](head-contours-32-views-v2.png) · [tail caps, 3×](tail-caps-32-headings-v2.png)
- [Native map before](map-before-v2.png) · [after](map-after-v2.png)

V1 already passed its native assertions. Independent review caught a stretched head montage; V2 uses square crops with exact 2× enlargement and adds focused head/tail pairs. V1 images and capture source remain retained. Whole-snake panels reserve room for vertical poses; use the focused images for contour inspection.

## Actual checks

- Required `versions/epsilon/tools/check_godot.sh`: all 18 suites pass.
- Native `capture_whole_snake_outline.gd -- --revision=v2`: 19 paired poses plus focused head/tail views; 32-heading contour probes; visible head and tail-tip changes at every heading; zero alpha differences, zero opaque-interior differences, exact pause and stable runtime hashes. Apple M1 Pro, native macOS Compatibility renderer.
- Current map integration test, copied here with only its report destination changed: 226,887 checks, 495 poses and 204,435 triangles pass.
- Tail profile and head surface shader hashes match this task's starting baseline.
- [Independent read-only review](independent-review-v2.txt): no blocking implementation issue; its montage/framing/integration-test recommendations are addressed.

Native on/off measurements use identical base paint and change only the shared contour switch; old/new visual pairs retain the preceding body-only material for comparison. Reports preserve exact runtime hashes. Artistic approval, Web/phone acceptance and performance benchmarking remain separate. The deferred continuous cream jaw/belly issue remains open.
