#!/usr/bin/env python3
"""Build and check SINAPS's immutable, file-backed development history."""

import argparse
from collections import defaultdict
from datetime import datetime
import fnmatch
import hashlib
import json
from pathlib import Path
import re
import shutil
import sys
from urllib.parse import quote, unquote, urlsplit
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parents[2]
HISTORY = ROOT / "history"
INDEX = HISTORY / "index.json"
IMAGES = {".png", ".jpg", ".jpeg", ".gif", ".webp", ".svg"}
VIDEOS = {".mp4", ".webm", ".mov"}
IGNORED = {".md", ".import", ".uid", ".pyc"}
COVERAGE_ROOTS = [
    "versions/epsilon/art", "history/inbox", "versions/alpha/client/images", "versions/beta/static",
    "versions/charlie/public/static", "versions/delta/assets", "versions/zeta/public/assets",
]


def fail(message):
    raise ValueError(message)


def relative(path):
    return path.relative_to(ROOT).as_posix()


def digest(path):
    result = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            result.update(chunk)
    return result.hexdigest()


def eligible(path, explicit=False):
    ignored = IGNORED - {".md"} if explicit else IGNORED
    parts = path.relative_to(ROOT).parts
    caches = {".git", ".factory", ".tools", ".godot", ".swift-cache", "node_modules", "__pycache__"}
    if not path.is_file() or path.suffix.lower() in ignored or any(part in caches for part in parts):
        return False
    # Explicit maintained files may be dotfiles. CI and repo skills also support globs.
    return explicit or not any(part.startswith(".") and part not in {".github", ".agents"} for part in parts)


def read_entries():
    result = []
    seen = set()
    for path in sorted((HISTORY / "entries").glob("*.json")):
        entry = json.loads(path.read_text())
        for field in ["id", "order", "title", "summary", "details", "status", "include"]:
            if field not in entry:
                fail(f"{relative(path)} is missing {field}")
        if not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", entry["id"]):
            fail(f"Invalid entry id: {entry['id']}")
        if entry["id"] in seen:
            fail(f"Duplicate entry id: {entry['id']}")
        seen.add(entry["id"])
        if entry.get("date"):
            datetime.strptime(entry["date"], "%Y-%m-%d")
        entry["metadata"] = relative(path)
        result.append(entry)
    result.sort(key=lambda item: (item["order"], item["id"]))
    relocations = collect_relocations(result)
    for entry in result:
        for link in entry.get("related", []):
            if not (ROOT / relocate_path(link["path"], relocations)).exists():
                fail(f"Missing related path in {entry['id']}: {link['path']}")
    if not result:
        fail("No history entries found")
    return result


def normalize_relocation(item):
    if not isinstance(item, dict) or set(item) != {"from", "to"}:
        fail("Each relocation must contain exactly 'from' and 'to'")
    source, target = item["from"], item["to"]
    if not all(isinstance(path, str) and path.endswith("/") for path in (source, target)):
        fail("Relocation prefixes must be repository-relative directory paths ending in '/'")
    for path in (source, target):
        if Path(path).is_absolute() or ".." in Path(path).parts or path.startswith("/"):
            fail(f"Relocation path must stay inside the repository: {path}")
    if source == target or target.startswith(source):
        fail(f"Invalid relocation: {source} -> {target}")
    return {"from": source, "to": target}


def collect_relocations(entries=None):
    entries = entries if entries is not None else read_entries()
    result = []
    for entry in entries:
        for item in entry.get("relocations", []):
            relocation = normalize_relocation(item)
            if any(relocation["from"].startswith(old["to"]) or old["to"].startswith(relocation["from"])
                   for old in result):
                fail(f"Overlapping relocation prefixes: {relocation['from']}")
            result.append(relocation)
    return result


def relocate_path(path, relocations=None):
    for item in collect_relocations() if relocations is None else relocations:
        if path.startswith(item["from"]):
            path = item["to"] + path[len(item["from"]):]
    return path


