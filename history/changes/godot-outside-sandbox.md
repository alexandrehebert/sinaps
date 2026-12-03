# Launch Godot outside the Codex sandbox

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](epsilon-workflow-scope.md) · [Next change](versions-folder-reorganization.md)

Require outside-sandbox execution from the first Godot launch in Epsilon and Foxtrot, including headless commands and scripts that start the engine.

Status: documented. Change date: 2026-12-01.

Files first archived on 2026-12-01. This page displays immutable snapshots; source links open working files.

## What changed

Recent macOS crashes aborted during application registration before a scene loaded. The shared instructions name the project launchers and specify how to report an unavailable launch path.

## Verification

All 18 Epsilon headless suites passed. Earlier outside-sandbox graphical startup checks on this Mac exited cleanly for both Epsilon and Foxtrot. The archive and changed documentation links passed. The repository-wide gate reported a pre-existing link from the Foxtrot animation skill to the missing foxtrot/animation/README.md.

```sh
SINAPS_CHECK_REPORT_DIR=$(mktemp -d /tmp/sinaps-godot-checks.XXXXXX) epsilon/tools/check_godot.sh (outside the restricted sandbox)
python3 history/tools/history.py build
python3 tools/factory.py verify --session godot-outside-sandbox
```

## Sources, prompts and reports

- [AGENTS.md](../assets/7a/7a97dd63279522690d5c872e195cce92fd02bbe96ea76bf458a5fd92f36c4e6e.md.txt) — [AGENTS.md](../../AGENTS.md)
- [AGENTS.md](../assets/d4/d46884b629df66b1df163964ddf8544ad7a9c7ff8b4f6c66206d5d2a16976720.md.txt) — [versions/epsilon/AGENTS.md](../../versions/epsilon/AGENTS.md)
- [PLAN.md](../assets/fa/fa8f87b90adc089700cc45af8645c8088ee2e552454c69361cbb60042ee57ba9.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/f6/f6da12856b53e089acf6cfb434c13982b327df8a435197668c625c6d6fa81bf9.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)

## Archive record

4 source files, 4 distinct file contents. [Entry metadata](../entries/godot-outside-sandbox.json) · [Snapshot hashes and provenance](../index.json)
