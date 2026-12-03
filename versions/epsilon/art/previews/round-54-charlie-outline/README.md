# Charlie artwork contour v1

The flexible body previously used a narrow proportional darkening of its existing paint. It did not carry the continuous dark line visible around Charlie in the first gameplay illustration. This correction adds a dark green ink line inside both ribbon edges while retaining the earlier volume shading.

The stroke targets one native pixel with a 0.35px edge transition. Its distance comes from the screen-space UV derivative, so its width follows native render pixels instead of shrinking with the tail width. No geometry is expanded and no bitmap is repainted. The original head border remains authored paint; its existing posterior overlap treatment is unchanged. The live tail profile belongs to the concurrent tail task and is not edited here.

## Visual evidence

All comparisons use the actual forest map, 48px cells and nearest-filtered enlargement. In the paired images, **before is above and after below**. The full map images remain at native scale.

- [Original artwork detail, 5×](artwork-detail-5x-v2.png)
- [East before/after, 4×](angle-0-before-after-4x-v2.png)
- [Left-turn midpoint, 4×](turn-0-2-before-after-4x-v2.png)
- [Right-turn midpoint, 4×](turn-1-2-before-after-4x-v2.png)
- [Native map before](map-before-v2.png) · [after](map-after-v2.png)

Six static directions, ten turn samples and three additional lengths produce 19 paired comparisons. The retained v1 images use the same production shader. That first capture failed only its pause assertion because the isolated-alpha probe manually hid the shadow and the subsequent normal refresh restored it. V2 restores normal shadow state before comparing pause frames; all assertions then pass. The failed report, images and capture source remain available.

## Verification and limits

- `SINAPS_CHECK_REPORT_DIR=versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1 versions/epsilon/tools/check_godot.sh`: all 18 required suites pass.
- `versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_charlie_outline.gd -- --revision=v2`: native macOS Compatibility renderer on Apple M1 Pro; 19 comparisons, 32 headings with zero alpha differences, changed contour RGB, exact pause and unchanged runtime hashes pass.
- [Native report](native-v2.json) records exact runtime source hashes, including the concurrent tail state used during capture.

Inspection confirms a more continuous dark upper and cream-side border, including the flexible neck and taper, without changing the head paint or exposed silhouette. This is a material correction for review, not final artistic approval or Web/phone acceptance. The deferred continuous jaw/belly surface issue remains open. No changes are made to food or to source artwork.
