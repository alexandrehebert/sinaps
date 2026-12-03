# Scope the SINAPS delivery workflow to Epsilon

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](foxtrot-09-b-turn-reference.md) · [Next change](godot-outside-sandbox.md)

Limit the local delivery workflow to Epsilon and its supporting documentation and tooling. Route Foxtrot work to the prototype plan and project checks.

Status: documented. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

The scoped workflow covers the delivery skill, local baseline, mandatory change record and local factory gate. Foxtrot uses its own project documentation. The current CI configuration continues to compare the whole commit.

## Verification

All 8 history tests and 19 factory tests passed. The build and the gate's archive integrity and owned-source coverage checks passed. The gate reported two pre-existing links to missing Foxtrot live-capture files. The history generator change is limited to documentation text. CI configuration and game code were outside this documentation change.

```sh
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session epsilon-workflow-scope
```

## Sources, prompts and reports

- [SKILL.md](../assets/29/29594e17c12dae9be95ed542c490ccbf345c92e16290e7772d963e130d147113.md.txt) — [.agents/skills/sinaps-delivery/SKILL.md](../../.agents/skills/sinaps-delivery/SKILL.md)
- [AGENTS.md](../assets/67/67006da65dff5b6935f51a64a49a5d85b0688ad736b9e7bc29fba3b9adf15cab.md.txt) — [AGENTS.md](../../AGENTS.md)
- [CONTRIBUTING.md](../assets/1b/1b65fd7eb77eac54d3a6f9e35b3fcfea9dea737c89de6d1330c030652a526f74.md.txt) — [CONTRIBUTING.md](../../CONTRIBUTING.md)
- [README.md](../assets/5f/5f6f8140132fa73ecd77940f07796f5dc95c8f1791adde93af367c418aba65e1.md.txt) — [README.md](../../README.md)
- [0001-evidence-based-delivery.md](../assets/1d/1d47ac778501b338efcf2b446907a5023dbd9677b728ec96cd1e749ae3223387.md.txt) — [docs/decisions/0001-evidence-based-delivery.md](../../docs/decisions/0001-evidence-based-delivery.md)
- [FACTORY.md](../assets/c3/c3c41ea67fb9bd9627d80a3d78a80ad98182b599a32256d499e913724b6ebb53.md.txt) — [versions/epsilon/docs/engineering/FACTORY.md](../../versions/epsilon/docs/engineering/FACTORY.md)
- [PLAN.md](../assets/0a/0a048d186449d153a61b285255babfc3edea4a47e890fdafd8d89616742cd307.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/d3/d391b639d0cbd8a2afc685be1bc7231e262905203b891ee117c83900a413a206.md.txt) — [versions/foxtrot/README.md](../../versions/foxtrot/README.md)
- [AGENTS.md](../assets/cf/cff1e52dfc6aa7e94f684542438412b4d070a2154aff077994339a9040037cde.md.txt) — [history/AGENTS.md](../AGENTS.md)
- [history.py](../assets/13/1337384cc6ee4e562170fb9ac05154888fb4d3a9bdaf71df9cca6e5bba2944c3.py) — [history/tools/history.py](../tools/history.py)

## Archive record

10 source files, 10 distinct file contents. [Entry metadata](../entries/epsilon-workflow-scope.json) · [Snapshot hashes and provenance](../index.json)
