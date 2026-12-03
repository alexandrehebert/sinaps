"""Behavioral regressions for significant-change evidence and history enforcement."""

import copy
from contextlib import redirect_stdout
import hashlib
import importlib.util
import io
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

SPEC = importlib.util.spec_from_file_location("sinaps_factory", Path(__file__).with_name("factory.py"))
factory = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(factory)


def delivery(entry_id="new-change", sources=None, **extra):
    result = {"id": entry_id, "title": "Changed behavior", "summary": "Fix the observable result.",
              "details": ["Explain the cause and effect."], "status": "verified", "date": "2026-11-28",
              "verification": {"commands": ["python3 -m unittest"], "outcome": "Passed"},
              "artifacts": [{"source": path, "sha256": sha} for path, sha in (sources or {}).items()]}
    result.update(extra)
    return result


class ChangeEvidenceTest(unittest.TestCase):
    def setUp(self):
        self.before = {"schema_version": 1, "files": {"versions/epsilon/game.gd": "old"},
                       "history_entry_ids": [], "history_artifacts": {}}

    def problems(self, entries, files=None, **options):
        return factory.change_problems(self.before, files or {"versions/epsilon/game.gd": "new"}, {"entries": entries}, **options)

    def test_significant_change_without_new_entry_fails(self):
        self.assertTrue(any("NEW dated history entry" in p for p in self.problems([])))

    def test_declared_housekeeping_passes_for_existing_markdown(self):
        self.before["files"] = {"versions/epsilon/GAME-DESIGN.md": "old"}
        self.assertEqual(self.problems([], {"versions/epsilon/GAME-DESIGN.md": "new"},
                                       docs_housekeeping=True), [])

    def test_housekeeping_cannot_cover_mixed_gameplay_animation_or_art_changes(self):
        self.before["files"] = {"README.md": "old"}
        for path in ["versions/epsilon/game.gd", "versions/epsilon/animation.tscn", "versions/epsilon/art/food.png",
                     "versions/epsilon/new-guide.md"]:
            with self.subTest(path=path):
                problems = self.problems([], {"README.md": "new", path: "new"},
                                         docs_housekeeping=True)
                self.assertIn(f"Documentation housekeeping cannot exempt this change: {path}", problems)

    def test_unrelated_entry_and_stale_source_hash_fail(self):
        for sources in [{"README.md": "new"}, {"versions/epsilon/game.gd": "old"}]:
            self.assertTrue(any("not snapshotted" in p for p in self.problems([delivery(sources=sources)])))

    def test_matching_new_delivery_passes(self):
        self.assertEqual(self.problems([delivery(sources={"versions/epsilon/game.gd": "new"})]), [])

    def test_old_entry_cannot_cover_new_changes(self):
        old = delivery("old-change", {"versions/epsilon/game.gd": "new"})
        self.before["history_entry_ids"] = ["old-change"]
        self.before["history_artifacts"] = {"old-change": old["artifacts"]}
        self.assertTrue(self.problems([old]))

    def test_deletion_needs_explicit_removed_record(self):
        current = {"versions/epsilon/other.gd": "same"}
        self.before["files"]["versions/epsilon/other.gd"] = "same"
        self.assertTrue(any("Deleted file" in p for p in self.problems([delivery()], current)))
        self.assertEqual(self.problems([delivery(removed=["versions/epsilon/game.gd"])], current), [])

    def test_content_preserving_folder_relocation_needs_no_duplicate_snapshot(self):
        self.before["files"] = {"epsilon/art/food.png": "same-bytes"}
        current = {"versions/epsilon/art/food.png": "same-bytes"}
        entry = delivery(relocations=[{"from": "epsilon/", "to": "versions/epsilon/"}])
        self.assertEqual(self.problems([entry], current), [])

    def test_disjoint_sources_may_relocate_into_nested_destinations(self):
        pairs = factory.relocation_pairs([
            delivery(relocations=[{"from": "epsilon/", "to": "versions/epsilon/"},
                                  {"from": "tools/", "to": "versions/epsilon/tools/"}])
        ])
        self.assertEqual(factory.relocate_path("tools/factory.py", pairs),
                         "versions/epsilon/tools/factory.py")

    def test_relocated_file_edits_still_need_a_snapshot(self):
        self.before["files"] = {"epsilon/game.gd": "old-bytes"}
        current = {"versions/epsilon/game.gd": "new-bytes"}
        relocation = {"from": "epsilon/", "to": "versions/epsilon/"}
        self.assertTrue(self.problems([delivery(relocations=[relocation])], current))
        entry = delivery(sources={"versions/epsilon/game.gd": "new-bytes"}, relocations=[relocation])
        self.assertEqual(self.problems([entry], current), [])

    def test_scoped_delivery_ignores_relocations_outside_its_owned_paths(self):
        entry = delivery(sources={"versions/epsilon/game.gd": "new"},
                         relocations=[{"from": "foxtrot/", "to": "versions/foxtrot/"}])
        self.assertEqual(self.problems([entry], strict_new_entries=False), [])

    def test_relocation_must_preserve_every_starting_path(self):
        self.before["files"] = {"epsilon/game.gd": "old-bytes"}
        entry = delivery(relocations=[{"from": "epsilon/", "to": "versions/epsilon/"}])
        self.assertTrue(any("Relocated file is missing" in problem
                            for problem in self.problems([entry], {"versions/epsilon/other.gd": "old-bytes"})))

    def test_frozen_artifact_reassignment_fails_even_without_source_changes(self):
        self.before["history_entry_ids"] = ["old-change"]
        self.before["history_artifacts"] = {"old-change": [{"source": "art.png", "sha256": "original"}]}
        old = delivery("old-change", {"art.png": "replacement"})
        self.assertTrue(any("Frozen artifact" in p for p in self.problems([old], self.before["files"])))

    def test_bookkeeping_only_and_preexisting_dirty_state_are_not_new_work(self):
        current = dict(self.before["files"], **{"history/index.json": "generated", "CHANGELOG.md": "generated"})
        self.assertEqual(factory.changed_files(self.before["files"], current), set())
        self.assertEqual(self.problems([], current), [])

    def test_bootstrap_can_reuse_backfill_evidence_but_requires_a_verified_delivery(self):
        legacy = {"id": "legacy", "artifacts": [{"source": "versions/epsilon/game.gd", "sha256": "new"}]}
        self.assertTrue(self.problems([legacy], bootstrap=True))
        self.assertEqual(self.problems([legacy, delivery()], bootstrap=True), [])
        self.assertTrue(self.problems([legacy, delivery()]))

    def test_missing_actual_verification_does_not_count_as_delivery(self):
        entry = delivery(sources={"versions/epsilon/game.gd": "new"}, verification={"commands": [], "outcome": "Passed"})
        self.assertTrue(self.problems([entry]))

    def test_owned_scope_requires_evidence_without_claiming_parallel_work(self):
        self.before["files"]["versions/epsilon/parallel.gd"] = "parallel before"
        after = {"versions/epsilon/game.gd": "new", "versions/epsilon/parallel.gd": "parallel after"}
        baseline_copy = copy.deepcopy(self.before)
        scoped_previous = dict(self.before, files=factory.filter_scope(self.before["files"], ["versions/epsilon/game.gd"]))
        scoped_after = factory.filter_scope(after, ["versions/epsilon/game.gd"])
        incomplete_parallel = {"id": "parallel", "artifacts": [{"source": "versions/epsilon/parallel.gd", "sha256": "parallel after"}]}
        self.assertTrue(factory.change_problems(scoped_previous, scoped_after,
                        {"entries": [incomplete_parallel]}, strict_new_entries=False))
        entries = [delivery(sources={"versions/epsilon/game.gd": "new"}), incomplete_parallel]
        self.assertEqual(factory.change_problems(scoped_previous, scoped_after,
                         {"entries": entries}, strict_new_entries=False), [])
        self.assertTrue(factory.change_problems(self.before, after, {"entries": entries}))
        self.assertEqual(self.before, baseline_copy)

    def test_incomplete_record_touching_owned_delta_and_prior_rewrites_still_fail(self):
        entries = [delivery(sources={"versions/epsilon/game.gd": "new"}),
                   {"id": "incomplete-owned", "artifacts": [{"source": "versions/epsilon/game.gd", "sha256": "new"}]}]
        self.assertTrue(any("Incomplete delivery" in p for p in self.problems(entries, strict_new_entries=False)))
        old = delivery("old", {"versions/epsilon/parallel.gd": "frozen"})
        self.before["history_entry_ids"] = ["old"]
        self.before["history_artifacts"] = {"old": copy.deepcopy(old["artifacts"])}
        old["artifacts"][0]["sha256"] = "rewritten elsewhere"
        self.assertTrue(any("Frozen artifact" in p for p in self.problems(
            [old, delivery(sources={"versions/epsilon/game.gd": "new"})], strict_new_entries=False)))


