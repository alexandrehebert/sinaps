# SINAPS development history

Start with the [main changelog](../CHANGELOG.md). Each change has its own English page, a description, all retained visual assets, and links to prompts, editable sources and reports. There are 178 change pages and 7005 distinct archived files, including 3342 images and videos.

The former `screenshots` folder is now `history`. Its saved motion-grid image is preserved in [inbox](inbox/motion-grid-guide-v6-user-saved.png), retains its association with motion v6, and shares an immutable snapshot with the identical engine capture.

## Browse

- [Change pages](changes/) display every distinct image inline. Videos have HTML players and an **Open video** link for Markdown viewers that do not play embedded movies.
- [Entry descriptions](entries/) contain the ordered source metadata for each page.
- [Snapshot index](index.json) records each original path, SHA-256 hash, file size and archived path.
- [Assets](assets/) contains content-addressed copies. Identical bytes share a copy across entries. Working art remains in its project directories.
- [Epsilon documentation](../versions/epsilon/README.md) describes the retained Godot review build and its approved fixed visual reference.

## Reading the older history

The backfill follows saved rounds and version names. A page is created for each retained iteration that can be identified. Concepts and rejected or intermediate studies remain visible. Only the fixed Twilight Forest v10 scene has the recorded artistic approval; later motion studies remain separate reviews.

Exact dates are shown only when supported by the conversation or retained evidence. The snapshot import date is separate. The original Alpha, Beta and Charlie assets are imported legacy baselines; the archive cannot recreate changes that were never saved. Zeta's page records a separate prototype and asset reuse.

Versioned captures and source files preserve the bytes that survive. Unversioned runtime exports and validation logs were copied in their available state at import; they may contain later changes and do not prove the exact state of an earlier runtime. Historical pages remain readable if a working file is later edited, renamed or removed because their displays use the immutable copies.

## Record the next change

Save new artwork and captures under new version names. After completing the change, record what changed, the actual checks and its review status. Include every generated image and movie, the exact generation prompts, useful reports and edited source assets.

```sh
python3 history/tools/history.py add r19-02-example \
  --order 19.02 --title "Example change" \
  --summary "Describe the resulting behavior or artwork." \
  --detail "Describe the reason and checks actually performed." \
  --status review-pending --date YYYY-MM-DD \
  --asset versions/epsilon/art/previews/round-19-example/example-v1.png \
  --asset versions/epsilon/art/source/round-19-example/prompt-v1.txt
python3 history/tools/history.py check
```

`add` writes a new entry, snapshots its files, and regenerates its page and the main changelog. `--asset` accepts a file, directory or repository glob and can be repeated. To import an external capture, first copy it into `history/inbox/<change-id>/`, then pass that repository path. `--detail` can be repeated. Omit `--date` when the change date is unknown.

For a richer page, edit its entry JSON to add more paragraphs, related links, a Mermaid `diagram`, or prefix `relocations`, then rebuild:

```sh
python3 history/tools/history.py build
python3 history/tools/history.py check
```

Rebuilding refreshes prose and navigation while preserving the files frozen for existing entries. It never silently replaces an older asset with a newly edited working file. Record that new state as a new change. New media not yet assigned to a change makes the coverage check fail. The checker also verifies hashes, links, image displays and video player/fallback links.

## Epsilon delivery workflow

Epsilon alone uses the factory baseline and delivery gate. Read `versions/epsilon/docs/engineering/FACTORY.md` and `versions/epsilon/.agents/skills/sinaps-delivery/SKILL.md`. From the repository root, start a session with `python3 versions/epsilon/tools/factory.py start task-name`, then verify it with `python3 versions/epsilon/tools/factory.py verify --session task-name`. The factory’s contribution requirements do not apply to other versions.

```sh
python3 versions/epsilon/tools/factory.py start task-name
# Implement, verify and record the new change.
python3 versions/epsilon/tools/factory.py verify --session task-name
```

The earlier retrospective records keep their original evidence and date limits. Their metadata is not rewritten to invent verification for older work.

For concurrent tasks in one checkout, declare all owned paths with repeated `factory.py start --scope` globs before edits. The local gate limits new working-file coverage to those paths while checking every recorded snapshot and generated history document. CI checks the full commit without local scope exclusions. Do not use a scope to omit related generated media or another required part of the task.
