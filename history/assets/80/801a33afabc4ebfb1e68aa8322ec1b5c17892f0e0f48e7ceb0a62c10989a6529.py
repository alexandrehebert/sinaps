#!/usr/bin/env python3
"""Verify significant SINAPS changes against immutable development-history evidence."""

import argparse
from datetime import datetime
import fnmatch
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import subprocess
import sys
from urllib.parse import unquote, urlsplit
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parents[3]
EXCLUDED_DIRS = {
    ".git", ".factory", ".tools", ".godot", ".swift-cache", "node_modules", "dist",
    "target", "__pycache__", ".idea", ".venv", "venv",
}
GENERATED_PREFIXES = ("history/assets/", "history/changes/", "history/entries/")
GENERATED_FILES = {"CHANGELOG.md", "history/index.json", "history/README.md"}
EXCLUDED_SUFFIXES = {".import", ".uid", ".pyc"}


def significant(path):
    """All maintained files count; caches and generated history bookkeeping do not."""
    path = Path(path).as_posix()
    parts = Path(path).parts
    return bool(parts) and not (
        any(part in EXCLUDED_DIRS for part in parts)
        or Path(path).name == ".DS_Store"
        or Path(path).suffix in EXCLUDED_SUFFIXES
        or path in GENERATED_FILES
        or path.startswith(GENERATED_PREFIXES)
    )


def sha256(path):
    if path.is_symlink():
        return hashlib.sha256(os.readlink(path).encode()).hexdigest()
    result = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            result.update(chunk)
    return result.hexdigest()


def capture_files(root):
    root = Path(root)
    files = {}
    for directory, folders, names in os.walk(root):
        folders[:] = sorted(folder for folder in folders if folder not in EXCLUDED_DIRS
                            and not (Path(directory) / folder).is_symlink()
                            and not (Path(directory) / folder).relative_to(root).as_posix().startswith(GENERATED_PREFIXES))
        for name in sorted(names):
            path = Path(directory) / name
            relative = path.relative_to(root).as_posix()
            if significant(relative) and (path.is_file() or path.is_symlink()):
                files[relative] = sha256(path)
    return files


def load_index(root):
    path = Path(root) / "history/index.json"
    return json.loads(path.read_text()) if path.exists() else {"entries": []}


def normalize_scope(scopes):
    if not isinstance(scopes, (list, tuple)):
        raise ValueError("Owned scope must be a list of repository-relative globs")
    result = []
    for pattern in scopes:
        if not isinstance(pattern, str) or not pattern.strip():
            raise ValueError("Owned scope patterns must be nonempty strings")
        while pattern.startswith("./"):
            pattern = pattern[2:]
        if Path(pattern).is_absolute() or ".." in Path(pattern).parts:
            raise ValueError("Owned scope must stay inside the repository: " + pattern)
        result.append(pattern)
    return result


def filter_scope(files, scopes):
    """Return a filtered copy; keep the full starting inventory immutable."""
    scopes = normalize_scope(scopes)
    return {path: sha for path, sha in files.items()
            if not scopes or any(fnmatch.fnmatchcase(path, pattern) for pattern in scopes)}


def baseline(root, name, scope=()):
    entries = load_index(root)["entries"]
    return {"schema_version": 1, "name": name,
            "started_on": datetime.now(ZoneInfo("America/Toronto")).isoformat(),
            "scope": normalize_scope(scope),
            "files": capture_files(root), "history_entry_ids": [entry["id"] for entry in entries],
            "history_artifacts": {entry["id"]: entry["artifacts"] for entry in entries}}


def changed_files(before, after):
    return {path for path in set(before) | set(after) if before.get(path) != after.get(path) and significant(path)}


