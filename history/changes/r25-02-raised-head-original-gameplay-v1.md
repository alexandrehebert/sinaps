# Raised head on the original Twilight gameplay board

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r25-01-original-snake-directions-v1.md) · [Next change](r25-03-raised-head-height-shadow-v2.md)

Made the original arena crop the working reference for a raised-neck Charlie study and composed a static East pose at Epsilon game scale.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

The exact source extracts retain both the illustrated board and the full gameplay panel. The new silhouette comes from a local generated patch on the original board. The native playfield measures 672 × 576 at 48 px per tile, and the full viewport measures 1200 × 900.

The short upright neck keeps the body grounded. Turn review should carry a single bandana knot on a continuous anatomical attachment. This delivery covers a still-image mockup and does not exercise live motion.

## Verification

Both reference crops match the original pixels, all changes to the source composition are bounded to the local snake patch before scaling, and the viewport playfield equals the native mockup pixel for pixel. All 27 history and factory unit tests passed. Motion, direction registration and live rendering were not tested.

```sh
/tmp/sinaps-snake-directions.7C2R3G/gameplay-crop epsilon/art/previews/round-01/a-twilight-v1.png epsilon/art/previews/round-14-arena/audit/original-arena-v1.png art/raised-head-original-gameplay-v1
/tmp/sinaps-snake-directions.7C2R3G/gameplay-preview art/raised-head-original-gameplay-v1
sips -g pixelWidth -g pixelHeight art/raised-head-original-gameplay-v1/*.png
Visual review of the exact gameplay panel, native playfield and full viewport mockup
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
```

## Images and artwork

### generated-raised-head-v1.png

![generated-raised-head-v1.png](../assets/76/7650d2a4dc09397a5195f6835bd81e23333c328468a8ba98ba0957b827f744aa.png)

Live source: [art/raised-head-original-gameplay-v1/generated-raised-head-v1.png](../../art/raised-head-original-gameplay-v1/generated-raised-head-v1.png)

### original-native-playfield-v1.png

![original-native-playfield-v1.png](../assets/08/0815937a843a4e7371aa6201243b9d0080212b03e09afb64acb5d05715cac4a3.png)

Live source: [art/raised-head-original-gameplay-v1/original-native-playfield-v1.png](../../art/raised-head-original-gameplay-v1/original-native-playfield-v1.png)

### original-twilight-arena-reference-v1.png

![original-twilight-arena-reference-v1.png](../assets/72/72004334cf1718eea65572d8993d8954b5b41a8c08f76d4af45f5fe4b3b217a2.png)

Live source: [art/raised-head-original-gameplay-v1/original-twilight-arena-reference-v1.png](../../art/raised-head-original-gameplay-v1/original-twilight-arena-reference-v1.png)

### original-twilight-gameplay-panel-v1.png

![original-twilight-gameplay-panel-v1.png](../assets/35/350bf858ce65f3882425c42a370ee4d02f11f653f1c820f154a047d117807068.png)

Live source: [art/raised-head-original-gameplay-v1/original-twilight-gameplay-panel-v1.png](../../art/raised-head-original-gameplay-v1/original-twilight-gameplay-panel-v1.png)

### raised-head-native-playfield-v1.png

![raised-head-native-playfield-v1.png](../assets/bd/bdc5ba7848c2812bda066c8d7cfd9d2f7494f0a2cd7ba44377202ed2e83dd83e.png)

Live source: [art/raised-head-original-gameplay-v1/raised-head-native-playfield-v1.png](../../art/raised-head-original-gameplay-v1/raised-head-native-playfield-v1.png)

### raised-head-native-viewport-v1.png

![raised-head-native-viewport-v1.png](../assets/01/016824663b55d899022c3f36069df720b2e47299ade8ec8256679e0c9bb42256.png)

Live source: [art/raised-head-original-gameplay-v1/raised-head-native-viewport-v1.png](../../art/raised-head-original-gameplay-v1/raised-head-native-viewport-v1.png)

## Sources, prompts and reports

- [README.md](../assets/04/04b16b0c578f650ed771b1c0a881fcd412257ea3e82409eacb00db2b9e34cf51.md.txt) — [art/raised-head-original-gameplay-v1/README.md](../../art/raised-head-original-gameplay-v1/README.md)
- [prompt-v1.txt](../assets/da/da7d30cddee9d7b2da7004cf798cd41e725c1944ee795b3b64dbac702a78238d.txt) — [art/raised-head-original-gameplay-v1/prompt-v1.txt](../../art/raised-head-original-gameplay-v1/prompt-v1.txt)
- [verification-v1.txt](../assets/c0/c0d3f01ea085e96937d3d09fe7f1aff84794cb8613ea8164346987f1b69db661.txt) — [art/raised-head-original-gameplay-v1/verification-v1.txt](../../art/raised-head-original-gameplay-v1/verification-v1.txt)
- [PLAN.md](../assets/ee/ee81516b12779c27525a9c6352e0bb3e4840d02049a828e812d70a7f92d24fd4.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)

## Archive record

10 source files, 10 distinct file contents. [Entry metadata](../entries/r25-02-raised-head-original-gameplay-v1.json) · [Snapshot hashes and provenance](../index.json)
