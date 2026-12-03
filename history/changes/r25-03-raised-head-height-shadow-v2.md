# Lower head lift and separated floor shadow

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r25-02-raised-head-original-gameplay-v1.md) · [Next change](foxtrot-01-first-slice.md)

Revised the East-facing mockup at 48 px per tile with a compact neck rise and a cast shadow on the original ground lane.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

The earlier upright silhouette looked like an S turn on the floor. The new pose keeps the muzzle facing along the lane and raises the eye by approximately 17 native pixels from the original art. A visible floor gap separates the jaw from its cast shadow while the body keeps its contact shadow.

The original board remains the working reference. The edit is local to the neck, head and shadow. This still revises the pose and shadow together. Motion, directional cloth continuity and runtime appearance remain open.

## Verification

Verified the native frame sizes, exact original pixels outside the head, neck and shadow region, the matching viewport playfield and the approximate 16.6 px eye lift. All 27 history and factory unit tests passed. Runtime motion and visual acceptance remain open.

```sh
/tmp/sinaps-snake-directions.7C2R3G/gameplay-preview-v2 art/raised-head-height-shadow-v2 art/raised-head-original-gameplay-v1/original-twilight-arena-reference-v1.png
sips -g pixelWidth -g pixelHeight art/raised-head-height-shadow-v2/*.png
Visual comparison of the native v2 playfield and the original native playfield
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
```

## Images and artwork

### generated-raised-head-v2.png

![generated-raised-head-v2.png](../assets/9f/9f004bbdb006a31f1915813b98d42a23b874e90706a974af34e6b23fcd109ea2.png)

Live source: [art/raised-head-height-shadow-v2/generated-raised-head-v2.png](../../art/raised-head-height-shadow-v2/generated-raised-head-v2.png)

### raised-head-native-playfield-v2.png

![raised-head-native-playfield-v2.png](../assets/49/4909a11c6622e9f6506797eda0c00ebcc076a8e2bd7311996cfce32f1e9b4c5e.png)

Live source: [art/raised-head-height-shadow-v2/raised-head-native-playfield-v2.png](../../art/raised-head-height-shadow-v2/raised-head-native-playfield-v2.png)

### raised-head-native-viewport-v2.png

![raised-head-native-viewport-v2.png](../assets/24/2454019e7dcb21422181dcae5140722f5e3ddeef4f31961ed27977a3c603acc8.png)

Live source: [art/raised-head-height-shadow-v2/raised-head-native-viewport-v2.png](../../art/raised-head-height-shadow-v2/raised-head-native-viewport-v2.png)

## Sources, prompts and reports

- [README.md](../assets/02/0209fdf272e5d55f4f4cbc4a7ed0970bb01997eda97ace3fffcf58bbc5c8c673.md.txt) — [art/raised-head-height-shadow-v2/README.md](../../art/raised-head-height-shadow-v2/README.md)
- [prompt-v2.txt](../assets/1a/1ab3e59f5ec548676e8943a88c6280c64073eb740ff4de604f8dad45fe6d8877.txt) — [art/raised-head-height-shadow-v2/prompt-v2.txt](../../art/raised-head-height-shadow-v2/prompt-v2.txt)
- [verification-v2.txt](../assets/1b/1bd561058b72fb48b9e51d22262050d65af4fcc02c0029648b8b598c93b74803.txt) — [art/raised-head-height-shadow-v2/verification-v2.txt](../../art/raised-head-height-shadow-v2/verification-v2.txt)
- [PLAN.md](../assets/33/330b81d59a89dc3e18cb58d42bda522287c0f1fff8e6cb87775b205e454cfca3.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)

## Archive record

7 source files, 7 distinct file contents. [Entry metadata](../entries/r25-03-raised-head-height-shadow-v2.json) · [Snapshot hashes and provenance](../index.json)