def valid_delivery(entry):
    problems = []
    for field in ["title", "summary", "status"]:
        if not isinstance(entry.get(field), str) or not entry[field].strip():
            problems.append(f"missing {field}")
    if not isinstance(entry.get("details"), list) or not any(isinstance(p, str) and p.strip() for p in entry["details"]):
        problems.append("missing change details")
    try:
        datetime.strptime(entry.get("date") or "", "%Y-%m-%d")
    except (TypeError, ValueError):
        problems.append("missing valid change date")
    verification = entry.get("verification", {})
    if not isinstance(verification, dict):
        verification = {}
    commands = verification.get("commands")
    if not isinstance(commands, list) or not commands or not all(isinstance(c, str) and c.strip() for c in commands):
        problems.append("missing verification.commands")
    if not isinstance(verification.get("outcome"), str) or not verification["outcome"].strip():
        problems.append("missing verification.outcome")
    if not isinstance(entry.get("relocations", []), list):
        problems.append("invalid relocations")
    return problems


def relocation_pairs(entries):
    pairs = []
    for entry in entries:
        for item in entry.get("relocations", []):
            if not isinstance(item, dict) or set(item) != {"from", "to"}:
                raise ValueError(f"Invalid relocation in {entry.get('id', 'history entry')}")
            source, target = item["from"], item["to"]
            if not all(isinstance(path, str) and path.endswith("/") and not Path(path).is_absolute()
                       and ".." not in Path(path).parts for path in (source, target)):
                raise ValueError(f"Invalid relocation prefix: {item}")
            if source == target or target.startswith(source):
                raise ValueError(f"Invalid relocation prefix: {item}")
            if any(source.startswith(old_source) or old_source.startswith(source)
                   for old_source, _old_target in pairs):
                raise ValueError(f"Overlapping relocation prefix: {item}")
            pairs.append((source, target))
    return pairs


def relocate_path(path, relocations):
    for source, target in relocations:
        if path.startswith(source):
            return target + path[len(source):]
    return path


def housekeeping_problems(changes, before, after):
    """Limit the declared exception to edits of existing Markdown documents."""
    return [
        f"Documentation housekeeping cannot exempt this change: {path}"
        for path in sorted(changes)
        if Path(path).suffix.lower() != ".md" or path not in before or path not in after
    ]


def change_problems(previous, current_files, current_index, *, bootstrap=False, strict_new_entries=True, docs_housekeeping=False):
    """Return evidence failures without mutating a working tree or historical record."""
    problems = []
    entries = {entry["id"]: entry for entry in current_index.get("entries", [])}
    old_ids = set(previous.get("history_entry_ids", []))
    for entry_id, artifacts in previous.get("history_artifacts", {}).items():
        if entry_id not in entries:
            problems.append(f"Recorded history entry was removed: {entry_id}")
        elif entries[entry_id].get("artifacts") != artifacts:
            problems.append(f"Frozen artifact bindings changed: {entry_id}")
    changes = changed_files(previous.get("files", {}), current_files)
    if docs_housekeeping and changes:
        ineligible = housekeeping_problems(changes, previous["files"], current_files)
        if not ineligible:
            print("Documentation housekeeping declared. Review the diff for typos, formatting or broken-link repairs.")
            return problems
        problems.extend(ineligible)
    if not changes:
        return problems
    new_entries = [entry for entry_id, entry in entries.items() if entry_id not in old_ids]
    deliveries = [entry for entry in new_entries if not valid_delivery(entry)]
    if not deliveries:
        problems.append("Significant changes need a NEW dated history entry with verification.commands and verification.outcome")
        return problems
    # First Git adoption may import a retrospective archive. Its older records do
    # not invent dates/checks, but a verified current delivery is still required.
    if not bootstrap:
        for entry in new_entries:
            invalid = valid_delivery(entry)
            related_paths = {artifact.get("source") for artifact in entry.get("artifacts", [])} | set(entry.get("removed", []))
            # A parallel worker's unfinished record does not belong to a local
            # owned scope. A record touching this scope's actual delta still does.
            if invalid and (strict_new_entries or changes.intersection(related_paths)):
                problems.append(f"Incomplete delivery record {entry['id']}: " + ", ".join(invalid))
    coverage_entries = new_entries if bootstrap else deliveries
    evidence = {(artifact.get("source"), artifact.get("sha256"))
                for entry in coverage_entries for artifact in entry.get("artifacts", [])}
    removals = {path for entry in deliveries for path in entry.get("removed", [])}
    relocations = relocation_pairs(deliveries)
    # A recorded directory relocation accounts for unchanged file bytes without
    # creating duplicate snapshots. Edited files at their new path still need
    # ordinary evidence in the delivery entry.
    moved_pairs = {}
    for source, target in relocations:
        candidates = [path for path in previous.get("files", {}) if path.startswith(source)]
        if not candidates:
            if strict_new_entries:
                problems.append(f"Relocation source has no files in the starting state: {source}")
            continue
        for old_path in candidates:
            new_path = relocate_path(old_path, relocations)
            if new_path not in current_files:
                problems.append(f"Relocated file is missing at its new path: {new_path}")
                continue
            moved_pairs[old_path] = new_path
    moved_reverse = {new: old for old, new in moved_pairs.items()}
    for path in sorted(changes):
        if path in moved_pairs and previous.get("files", {}).get(path) == current_files.get(moved_pairs[path]):
            continue
        if path in moved_reverse:
            old_path = moved_reverse[path]
            if previous.get("files", {}).get(old_path) == current_files.get(path):
                continue
            if (path, current_files.get(path)) in evidence:
                continue
        if path not in current_files and path in moved_pairs:
            continue
        if path not in current_files:
            if path not in removals:
                problems.append(f"Deleted file needs an explicit new-entry removed record: {path}")
        elif (path, current_files[path]) not in evidence:
            problems.append(f"Changed file state is not snapshotted by a new delivery: {path}")
    return problems


