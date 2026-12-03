# Tail shadow comparison notes

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-34-charlie-tail-shadow-v1.md) · [Next change](r24-37-charlie-clean-outline-v4.md)

Archive the annotated review guide for the native tail shadow comparisons.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

The review guide records the matched camera and poses, comparison order, and exposed shadow measurements for the straight run and both turn directions.

## Verification

The review guide matches the three passing native macOS comparisons and their exposed shadow counts.

```sh
SINAPS_TAIL_SHADOW_BASELINE=/tmp/sinaps-tail-shadow-baseline-v1 epsilon/tools/godot.sh --path epsilon --script res://art/previews/round-63-charlie-tail-shadow/capture-v1.gd
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-tail-shadow-v1
```

## Sources, prompts and reports

- [README.md](../assets/75/7502200c4cb2e677493b256fc28dd837bbbd2de8842ef185a680d0a3f56be545.md.txt) — [versions/epsilon/art/previews/round-63-charlie-tail-shadow/README.md](../../versions/epsilon/art/previews/round-63-charlie-tail-shadow/README.md)

## Related documentation

- [Tail shadow change and native captures](r24-34-charlie-tail-shadow-v1.md)

## Archive record

1 source files, 1 distinct file contents. [Entry metadata](../entries/r24-34-charlie-tail-shadow-v1-review-notes.json) · [Snapshot hashes and provenance](../index.json)