def resolve_files(entry):
    selected = set()
    for pattern in entry["include"]:
        if Path(pattern).is_absolute() or ".." in Path(pattern).parts:
            fail(f"Include paths must be inside the repository: {pattern}")
        matches = set()
        for path in ROOT.glob(pattern):
            if path.is_dir():
                matches.update(p for p in path.rglob("*") if eligible(p))
            elif eligible(path, explicit=not any(char in pattern for char in "*?[")):
                matches.add(path)
        if not matches:
            fail(f"Empty include pattern in {entry['id']}: {pattern}")
        selected.update(matches)
    return sorted(
        (p for p in selected if not any(fnmatch.fnmatchcase(relative(p), pattern)
                                      for pattern in entry.get("exclude", []))),
        key=relative,
    )


def inventory():
    return sorted({p for base in COVERAGE_ROOTS for p in (ROOT / base).rglob("*") if eligible(p)}, key=relative)


def read_index():
    if not INDEX.exists():
        return {"schema_version": 1, "entries": []}
    return json.loads(INDEX.read_text())


def kind(path):
    suffix = path.suffix.lower()
    return "image" if suffix in IMAGES else "video" if suffix in VIDEOS else "attachment"


def snapshot(path, recorded_on):
    sha = digest(path)
    folder = HISTORY / "assets" / sha[:2]
    # Keep archived Markdown as raw source, outside the live documentation graph.
    suffix = ".md.txt" if path.suffix.lower() == ".md" else path.suffix.lower()
    existing = sorted(folder.glob(sha + ".*"))
    destination = existing[0] if existing else folder / (sha + suffix)
    if destination.exists():
        if digest(destination) != sha:
            fail(f"Immutable snapshot was modified: {relative(destination)}")
    else:
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(path, destination)
    return {"source": relative(path), "snapshot": relative(destination), "sha256": sha,
            "bytes": path.stat().st_size, "kind": kind(path), "recorded_on": recorded_on}


def url_from(page, target):
    import os
    return quote(os.path.relpath(ROOT / target, page.parent), safe="/.-_")


def label(text):
    return text.replace("[", "\\[").replace("]", "\\]")


def link(page, title, target):
    return f"[{label(title)}]({url_from(page, target)})"


def unique_assets(artifacts):
    groups = defaultdict(list)
    for artifact in artifacts:
        groups[artifact["sha256"]].append(artifact)
    return list(groups.values())


def asset_caption(page, aliases, relocations=None):
    relocations = collect_relocations() if relocations is None else relocations
    return " · ".join(link(page, relocate_path(item["source"], relocations), relocate_path(item["source"], relocations))
                      if (ROOT / relocate_path(item["source"], relocations)).exists()
                      else "`" + item["source"] + "` (no longer in working files)"
                      for item in aliases)


