# Refresh Epsilon documentation and shared history navigation

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](epsilon-skill-version-scope.md)

Epsilon’s overview now opens the retained Godot review, and its roadmap points to a dedicated record of earlier visual studies.

Status: verified. Change date: 2026-12-06.

Files first archived on 2026-12-06. This page displays immutable snapshots; source links open working files.

## What changed

The overview identifies Foxtrot as the current SINAPS game. It gives the Epsilon launch command, preserves the scope of the approved fixed Twilight Forest reference, and records the bandana hold and pending moving, browser and phone review.

The roadmap keeps the remaining Epsilon work and acceptance criteria together. Earlier designs and rejected experiments stay in the visual review history with their evidence links. Epsilon’s delivery guide describes the GitHub workflow in use.

The history generator labels Epsilon links by scope. Regeneration removes a dead working-file link to a retired GitHub workflow while preserving the link to its existing immutable snapshot.

## Verification

All 9 history tests and 24 factory tests passed. The tracked diff passed the whitespace check. This was a documentation and history-navigation change. No gameplay or art acceptance was inferred.

```sh
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s versions/epsilon/tools -p 'test_factory.py'
git diff --check
```

## Sources, prompts and reports

- [history.py](../assets/01/0188d6cc3bfe7c90341556fc165ac12fb6ebb3c7e881b4cf29be0672c414be28.py) — [history/tools/history.py](../tools/history.py)
- [AGENTS.md](../assets/d8/d8947ffcafd18ce7afacd326dd34bd4816d824d85cbf71e3163b778acc2a62b8.md.txt) — [versions/epsilon/AGENTS.md](../../versions/epsilon/AGENTS.md)
- [GAME-DESIGN.md](../assets/7f/7f7c17a4439940a0714f1b097d70219834b131579ad10450f66bd1459cc9867b.md.txt) — [versions/epsilon/GAME-DESIGN.md](../../versions/epsilon/GAME-DESIGN.md)
- [PLAN.md](../assets/51/51f32290ceb3d1e974bfbeeb3acc83c154c6485a68483aeb4c0a26438d3946f4.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/00/00e7368d26838a578f2c6d9c981934e3c48455868a9344d55a509c52da8cc8f3.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [STACK.md](../assets/c7/c7e55fad54fdda57893d4faacc0172047cfbcf3ad4cdf7b19f10eb365cb437fb.md.txt) — [versions/epsilon/STACK.md](../../versions/epsilon/STACK.md)
- [REVIEW-HISTORY.md](../assets/0e/0e85ae9942603521071bf742a4c809db1192bef635d209c253efe81661b04708.md.txt) — [versions/epsilon/docs/REVIEW-HISTORY.md](../../versions/epsilon/docs/REVIEW-HISTORY.md)
- [FACTORY.md](../assets/56/5659b8ed605bb54f20cce37e41bf21075217bc4456fc466adb9e6e43a2aaf483.md.txt) — [versions/epsilon/docs/engineering/FACTORY.md](../../versions/epsilon/docs/engineering/FACTORY.md)

## Archive record

8 source files, 8 distinct file contents. [Entry metadata](../entries/epsilon-documentation-maintenance.json) · [Snapshot hashes and provenance](../index.json)