def git(root, *arguments, binary=False):
    result = subprocess.run(["git", "-C", str(root), *arguments], capture_output=True, check=False)
    if result.returncode:
        raise ValueError(result.stderr.decode(errors="replace").strip() or "Git command failed")
    return result.stdout if binary else result.stdout.decode()


def resolve_commit(root, ref):
    if not ref or ref.startswith("-"):
        raise ValueError("A Git commit reference is required")
    return git(root, "rev-parse", "--verify", ref + "^{commit}").strip()


def git_blob(root, commit, path):
    return git(root, "show", f"{commit}:{path}", binary=True)


def git_baseline(root, base_ref, head_ref):
    base = resolve_commit(root, base_ref)
    head = resolve_commit(root, head_ref)
    # --no-renames makes a rename an auditable deletion plus a new file.
    names = git(root, "diff", "--name-only", "--no-renames", "-z", base, head, binary=True).decode().split("\0")
    changed = sorted(path for path in names if path and significant(path))
    base_names = set(git(root, "ls-tree", "-r", "--name-only", "-z", base, binary=True).decode().split("\0"))
    head_names = set(git(root, "ls-tree", "-r", "--name-only", "-z", head, binary=True).decode().split("\0"))
    before = {path: hashlib.sha256(git_blob(root, base, path)).hexdigest() for path in changed if path in base_names}
    after = {path: hashlib.sha256(git_blob(root, head, path)).hexdigest() for path in changed if path in head_names}
    has_history = "history/index.json" in base_names
    old = json.loads(git_blob(root, base, "history/index.json")) if has_history else {"entries": []}
    state = {"schema_version": 1, "name": f"git:{base}..{head}", "files": before,
             "history_entry_ids": [entry["id"] for entry in old["entries"]],
             "history_artifacts": {entry["id"]: entry["artifacts"] for entry in old["entries"]}}
    # Current files/pages must be the requested head, including the history index.
    for path in changed:
        present = Path(root) / path
        actual = sha256(present) if present.is_file() or present.is_symlink() else None
        if actual != after.get(path):
            raise ValueError(f"Working tree does not match --head for {path}; check out the head being verified")
    if "history/index.json" in head_names:
        current_index_bytes = (Path(root) / "history/index.json").read_bytes()
        if current_index_bytes != git_blob(root, head, "history/index.json"):
            raise ValueError("Working history index does not match --head")
    return state, after, not has_history