def render_page(entry, previous, following, relocations=None):
    relocations = collect_relocations() if relocations is None else relocations
    page = ROOT / entry["page"]
    nav = [link(page, "Main changelog", "CHANGELOG.md"), link(page, "History guide", "history/README.md")]
    if previous:
        nav.append(link(page, "Previous change", previous["page"]))
    if following:
        nav.append(link(page, "Next change", following["page"]))
    lines = [f"# {entry['title']}", "", " · ".join(nav), "", entry["summary"], "",
             f"Status: {entry['status'].replace('-', ' ')}. "
             + (f"Change date: {entry['date']}." if entry.get("date") else "Exact change date was not retained."), ""]
    if entry.get("date_note"):
        lines += [entry["date_note"], ""]
    lines += [f"Files first archived on {entry['recorded_on']}. This page displays immutable snapshots; source links open working files.", "", "## What changed", ""]
    for paragraph in entry["details"]:
        lines += [paragraph, ""]
    if entry.get("diagram"):
        lines += ["```mermaid", entry["diagram"].strip(), "```", ""]
    if entry.get("verification"):
        lines += ["## Verification", "", entry["verification"]["outcome"], ""]
        lines += ["```sh", *entry["verification"]["commands"], "```", ""]
    if entry.get("removed"):
        lines += ["## Removed working files", "", "These paths were removed by this change. Earlier snapshots remain in the archive.", ""]
        lines += [f"- `{path}`" for path in entry["removed"]]
        lines.append("")
    if entry.get("relocations"):
        lines += ["## Folder relocations", "", "These folders moved without changing their archived file contents. Earlier source paths remain recorded; links resolve to the current locations.", ""]
        lines += [f"- `{item['from']}` → `{item['to']}`" for item in entry["relocations"]]
        lines.append("")
    groups = unique_assets(entry["artifacts"])
    for asset_kind, heading in [("video", "Videos"), ("image", "Images and artwork"), ("attachment", "Sources, prompts and reports")]:
        selected = [group for group in groups if group[0]["kind"] == asset_kind]
        if not selected:
            continue
        lines += [f"## {heading}", ""]
        if asset_kind == "attachment":
            for aliases in selected:
                first = aliases[0]
                lines += [f"- {link(page, Path(first['source']).name, first['snapshot'])} — {asset_caption(page, aliases, relocations)}"]
            lines.append("")
            continue
        for aliases in selected:
            first = aliases[0]
            name = Path(first["source"]).name
            lines += [f"### {name}", ""]
            if asset_kind == "image":
                lines += [f"![{label(name)}]({url_from(page, first['snapshot'])})", ""]
            else:
                poster = next((a for a in entry["artifacts"] if a["source"] == str(Path(first["source"]).with_suffix(".proof.png"))), None)
                poster_attr = f' poster="{url_from(page, poster["snapshot"])}"' if poster else ""
                lines += [f'<video controls preload="metadata" src="{url_from(page, first["snapshot"])}"{poster_attr}></video>', "",
                          link(page, "Open video", first["snapshot"]), ""]
            lines += ["Live source: " + asset_caption(page, aliases, relocations), ""]
    if entry.get("related"):
        lines += ["## Related documentation", ""]
        relocations = collect_relocations()
        lines += [f"- {link(page, item['label'], relocate_path(item['path'], relocations))}" for item in entry["related"]]
        lines.append("")
    lines += ["## Archive record", "",
              f"{len(entry['artifacts'])} source files, {len(groups)} distinct file contents. "
              + link(page, "Entry metadata", entry["metadata"]) + " · "
              + link(page, "Snapshot hashes and provenance", "history/index.json"), ""]
    return "\n".join(lines)


def render_changelog(entries):
    page = ROOT / "CHANGELOG.md"
    lines = ["# SINAPS changelog", "", "One page per retained change, with its images, videos, prompts and source files. Epsilon is the current project; legacy versions and the separate Zeta prototype are explicitly labeled.", "",
             "[How to browse and record a change](history/README.md) · [Current Epsilon plan](versions/epsilon/PLAN.md)", "",
             "The earlier history was reconstructed from the surviving archive. Round and version order is retained; missing dates and unrecorded intermediate states are not invented. Displayed assets are immutable snapshots.", "",
             "## Changes", "", "Newest archive sequence first. Unknown dates indicate missing historical evidence, not the import date.", "",
             "| Sequence | Change | Date | Status |", "| --- | --- | --- | --- |"]
    for entry in reversed(entries):
        title = link(page, entry["title"], entry["page"]).replace("|", "\\|")
        lines.append(f"| {entry['order']} | {title} | {entry.get('date') or 'Not retained'} | {entry['status'].replace('-', ' ')} |")
    lines += ["", "Current design decisions remain in the project guides. Historical concepts, rejected studies, implementation checks and artistic approval retain their separate statuses.", ""]
    return "\n".join(lines)


