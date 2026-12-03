# Charlie animation retrospective: recent fixes, rejected approaches and current 2D direction

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-07-charlie-2d-perspective-v2.md) · [Next change](r24-09-perspective-shared-guide-integration.md)

Consolidate the directional animation revisions, 3D detour, return to drawn 2D and fixed-camera perspective correction, with evidence limits and the remaining work.

Status: documented. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Add an English animation retrospective spanning East motion, directional v1–v18, the continuous 3D and artwork-mapping experiments, assembled eight-frame 2D turn, head-attitude concepts and latest 24-view yaw workshop. Describe why approaches changed, rejected image/collar/crossfade attempts, numeric versus visual failures and exact study entry points.

Record Alexandre's original-art likeness, thick body-under-jaw, assertive-but-cute head and no-bandana requirements. Explain board-plane yaw and gradual crown/eye/jaw/belly occlusion toward North. Preserve the distinction between exact source pixels, geometry and attachment checks, moving artistic approval, real steering/collision acceptance and platform validation.

Document the latest posterior-port calibration failures, native body texture clamping, mirrored dorsal pattern correction and rejected blank headless capture from retained reports. The retrospective summarizes existing evidence and does not rerun or claim new Godot, visual approval, browser or phone checks.

Update Epsilon README navigation and current versus retained 3D launcher descriptions, plan priorities and historical-stage wording, and production status. Clarify that directional v18 subsequently applied the v16/v17 paint targets and that the current workshop already supplies deterministic turn, length and growth fixtures while actual gameplay integration remains open.

An independent read-only audit checked chronology, verification counts and approval status, then reviewed the new guide and found stale launcher and historical future-work wording in the surrounding documents. Those findings were corrected. Existing original art, prompts, runtime code and immutable older history bindings were preserved. The concurrently delivered round 42 implementation owns its own source/media archive in r24-07; this entry freezes only the four documentation files.

## Verification

All 162 local links and heading targets pass across four maintained guides. Independent read-only evidence review completed; stale scene/status descriptions were corrected. History build, full archive/source-coverage check and scoped factory gate pass: 122 generated pages, 3786 immutable files and all four changed maintained documentation states covered. Older immutable bindings and original sources remain preserved. Engine tests and native captures were not rerun for this documentation-only change; animation results summarize retained reports and do not establish moving artistic approval, real steering/collision integration or Web/phone acceptance.

```sh
python3 - <<'PY'
from pathlib import Path
import re
files = [Path('epsilon') / name for name in ('ANIMATION-RETROSPECTIVE.md', 'README.md', 'PLAN.md', 'PRODUCTION.md')]
checked = 0
for source in files:
    for target in re.findall(r'(?<!!)\[[^\]]+\]\(([^)]+)\)', source.read_text()):
        if '://' in target or target.startswith('mailto:'):
            continue
        relative, _, anchor = target.partition('#')
        destination = source.parent / relative if relative else source
        assert destination.exists(), f'{source}: missing {target}'
        if anchor and destination.suffix == '.md':
            headings = re.findall(r'^#{1,6}\s+(.+)$', destination.read_text(), re.M)
            slugs = [re.sub(r'[^\w\- ]', '', h.lower()).replace(' ', '-') for h in headings]
            assert anchor in slugs, f'{source}: missing anchor {target}'
        checked += 1
print(f'PASS: {len(files)} documentation files, {checked} local links and heading targets')
PY
python3 history/tools/history.py build
python3 history/tools/history.py check
python3 tools/factory.py verify --session animation-documentation-retrospective
```

## Sources, prompts and reports

- [ANIMATION-RETROSPECTIVE.md](../assets/e1/e1d34c4a5f3cc4cad2113239c138e99f1491c8f2167538ae08c83923424bc1b1.md.txt) — [versions/epsilon/ANIMATION-RETROSPECTIVE.md](../../versions/epsilon/ANIMATION-RETROSPECTIVE.md)
- [PLAN.md](../assets/c2/c226f24b19a576f6a58c35a07d185c8da33673ef12e124c451a9fe09a2134b21.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/40/40085515b2393122c9397359fe95098eba286b060500b8891b97e96a5505f181.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/1f/1f49af285b93e2bc20ce278dcc4aa758d9a972d1bec2587676aa48186c73f7d8.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)

## Related documentation

- [Complete animation retrospective](../../versions/epsilon/ANIMATION-RETROSPECTIVE.md)
- [Current fixed-camera 2D study and retained verification](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/README.md)

## Archive record

4 source files, 4 distinct file contents. [Entry metadata](../entries/r24-08-animation-retrospective.json) · [Snapshot hashes and provenance](../index.json)