def load_history_module(root):
    path = Path(root) / "history/tools/history.py"
    spec = importlib.util.spec_from_file_location("sinaps_history_generator", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    module.ROOT = Path(root)
    module.HISTORY = Path(root) / "history"
    module.INDEX = Path(root) / "history/index.json"
    return module


def generated_history_problems(root):
    module = load_history_module(root)
    index = module.read_index()
    stored = {entry["id"]: entry for entry in index["entries"]}
    descriptions = module.read_entries()
    relocations = module.collect_relocations(descriptions)
    problems = []
    if set(stored) != {entry["id"] for entry in descriptions}:
        return ["History metadata/index membership differs; run history.py build"]
    expected_entries = []
    for description in descriptions:
        entry = dict(description)
        frozen = stored[entry["id"]]
        entry.update(recorded_on=frozen["recorded_on"], artifacts=frozen["artifacts"],
                     page="history/changes/" + entry["id"] + ".md")
        expected_entries.append(entry)
    expected_index = {"schema_version": 1, "project": "SINAPS", "coverage_roots": module.COVERAGE_ROOTS, "entries": expected_entries}
    if index != expected_index:
        problems.append("History index metadata is stale; run history.py build")
    outputs = {"CHANGELOG.md": module.render_changelog(expected_entries),
               "history/README.md": module.render_readme(expected_entries)}
    for number, entry in enumerate(expected_entries):
        outputs[entry["page"]] = module.render_page(entry,
            expected_entries[number - 1] if number else None,
            expected_entries[number + 1] if number + 1 < len(expected_entries) else None, relocations)
    for name, expected in outputs.items():
        path = Path(root) / name
        if not path.exists() or path.read_text() != expected:
            problems.append(f"Generated document is stale: {name}; run history.py build")
    expected_pages = {Path(name).name for name in outputs if name.startswith("history/changes/")}
    for page in (Path(root) / "history/changes").glob("*.md"):
        if page.name not in expected_pages:
            problems.append(f"Unindexed generated history page: {page.relative_to(root)}")
    return problems


def heading_slugs(text):
    counts = {}
    slugs = set()
    for heading in re.findall(r"^#{1,6}\s+(.+?)\s*#*\s*$", text, flags=re.M):
        slug = re.sub(r"[^\w -]", "", heading.lower()).strip().replace(" ", "-")
        count = counts.get(slug, 0)
        slugs.add(slug if count == 0 else f"{slug}-{count}")
        counts[slug] = count + 1
    slugs.update(re.findall(r'\bid=["\']([^"\']+)["\']', text))
    return slugs


def documentation_problems(root):
    root = Path(root)
    problems = []
    inline = re.compile(r"!?\[[^\]\n]+\]\((<[^>]+>|[^)\n]+)\)")
    for directory, folders, names in os.walk(root):
        folders[:] = sorted(folder for folder in folders if folder not in EXCLUDED_DIRS | {"vendor", "bower_components"}
                            and not (Path(directory) / folder).relative_to(root).as_posix().startswith("history/assets"))
        for name in names:
            if not name.lower().endswith(".md"):
                continue
            page = Path(directory) / name
            text = re.sub(r"```.*?```", "", page.read_text(), flags=re.S)
            # Code samples can contain Python indexing/calls that resemble links.
            # Match exact backtick-run lengths so a double-backtick span may
            # safely contain a literal single backtick.
            text = re.sub(r"(?<!`)(`+)(?!`)(.*?)(?<!`)\1(?!`)", "", text, flags=re.S)
            for target in inline.findall(text):
                parts = urlsplit(target.strip("<>"))
                if parts.scheme or parts.netloc:
                    continue
                destination = page.parent / unquote(parts.path) if parts.path else page
                if not destination.exists():
                    problems.append(f"Broken documentation link in {page.relative_to(root)}: {target}")
                elif parts.fragment and destination.is_file() and destination.suffix.lower() == ".md":
                    content = re.sub(r"```.*?```", "", destination.read_text(), flags=re.S)
                    if unquote(parts.fragment) not in heading_slugs(content):
                        problems.append(f"Missing documentation anchor in {page.relative_to(root)}: {target}")
    return problems


def run_archive_check(root, coverage_scope=()):
    command = [sys.executable, str(Path(root) / "history/tools/history.py"), "check"]
    for pattern in normalize_scope(coverage_scope):
        command += ["--coverage-scope", pattern]
    result = subprocess.run(command,
                            cwd=root, text=True, capture_output=True)
    if result.stdout:
        print(result.stdout.rstrip())
    if result.returncode:
        return [result.stderr.strip() or "History archive check failed"]
    return []


def start(args):
    if not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", args.session):
        raise ValueError("Use a lowercase session name with letters, numbers and hyphens")
    path = ROOT / "versions/epsilon/.factory/work" / (args.session + ".json")
    if path.exists():
        raise ValueError(f"Session already exists: {args.session}; keep its baseline or choose a new name")
    state = baseline(ROOT, args.session, args.scope)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(state, indent=2) + "\n")
    print(f"Started {args.session}: {len(state['files'])} maintained files, {len(state['history_entry_ids'])} existing history entries")
    if state["scope"]:
        print("Owned scope: " + ", ".join(state["scope"]))
    print(path.relative_to(ROOT))