def render_readme(entries):
    unique = {a["sha256"]: a for e in entries for a in e["artifacts"]}
    media = sum(a["kind"] in {"image", "video"} for a in unique.values())
    return f'''# SINAPS development history

Start with the [main changelog](../CHANGELOG.md). Each change has its own English page, a description, all retained visual assets, and links to prompts, editable sources and reports. There are {len(entries)} change pages and {len(unique)} distinct archived files, including {media} images and videos.

The former `screenshots` folder is now `history`. Its saved motion-grid image is preserved in [inbox](inbox/motion-grid-guide-v6-user-saved.png), retains its association with motion v6, and shares an immutable snapshot with the identical engine capture.

## Browse

- [Change pages](changes/) display every distinct image inline. Videos have HTML players and an **Open video** link for Markdown viewers that do not play embedded movies.
- [Entry descriptions](entries/) contain the ordered source metadata for each page.
- [Snapshot index](index.json) records each original path, SHA-256 hash, file size and archived path.
- [Assets](assets/) contains content-addressed copies. Identical bytes share a copy across entries. Working art remains in its project directories.
- [Current Epsilon documentation](../versions/epsilon/README.md) describes the current implementation and approved visual reference.

## Reading the older history

The backfill follows saved rounds and version names. A page is created for each retained iteration that can be identified. Concepts and rejected or intermediate studies remain visible. Only the fixed Twilight Forest v10 scene has the recorded artistic approval; later motion studies remain separate reviews.

Exact dates are shown only when supported by the conversation or retained evidence. The snapshot import date is separate. The original Alpha, Beta and Charlie assets are imported legacy baselines; the archive cannot recreate changes that were never saved. Zeta's page records a separate prototype and asset reuse.

Versioned captures and source files preserve the bytes that survive. Unversioned runtime exports and validation logs were copied in their available state at import; they may contain later changes and do not prove the exact state of an earlier runtime. Historical pages remain readable if a working file is later edited, renamed or removed because their displays use the immutable copies.

## Record the next change

Save new artwork and captures under new version names. After completing the change, record what changed, the actual checks and its review status. Include every generated image and movie, the exact generation prompts, useful reports and edited source assets.

```sh
python3 history/tools/history.py add r19-02-example \\
  --order 19.02 --title "Example change" \\
  --summary "Describe the resulting behavior or artwork." \\
  --detail "Describe the reason and checks actually performed." \\
  --status review-pending --date YYYY-MM-DD \\
  --asset versions/epsilon/art/previews/round-19-example/example-v1.png \\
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

For Epsilon work and changes to its delivery documentation or tooling, follow the [factory workflow](../docs/engineering/FACTORY.md) and the delivery skill linked from [AGENTS.md](../AGENTS.md). Start a local task baseline before edits, capture every changed maintained source in the new entry, and finish with the factory gate. New delivery entries include `verification.commands` and `verification.outcome`. Record deleted paths in `removed` and content-preserving folder moves in `relocations`. `add` supports repeated `--check`, `--removed`, and `--relocation` flags plus `--outcome` for this evidence.

```sh
python3 tools/factory.py start task-name
# Implement, verify and record the new change.
python3 tools/factory.py verify --session task-name
```

The earlier retrospective records keep their original evidence and date limits. Their metadata is not rewritten to invent verification for older work.

For concurrent tasks in one checkout, declare all owned paths with repeated `factory.py start --scope` globs before edits. The local gate limits new working-file coverage to those paths while checking every recorded snapshot and generated history document. CI checks the full commit without local scope exclusions. Do not use a scope to omit related generated media or another required part of the task.
'''


