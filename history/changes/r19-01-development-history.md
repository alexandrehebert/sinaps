# Create the development history and main changelog

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](legacy-zeta.md) · [Next change](r19-02-motion-v7-fixed-bulge.md)

Turn screenshots into a browsable history with one page per retained change and immutable assets.

Status: documentation. Change date: 2026-11-28.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

The screenshots folder becomes history. Artwork, captures, videos, exact prompts, editable sources and reports are grouped by retained round and revision, with descriptions in English and one main changelog.

Every displayed asset is copied to a SHA-256-addressed snapshot. Identical bytes share storage. Later edits to working exports do not silently alter older pages.

The history tool records entries, rebuilds pages and checks hashes, links, media displays and source coverage. Future changes should be recorded as part of completing the work.

Older pages are reconstructed from surviving evidence. Missing dates, overwritten runtime exports and unrecorded revisions are identified explicitly.

Verification passed for all 82 pages and 807 immutable files, including complete source coverage, media displays and links. Five automated history regressions passed, covering later edits, deduplication, video fallback links, unrecorded files, corruption, removed working files and raw Markdown sources. The repository documentation link check passed as well.

```mermaid
flowchart LR
  Working[Working artwork and captures] --> Entry[One change description]
  Entry --> Snapshot[Immutable snapshots]
  Snapshot --> Page[Change page with media]
  Page --> Index[Main changelog]
  Index --> Check[Hash and coverage checks]
```

## Sources, prompts and reports

- [AGENTS.md](../assets/52/523a9615dad945a1da90b426f15fb8c3124a44882f9f94c55d611d26e663376f.md.txt) — [AGENTS.md](../../AGENTS.md)
- [README.md](../assets/73/739aa70893932c1e4746930356bf6dd4f82d17e74495915e0f35d447e4217a21.md.txt) — [README.md](../../README.md)
- [PLAN.md](../assets/31/314c284d3cc547cbbdf8e21b03b6267e4dc24136e07ce35989d67007a38683a3.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/96/96cb6f40723c3692c6405e62cd32271d287ec64db266df0710689d942a26e137.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [README.md](../assets/3b/3bbbbd1c106b8eb8ba1ff62b7a38c29e955fd5ea94b20b62668f2d1cac4d489f.md.txt) — [versions/epsilon/art/README.md](../../versions/epsilon/art/README.md)
- [food-batch-validation.txt](../assets/a8/a893b24986ebce28456220d08004c5480523cd10b92addb17c06fe1d16ec0870.txt) — [versions/epsilon/art/exports/food-batch-validation.txt](../../versions/epsilon/art/exports/food-batch-validation.txt)
- [manifest.json](../assets/19/19e2fff00d92771c605e0444337077c94993219f228b3cfc0c209862bc4f2f7b.json) — [versions/epsilon/art/manifest.json](../../versions/epsilon/art/manifest.json)
- [history.py](../assets/00/00f340a9387768971a26e75c324726fa17b29d331734cedb20480be7127bd387.py) — [history/tools/history.py](../tools/history.py)
- [test_history.py](../assets/17/17e28dacdb5fbe2703a902661053701ea6835644424d5df6052f967c7dacae44.py) — [history/tools/test_history.py](../tools/test_history.py)

## Related documentation

- [Project overview](../../README.md)
- [Epsilon art library](../../versions/epsilon/art/README.md)

## Archive record

9 source files, 9 distinct file contents. [Entry metadata](../entries/r19-01-development-history.json) · [Snapshot hashes and provenance](../index.json)
