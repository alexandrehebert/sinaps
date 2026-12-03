# Exempt Markdown housekeeping from change history

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r20-02-keep-gameplay-guides-current.md) · [Next change](r20-04-epsilon-web-proof-v1.md)

Allow declared typo, formatting and broken-link repairs in existing Markdown to pass without a history entry. Gameplay, animation and visual changes still require evidence.

Status: verified tooling. Change date: 2026-11-28.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

Allow declared typo, formatting and broken-link repairs in existing Markdown to pass without a history entry. Gameplay, animation and visual changes still require evidence.

## Verification

Factory regression tests and whitespace checks passed.

```sh
python3 -m unittest discover -s tools -p 'test_*.py'
git diff --check
```

## Sources, prompts and reports

- [AGENTS.md](../assets/c8/c89500d68d6da7eedd1a7bc903b94ed84a50763b6c567de9b85c934b513d4c38.md.txt) — [AGENTS.md](../../AGENTS.md)
- [FACTORY.md](../assets/ba/ba6fb0180f1afeee977e98ce21c995193b9cb82a4fd036ba3566603c919b80c0.md.txt) — [versions/epsilon/docs/engineering/FACTORY.md](../../versions/epsilon/docs/engineering/FACTORY.md)
- [factory.py](../assets/07/07b016d3dc7e4ab1e64dd1c07f4e3057b073cf6ffc5d786a189ead85528082f2.py) — [versions/epsilon/tools/factory.py](../../versions/epsilon/tools/factory.py)
- [test_factory.py](../assets/33/33674b37b015a53547242606fba8b0e33e44891aff338dfc52fe1ad0338c49c7.py) — [versions/epsilon/tools/test_factory.py](../../versions/epsilon/tools/test_factory.py)

## Archive record

4 source files, 4 distinct file contents. [Entry metadata](../entries/r20-03-documentation-housekeeping.json) · [Snapshot hashes and provenance](../index.json)