def build(args):
    descriptions = read_entries()
    relocations = collect_relocations(descriptions)
    old = read_index()
    frozen = {entry["id"]: entry for entry in old["entries"]}
    missing = set(frozen) - {entry["id"] for entry in descriptions}
    if missing:
        fail("Cannot drop recorded entries: " + ", ".join(sorted(missing)))
    recorded_on = args.recorded_on or datetime.now(ZoneInfo("America/Toronto")).date().isoformat()
    datetime.strptime(recorded_on, "%Y-%m-%d")
    (HISTORY / "assets").mkdir(parents=True, exist_ok=True)
    entries = []
    for description in descriptions:
        entry = dict(description)
        previous = frozen.get(entry["id"])
        entry["recorded_on"] = previous["recorded_on"] if previous else recorded_on
        entry["artifacts"] = previous["artifacts"] if previous else [snapshot(path, recorded_on) for path in resolve_files(entry)]
        entry["page"] = "history/changes/" + entry["id"] + ".md"
        entries.append(entry)
    index = {"schema_version": 1, "project": "SINAPS", "coverage_roots": COVERAGE_ROOTS, "entries": entries}
    for number, entry in enumerate(entries):
        page = ROOT / entry["page"]
        page.parent.mkdir(parents=True, exist_ok=True)
        page.write_text(render_page(entry, entries[number - 1] if number else None,
                                    entries[number + 1] if number + 1 < len(entries) else None, relocations))
    INDEX.write_text(json.dumps(index, indent=2, ensure_ascii=False) + "\n")
    (ROOT / "CHANGELOG.md").write_text(render_changelog(entries))
    (HISTORY / "README.md").write_text(render_readme(entries))
    print(f"Built {len(entries)} change pages and the main changelog")


def plan(_args):
    entries = read_entries()
    assigned = set()
    for entry in entries:
        paths = resolve_files(entry)
        assigned.update(paths)
        print(f"{entry['order']} {entry['id']}: {len(paths)} files")
    missing = set(inventory()) - assigned
    print(f"{len(entries)} entries; {len(assigned)} assigned files; {len(missing)} unassigned")
    for path in sorted(missing):
        print("UNASSIGNED " + relative(path))
    if missing:
        fail("Assign the remaining files before building")


def check(_args):
    index = read_index()
    if not index["entries"]:
        fail("Build the history first")
    descriptions = {entry["id"]: entry for entry in read_entries()}
    covered = set()
    relocations = collect_relocations()
    hashes = {}
    problems = []
    pages = [ROOT / "CHANGELOG.md", HISTORY / "README.md"]
    for entry in index["entries"]:
        page = ROOT / entry["page"]
        pages.append(page)
        if entry["id"] not in descriptions:
            problems.append(f"Missing metadata: {entry['id']}")
        if not page.exists():
            problems.append(f"Missing page: {entry['page']}")
            continue
        text = page.read_text()
        for artifact in entry["artifacts"]:
            snapshot_file = ROOT / artifact["snapshot"]
            if snapshot_file not in hashes:
                hashes[snapshot_file] = digest(snapshot_file) if snapshot_file.exists() else None
            if hashes[snapshot_file] != artifact["sha256"]:
                problems.append(f"Missing or modified snapshot: {artifact['snapshot']}")
            covered.add((relocate_path(artifact["source"], relocations), artifact["sha256"]))
            target = url_from(page, artifact["snapshot"])
            if artifact["kind"] == "image" and not re.search(r"!\[[^\]\n]*\]\(" + re.escape(target) + r"\)", text):
                problems.append(f"Image not displayed on {entry['id']}: {artifact['source']}")
            if artifact["kind"] == "video" and (f'src="{target}"' not in text or f"[Open video]({target})" not in text):
                problems.append(f"Video lacks player or fallback on {entry['id']}: {artifact['source']}")
    inline = re.compile(r'!?\[[^\]\n]+\]\((<[^>]+>|[^)\n]+)\)')
    html_target = re.compile(r'(?:src|poster)="([^"]+)"')
    for page in pages:
        if not page.exists():
            problems.append(f"Missing document: {relative(page)}")
            continue
        # Command examples are not links. Check real Markdown and video sources.
        text = re.sub(r"```.*?```", "", page.read_text(), flags=re.S)
        text = re.sub(r"(`+)(?!`)(.*?)\1(?!`)", "", text, flags=re.S)
        for target in inline.findall(text) + html_target.findall(text):
            target = target.strip("<>")
            parts = urlsplit(target)
            if parts.scheme or parts.netloc or not parts.path:
                continue
            if not (page.parent / unquote(parts.path)).exists():
                problems.append(f"Broken link in {relative(page)}: {target}")
    coverage_scope = getattr(_args, "coverage_scope", []) or []
    for path in inventory():
        if coverage_scope and not any(fnmatch.fnmatchcase(relative(path), pattern) for pattern in coverage_scope):
            continue
        if (relative(path), digest(path)) not in covered:
            problems.append(f"Unrecorded current file state: {relative(path)}")
    if problems:
        fail("\n".join(sorted(set(problems))))
    coverage_label = "owned-scope source coverage" if coverage_scope else "source coverage"
    print(f"PASS history: {len(index['entries'])} pages, {len(hashes)} immutable files; hashes, links, media and {coverage_label} verified")