def verify(args):
    problems = []
    owned_scope = []
    current = load_index(ROOT)
    if args.docs_housekeeping and not args.session:
        raise ValueError("--docs-housekeeping is for local sessions. Git comparisons read the head commit trailer.")
    if args.session:
        candidate = Path(args.session)
        path = candidate if candidate.suffix == ".json" else ROOT / "versions/epsilon/.factory/work" / (args.session + ".json")
        if not path.exists():
            raise ValueError(f"Missing work baseline: {path}; run factory.py start before editing")
        previous = json.loads(path.read_text())
        if previous.get("schema_version") != 1:
            raise ValueError("Unsupported work-baseline schema")
        owned_scope = normalize_scope(previous.get("scope", []))
        files = filter_scope(capture_files(ROOT), owned_scope)
        scoped_previous = dict(previous, files=filter_scope(previous["files"], owned_scope))
        problems += change_problems(scoped_previous, files, current, strict_new_entries=not owned_scope,
                                    docs_housekeeping=args.docs_housekeeping)
        if owned_scope:
            print("Owned scope: " + ", ".join(owned_scope))
        print(f"Change scope: {len(changed_files(scoped_previous['files'], files))} changed maintained file states")
    elif args.base:
        previous, files, bootstrap = git_baseline(ROOT, args.base, args.head)
        trailers = git(ROOT, "show", "-s", "--format=%(trailers:key=History-Exemption,valueonly)", resolve_commit(ROOT, args.head))
        problems += change_problems(previous, files, current, bootstrap=bootstrap,
                                    docs_housekeeping=trailers.strip() == "docs-housekeeping")
        print(f"Change scope: {len(changed_files(previous['files'], files))} changed maintained file states"
              + ("; first Git adoption of the retrospective archive" if bootstrap else ""))
    elif not args.archive_only:
        raise ValueError("Choose --session, --base or explicit --archive-only; no change baseline is assumed")
    problems += run_archive_check(ROOT, coverage_scope=owned_scope)
    problems += generated_history_problems(ROOT)
    problems += documentation_problems(ROOT)
    if problems:
        raise ValueError("\n".join(sorted(set(problems))))
    if owned_scope:
        print("PASS factory: owned change evidence and scoped current-file coverage; "
              "global immutable bindings, recorded snapshots, generated documents and documentation links")
    else:
        print("PASS factory: history evidence, immutable bindings, generated documents and documentation links")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    command = commands.add_parser("start", help="Capture a work baseline before changing files")
    command.add_argument("session")
    command.add_argument("--scope", action="append", default=[], metavar="GLOB",
                         help="Owned repository-relative glob; repeat for independent local work")
    command.set_defaults(handler=start)
    command = commands.add_parser("verify", help="Check archive structure and significant-change evidence")
    scope = command.add_mutually_exclusive_group(required=True)
    scope.add_argument("--session", help="Session name or baseline JSON path")
    scope.add_argument("--base", help="Git base commit for CI comparison")
    scope.add_argument("--archive-only", action="store_true", help="Check structure without claiming a change comparison")
    command.add_argument("--docs-housekeeping", action="store_true",
                         help="Declare a local Markdown-only typo, formatting or broken-link repair")
    command.add_argument("--head", default="HEAD", help="Git head commit; used with --base")
    command.set_defaults(handler=verify)
    args = parser.parse_args()
    try:
        args.handler(args)
    except (OSError, ValueError, KeyError, TypeError, json.JSONDecodeError) as error:
        print("ERROR: " + str(error), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