class WorkingTreeTest(unittest.TestCase):
    def test_owned_scope_baseline_keeps_all_original_hashes_and_cannot_be_reset(self):
        with tempfile.TemporaryDirectory(prefix="sinaps-factory-scope-") as directory:
            root = Path(directory)
            (root / "docs").mkdir()
            (root / "docs/guide.md").write_text("original guide")
            (root / "game.gd").write_text("parallel source")
            from types import SimpleNamespace
            args = SimpleNamespace(session="owned-docs", scope=["docs/**"])
            with mock.patch.object(factory, "ROOT", root), redirect_stdout(io.StringIO()):
                factory.start(args)
                path = root / "versions/epsilon/.factory/work/owned-docs.json"
                original = path.read_bytes()
                state = json.loads(original)
                self.assertEqual(set(state["files"]), {"docs/guide.md", "game.gd"})
                self.assertEqual(state["scope"], ["docs/**"])
                with self.assertRaisesRegex(ValueError, "already exists"):
                    factory.start(args)
                self.assertEqual(path.read_bytes(), original)
            self.assertEqual(factory.filter_scope(state["files"], ["./docs/**"]),
                             {"docs/guide.md": state["files"]["docs/guide.md"]})
            with self.assertRaisesRegex(ValueError, "inside the repository"):
                factory.filter_scope(state["files"], ["../other/**"])

    def test_archive_scope_only_limits_coverage_and_ci_has_no_scope_override(self):
        from types import SimpleNamespace
        with mock.patch.object(factory.subprocess, "run", return_value=SimpleNamespace(returncode=0, stdout="", stderr="")) as run:
            self.assertEqual(factory.run_archive_check(Path("/fixture"), ["docs/**", ".agents/**"]), [])
            self.assertEqual(run.call_args.args[0][-4:], ["--coverage-scope", "docs/**", "--coverage-scope", ".agents/**"])
            factory.run_archive_check(Path("/fixture"))
            self.assertNotIn("--coverage-scope", run.call_args.args[0])
        result = subprocess.run([sys.executable, str(Path(__file__).with_name("factory.py")),
                                 "verify", "--base", "HEAD", "--scope", "docs/**"], capture_output=True, text=True)
        self.assertEqual(result.returncode, 2)
        self.assertIn("unrecognized arguments", result.stderr)

    def test_documentation_ignores_code_spans_but_still_checks_real_links(self):
        with tempfile.TemporaryDirectory(prefix="sinaps-factory-docs-") as directory:
            root = Path(directory)
            (root / "target.md").write_text("# Real heading\n")
            page = root / "README.md"
            code_and_valid_link = (
                '# Guide\n\n`python3 -c "f[\'documentation_problems\'](Path.cwd())"`\n\n'
                '``code with a literal ` and [fake link](not-a-file.md)``\n\n'
                '[Valid](target.md#real-heading)\n'
            )
            page.write_text(code_and_valid_link + "[Broken](missing.md)\n")
            problems = factory.documentation_problems(root)
            self.assertEqual(len(problems), 1)
            self.assertIn("missing.md", problems[0])
            page.write_text(code_and_valid_link)
            self.assertEqual(factory.documentation_problems(root), [])

    def test_capture_includes_agent_ci_and_docs_but_excludes_generated_and_caches(self):
        with tempfile.TemporaryDirectory(prefix="sinaps-factory-test-") as directory:
            root = Path(directory)
            watched = [".agents/skills/delivery/SKILL.md", ".github/workflows/quality.yml", ".gitignore",
                       "docs/WORKFLOW.md", "history/tools/history.py", "history/inbox/capture.png"]
            ignored = [".git/config", ".factory/work/test.json", "versions/epsilon/.godot/editor.log",
                       "history/assets/hash.png", "history/changes/old.md", "history/entries/old.json",
                       "history/index.json", "history/README.md", "CHANGELOG.md", "versions/epsilon/file.gd.uid"]
            for name in watched + ignored:
                path = root / name
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(name)
            self.assertEqual(set(factory.capture_files(root)), set(watched))

    def test_git_comparison_detects_source_change_and_explicit_first_adoption(self):
        with tempfile.TemporaryDirectory(prefix="sinaps-factory-git-") as directory:
            root = Path(directory)
            def git(*arguments):
                return subprocess.check_output(["git", "-C", str(root), *arguments], stderr=subprocess.DEVNULL).decode().strip()
            git("init", "-q")
            git("config", "user.email", "factory-test@example.invalid")
            git("config", "user.name", "Factory test")
            (root / "game.gd").write_text("before")
            git("add", ".")
            git("commit", "-qm", "base")
            base = git("rev-parse", "HEAD")
            (root / "game.gd").write_text("after")
            git("add", ".")
            git("commit", "-qm", "head")
            previous, files, bootstrap = factory.git_baseline(root, base, "HEAD")
            self.assertTrue(bootstrap)
            self.assertEqual(factory.changed_files(previous["files"], files), {"game.gd"})
            self.assertEqual(files["game.gd"], hashlib.sha256(b"after").hexdigest())
            (root / "game.gd").write_text("unstaged")
            with self.assertRaisesRegex(ValueError, "does not match --head"):
                factory.git_baseline(root, base, "HEAD")

    def test_generated_documents_are_checked_without_rewriting_them(self):
        with tempfile.TemporaryDirectory(prefix="sinaps-factory-pages-") as directory:
            root = Path(directory)
            (root / "history/tools").mkdir(parents=True)
            source = Path(__file__).resolve().parents[3] / "history/tools/history.py"
            shutil.copyfile(source, root / "history/tools/history.py")
            module = factory.load_history_module(root)
            module.COVERAGE_ROOTS = ["versions/epsilon/art"]
            (root / "history/entries").mkdir()
            (root / "versions/epsilon/art").mkdir(parents=True)
            artifact = root / "versions/epsilon/art/item.png"
            artifact.write_bytes(b"pixels")
            metadata = {"id": "example", "order": "01.01", "title": "Example", "summary": "A result.",
                        "details": ["A change."], "status": "review-pending", "include": ["versions/epsilon/art/item.png"]}
            (root / "history/entries/example.json").write_text(json.dumps(metadata))
            from types import SimpleNamespace
            with redirect_stdout(io.StringIO()):
                module.build(SimpleNamespace(recorded_on="2026-11-28"))
            # The copied generator uses its standard coverage configuration.
            index_path = root / "history/index.json"
            index = json.loads(index_path.read_text())
            index["coverage_roots"] = factory.load_history_module(root).COVERAGE_ROOTS
            index_path.write_text(json.dumps(index))
            self.assertEqual(factory.generated_history_problems(root), [])
            page = root / "history/changes/example.md"
            page.write_text("Accidental manual edit")
            self.assertTrue(any("Generated document is stale" in p for p in factory.generated_history_problems(root)))
            self.assertEqual(page.read_text(), "Accidental manual edit")


if __name__ == "__main__":
    unittest.main()