def add(args):
    filename = HISTORY / "entries" / (args.id + ".json")
    if filename.exists() or any(e["id"] == args.id for e in read_index()["entries"]):
        fail(f"Entry already exists: {args.id}; record a new change id")
    if not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", args.id):
        fail("Entry id must use lowercase letters, numbers and hyphens")
    entry = {"id": args.id, "order": args.order, "title": args.title,
             "summary": args.summary, "details": args.detail or [args.summary],
             "status": args.status, "date": args.date, "include": args.asset,
             "related": [{"label": Path(path).name, "path": path} for path in args.related]}
    if args.check or args.outcome:
        if not args.check or not args.outcome:
            fail("Provide both --check and --outcome for verification evidence")
        entry["verification"] = {"commands": args.check, "outcome": args.outcome}
    if args.removed:
        entry["removed"] = args.removed
    if args.relocation:
        entry["relocations"] = []
        for value in args.relocation:
            if "=" not in value:
                fail("Use --relocation old/path/=new/path/ with trailing slashes")
            source, target = value.split("=", 1)
            entry["relocations"].append(normalize_relocation({"from": source, "to": target}))
    resolve_files(entry)
    filename.parent.mkdir(parents=True, exist_ok=True)
    filename.write_text(json.dumps(entry, indent=2, ensure_ascii=False) + "\n")
    build(args)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    for name, handler in [("plan", plan), ("build", build), ("check", check)]:
        command = commands.add_parser(name)
        command.set_defaults(handler=handler)
        if name == "build":
            command.add_argument("--recorded-on", help="Archive import date, YYYY-MM-DD")
        if name == "check":
            command.add_argument("--coverage-scope", action="append", default=[], help="Limit current working-file coverage to owned paths; archived hashes and media checks remain global")
    command = commands.add_parser("add")
    command.add_argument("id")
    for flag in ["order", "title", "summary"]:
        command.add_argument("--" + flag, required=True)
    command.add_argument("--detail", action="append", default=[])
    command.add_argument("--asset", action="append", default=[])
    command.add_argument("--related", action="append", default=[])
    command.add_argument("--status", default="review-pending")
    command.add_argument("--date")
    command.add_argument("--recorded-on")
    command.add_argument("--check", action="append", default=[], help="Verification command actually run; repeat for each command")
    command.add_argument("--outcome", help="Actual verification result and relevant limits")
    command.add_argument("--removed", action="append", default=[], help="Deleted repository path; repeat for each path")
    command.add_argument("--relocation", action="append", default=[], metavar="OLD/=NEW/",
                         help="Record a content-preserving directory move; repeat for each path prefix")
    command.set_defaults(handler=add)
    args = parser.parse_args()
    try:
        args.handler(args)
    except (ValueError, OSError, KeyError, json.JSONDecodeError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
