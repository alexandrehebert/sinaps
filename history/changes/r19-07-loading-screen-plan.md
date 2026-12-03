# Plan startup and arena loading screens

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r19-05-wall-shadow-v11.md) · [Next change](r20-01-software-factory-foundation.md)

Make the loading screen an explicit Epsilon Web proof and playable solo deliverable.

Status: documentation. Change date: 2026-11-28.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

The game design already listed Loading and offline, but the roadmap did not define its delivery or acceptance checks. The plan now covers a lightweight pre-engine Web loader, arena preparation, measured progress or indeterminate status, failure and retry, localization, safe areas, reduced motion and explicit gameplay start.

This is a planning change. Loading-screen implementation, visual review and desktop and phone acceptance remain pending. Existing unrelated artwork and Web-proof work are outside this task.

## Verification

Documentation reviewed for consistent screen flow and milestone acceptance. The unscoped history check reports unrelated unrecorded artwork and Web-proof artifacts in the shared checkout; those files are outside this task. The scoped factory gate validates this delivery. No runtime or device checks apply to this documentation-only change.

```sh
python3 history/tools/history.py check
python3 history/tools/history.py build
python3 tools/factory.py verify --session epsilon-loading-screen-plan
```

## Sources, prompts and reports

- [GAME-DESIGN.md](../assets/75/757867383cd8a1823e35b9f3610f832a7787665f35a4ad8b57530f3200480b14.md.txt) — [versions/epsilon/GAME-DESIGN.md](../../versions/epsilon/GAME-DESIGN.md)
- [PLAN.md](../assets/b8/b81b25853a33a106d6fd0f40709f07dec19d5cff7b19e3b3e34816cb14e618f6.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)

## Archive record

2 source files, 2 distinct file contents. [Entry metadata](../entries/r19-07-loading-screen-plan.json) · [Snapshot hashes and provenance](../index.json)
