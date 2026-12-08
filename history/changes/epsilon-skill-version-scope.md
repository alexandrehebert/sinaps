# Keep the Epsilon delivery skill inside Epsilon

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](versions-folder-reorganization.md) · [Next change](epsilon-documentation-maintenance.md)

Remove the repository-root copy of the Epsilon delivery skill and its metadata.

Status: documented. Change date: 2026-12-02.

Files first archived on 2026-12-02. This page displays immutable snapshots; source links open working files.

## What changed

Epsilon's skill stays under versions/epsilon/.agents. Foxtrot's skill and custom agents stay in Foxtrot. The shared AGENTS.md still directs version-specific work to the named version.

The factory foundation record links to the current Epsilon skill. Two older Foxtrot history entries link to their relocated archive scenes so the changelog can rebuild. Historical source paths and snapshots are preserved.

## Verification

Root agent and skill directories are absent. Both version skills are present and all nine history tooling tests passed. The archive check verified 177 pages and 6997 immutable files. The full factory gate reports existing broken links in Foxtrot review and animation documentation.

```sh
test ! -e .agents && test ! -e .codex && test -f AGENTS.md && test -f versions/epsilon/.agents/skills/sinaps-delivery/SKILL.md && test -f versions/foxtrot/.agents/skills/foxtrot-animation/SKILL.md && git diff --check
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 history/tools/history.py build
python3 versions/epsilon/tools/factory.py verify --session remove-root-epsilon-skill
```

## Removed working files

These paths were removed by this change. Earlier snapshots remain in the archive.

- `.agents/skills/sinaps-delivery/SKILL.md`
- `.agents/skills/sinaps-delivery/agents/openai.yaml`

## Related documentation

- [SKILL.md](../../versions/epsilon/.agents/skills/sinaps-delivery/SKILL.md)

## Archive record

0 source files, 0 distinct file contents. [Entry metadata](../entries/epsilon-skill-version-scope.json) · [Snapshot hashes and provenance](../index.json)
