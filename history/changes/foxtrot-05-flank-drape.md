# Let Charlie’s bandana drape down one flank

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](foxtrot-04-throat-folds.md) · [Next change](foxtrot-06-sluice-turn.md)

Narrow and darken the throat hem, broaden the hanging triangle behind the jaw and keep the compact knot opposite.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre said the previous bandana read as a collar and selected the same original Foxtrot art. The revised garment keeps its existing throat attachment and the two opposed anchors. The visible contact hem is narrower and the brightest paint stays on the flank. The flap uses the projected direction of gravity to extend down its sewn side.

The first drape still read narrowly from the side. The final iteration broadens the trailing edge of the folded triangle so its coral highlight and shaded panel are more visible in profile. The far fabric passes under the neck according to the view. Both native turns and the matching profile stills retain the original head and Moonwell artwork.

## Verification

Godot game checks passed 720 replay poses and seven fruit contacts. The rig passed 2,448 raised and biting fixtures, including attachment and opposite-side checks. The full 720-frame native macOS Compatibility replay rendered without errors or warnings. The captured quarter-speed turn verified all 196 frames against the same motion and art. Every bare panel matched the previous fit pixel-for-pixel, and every dressed panel changed. Both MP4s decoded at 684 × 376, 30 fps and 6.533 s. Artistic approval and other-device behavior remain open.

```sh
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/check_game.gd
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/snake_rig_check.gd -- --original
foxtrot/tools/Launch-foxtrot.command --resolution 480x300 --disable-vsync --fixed-fps 60 --quit-after 720 --log-file /private/tmp/foxtrot-flank-drape-v2-game.log
foxtrot/tools/Launch-foxtrot.command --resolution 480x300 --disable-vsync --log-file /private/tmp/foxtrot-flank-drape-v2/native.log --script res://tools/capture_bandana.gd -- /private/tmp/foxtrot-flank-drape-v2/frames /private/tmp/foxtrot-flank-drape-v2/stills (also run with flank-drape-v1 paths)
swift -module-cache-path /private/tmp/foxtrot-swift-cache epsilon/tools/encode_coordination_video.swift /private/tmp/foxtrot-flank-drape-v2/frames/slow-turn foxtrot/art/review/flank-drape-v2/slow-turn.mp4 30 (also run with flank-drape-v1 paths)
python3 history/tools/history.py build
python3 tools/factory.py verify --session foxtrot-flank-drape
```

## Videos

### slow-turn.mp4

<video controls preload="metadata" src="../assets/1f/1f4c9a65f4756f3fa66f8e2bfebf903c2974494ef7616eda9bd55262911266c1.mp4" poster="../assets/9c/9c9ce9100d1ea96442e6df61662401e285010769f0b122a0e9c00caa98b40d9e.png"></video>

[Open video](../assets/1f/1f4c9a65f4756f3fa66f8e2bfebf903c2974494ef7616eda9bd55262911266c1.mp4)

Live source: [versions/foxtrot/art/review/flank-drape-v1/slow-turn.mp4](../../versions/foxtrot/art/review/flank-drape-v1/slow-turn.mp4)

### slow-turn.mp4

<video controls preload="metadata" src="../assets/bb/bb6e9265feafdfe0a9432dc84608bcf986407e13728105d4ce282352544f3a5a.mp4" poster="../assets/dd/dd1c6ac0991cc02ea2f15e0b8acfc6f0f96044d8686715aed0f95d457cc45e9b.png"></video>

[Open video](../assets/bb/bb6e9265feafdfe0a9432dc84608bcf986407e13728105d4ce282352544f3a5a.mp4)

Live source: [versions/foxtrot/art/review/flank-drape-v2/slow-turn.mp4](../../versions/foxtrot/art/review/flank-drape-v2/slow-turn.mp4)

## Images and artwork

### slow-turn.png

![slow-turn.png](../assets/2e/2ebc2b02bfde61a9876e2b49ad17da29ab9fa14a9bc3460bb15f8922d3de2b43.png)

Live source: [versions/foxtrot/art/review/flank-drape-v1/slow-turn.png](../../versions/foxtrot/art/review/flank-drape-v1/slow-turn.png)

### slow-turn.proof.png

![slow-turn.proof.png](../assets/9c/9c9ce9100d1ea96442e6df61662401e285010769f0b122a0e9c00caa98b40d9e.png)

Live source: [versions/foxtrot/art/review/flank-drape-v1/slow-turn.proof.png](../../versions/foxtrot/art/review/flank-drape-v1/slow-turn.proof.png)

### slow-turn.png

![slow-turn.png](../assets/9c/9c2b79d71e2e6d4554f6a424d4ce2989dcc10f426ff18b0dc037fb7992d462a6.png)

Live source: [versions/foxtrot/art/review/flank-drape-v2/slow-turn.png](../../versions/foxtrot/art/review/flank-drape-v2/slow-turn.png)

### slow-turn.proof.png

![slow-turn.proof.png](../assets/dd/dd1c6ac0991cc02ea2f15e0b8acfc6f0f96044d8686715aed0f95d457cc45e9b.png)

Live source: [versions/foxtrot/art/review/flank-drape-v2/slow-turn.proof.png](../../versions/foxtrot/art/review/flank-drape-v2/slow-turn.proof.png)

## Sources, prompts and reports

- [PLAN.md](../assets/20/20f1e68f496fb4f5f1783d78bdacbe2e61349c6cb185af012efcd0b01200a9b1.md.txt) — [versions/foxtrot/PLAN.md](../../versions/foxtrot/PLAN.md)
- [README.md](../assets/6b/6be1b3f315bb0d9d9479450ce9602bfd6d4ef8d5e9372bcb768327923c71b95f.md.txt) — [versions/foxtrot/README.md](../../versions/foxtrot/README.md)
- [slow-turn.json](../assets/49/49afb972d5bfadd153b316fd1529e682095fb9627461e74317d9006a04b770cd.json) — [versions/foxtrot/art/review/flank-drape-v1/slow-turn.json](../../versions/foxtrot/art/review/flank-drape-v1/slow-turn.json)
- [slow-turn.json](../assets/31/317f4d22d760bca40acbf6e0ba2af5d3710e326ed7fbaf0ec78ccf63a635ce9a.json) — [versions/foxtrot/art/review/flank-drape-v2/slow-turn.json](../../versions/foxtrot/art/review/flank-drape-v2/slow-turn.json)
- [snake_bandana.gd](../assets/e3/e3a729661a50658fec544c27ef736e6304df34d618298c2c549fd5ed8bcdedb6.gd) — [versions/foxtrot/snake_bandana.gd](../../versions/foxtrot/snake_bandana.gd)

## Related documentation

- [Final slow turn](../../versions/foxtrot/art/review/flank-drape-v2/slow-turn.mp4)
- [Matched East profile](../../versions/foxtrot/art/review/flank-drape-v2/slow-turn.png)
- [Previous throat fit](foxtrot-04-throat-folds.md)

## Archive record

11 source files, 11 distinct file contents. [Entry metadata](../entries/foxtrot-05-flank-drape.json) · [Snapshot hashes and provenance](../index.json)
