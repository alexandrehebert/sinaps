# Restore shared tail review navigation for shadow delivery

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-22-charlie-soft-tail-tip-v1.md) · [Next change](r24-23-charlie-artwork-outline-v1.md)

Restore the existing design guides’ links to the parallel tail evidence without changing its sources or acceptance status.

Status: recorded. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Shadow delivery verification found four design-document links pointing to the parallel soft-tail review README before that page existed. Added a minimal navigation page referencing the existing native captures and reports, with verification and approval explicitly left to that separate task. No existing tail file was overwritten.

This new file was created after the shadow entry had already frozen its snapshots, so its bytes are recorded separately rather than rewriting that immutable entry.

## Verification

Shared documentation links restored; no tail source edits or artistic acceptance claim.

```sh
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-shadow-style-v1
```

## Sources, prompts and reports

- [README.md](../assets/14/146c27bcfc726a529433090bfbd0f538e2474c7be78c4a591e213f07ce9b6fbe.md.txt) — [versions/epsilon/art/previews/round-54-charlie-soft-tail/README.md](../../versions/epsilon/art/previews/round-54-charlie-soft-tail/README.md)

## Archive record

1 source files, 1 distinct file contents. [Entry metadata](../entries/r24-22-charlie-shadow-style-navigation.json) · [Snapshot hashes and provenance](../index.json)
