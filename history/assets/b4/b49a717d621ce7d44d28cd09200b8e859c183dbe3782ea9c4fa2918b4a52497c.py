"""Regression checks for immutable history, media rendering and archive coverage."""

from contextlib import redirect_stdout
import importlib.util
import io
import json
from pathlib import Path
import tempfile
from types import SimpleNamespace
import unittest

SPEC = importlib.util.spec_from_file_location("sinaps_history", Path(__file__).with_name("history.py"))
archive = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(archive)


class HistoryTest(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix="sinaps-history-test-")
        self.original = (archive.ROOT, archive.HISTORY, archive.INDEX, archive.COVERAGE_ROOTS)
        archive.ROOT = Path(self.temporary.name)
        archive.HISTORY = archive.ROOT / "history"
        archive.INDEX = archive.HISTORY / "index.json"
        archive.COVERAGE_ROOTS = ["versions/epsilon/art"]
        (archive.HISTORY / "entries").mkdir(parents=True)
        (archive.ROOT / "versions/epsilon/art").mkdir(parents=True)
        (archive.ROOT / "versions/epsilon/README.md").write_text("# Epsilon\n")
        (archive.ROOT / "versions/epsilon/PLAN.md").write_text("# Plan\n")
        (archive.HISTORY / "inbox").mkdir()
        (archive.HISTORY / "inbox/motion-grid-guide-v6-user-saved.png").write_bytes(b"saved capture")
        (archive.ROOT / "docs/engineering").mkdir(parents=True)
        (archive.ROOT / "docs/engineering/FACTORY.md").write_text("# Factory\n")
        (archive.ROOT / "AGENTS.md").write_text("# Instructions\n")
        self.options = SimpleNamespace(recorded_on="2026-11-28")

    def tearDown(self):
        archive.ROOT, archive.HISTORY, archive.INDEX, archive.COVERAGE_ROOTS = self.original
        self.temporary.cleanup()

    def entry(self, number, sources):
        item = {"id": f"change-{number}", "order": f"01.{number:02}", "title": f"Change {number}",
                "summary": "A retained change.", "details": ["What changed and why."],
                "status": "review-pending", "date": None, "include": sources}
        (archive.HISTORY / "entries" / f"change-{number}.json").write_text(json.dumps(item))

    def build(self):
        with redirect_stdout(io.StringIO()):
            archive.build(self.options)
        return archive.read_index()["entries"]

    def check(self):
        with redirect_stdout(io.StringIO()):
            archive.check(self.options)

    def test_changed_working_file_does_not_replace_an_old_snapshot(self):
        source = archive.ROOT / "versions/epsilon/art/food.png"
        source.write_bytes(b"first painting")
        self.entry(1, ["versions/epsilon/art/food.png"])
        first = self.build()[0]["artifacts"][0]
        source.write_bytes(b"second painting")
        self.entry(2, ["versions/epsilon/art/food.png"])
        entries = self.build()
        self.assertEqual(entries[0]["artifacts"][0], first)
        self.assertEqual((archive.ROOT / first["snapshot"]).read_bytes(), b"first painting")
        self.assertNotEqual(entries[1]["artifacts"][0]["sha256"], first["sha256"])
        self.check()

    def test_duplicates_share_bytes_and_video_has_player_and_fallback(self):
        for filename in ["original.png", "copy.png"]:
            (archive.ROOT / "versions/epsilon/art" / filename).write_bytes(b"same pixels")
        (archive.ROOT / "versions/epsilon/art/movie.mp4").write_bytes(b"movie bytes")
        self.entry(1, ["versions/epsilon/art/**"])
        entry = self.build()[0]
        self.assertEqual(len({a["snapshot"] for a in entry["artifacts"]}), 2)
        text = (archive.ROOT / entry["page"]).read_text()
        self.assertEqual(text.count("!["), 1)
        self.assertIn("<video controls", text)
        self.assertIn("[Open video]", text)
        self.check()

    def test_a_new_unrecorded_file_fails_coverage(self):
        source = archive.ROOT / "versions/epsilon/art/food.png"
        source.write_bytes(b"painting")
        self.entry(1, ["versions/epsilon/art/food.png"])
        self.build()
        (archive.ROOT / "versions/epsilon/art/new.png").write_bytes(b"new artwork")
        with self.assertRaisesRegex(ValueError, "Unrecorded current file state"):
            self.check()

    def test_corruption_fails_and_missing_working_file_keeps_history_readable(self):
        source = archive.ROOT / "versions/epsilon/art/food.png"
        source.write_bytes(b"painting")
        self.entry(1, ["versions/epsilon/art/food.png"])
        artifact = self.build()[0]["artifacts"][0]
        source.unlink()
        self.build()
        self.check()
        (archive.ROOT / artifact["snapshot"]).write_bytes(b"modified archive")
        with self.assertRaisesRegex(ValueError, "modified snapshot"):
            self.check()

    def test_relocated_legacy_sources_keep_their_archive_binding_and_live_link(self):
        old_source = archive.ROOT / "epsilon/art/food.png"
        old_source.parent.mkdir(parents=True, exist_ok=True)
        old_source.write_bytes(b"archived painting")
        self.entry(1, ["epsilon/art/food.png"])
        first = self.build()[0]["artifacts"][0]
        new_source = archive.ROOT / "versions/epsilon/art/food.png"
        new_source.parent.mkdir(parents=True, exist_ok=True)
        old_source.rename(new_source)
        relocation = {"from": "epsilon/", "to": "versions/epsilon/"}
        second = {"id": "change-2", "order": "01.02", "title": "Move version folders",
                  "summary": "Group the version folders.", "details": ["Keep the archived bytes."],
                  "status": "verified", "date": "2026-12-01", "include": [],
                  "relocations": [relocation]}
        (archive.HISTORY / "entries/change-2.json").write_text(json.dumps(second))
        entries = self.build()
        self.assertEqual(entries[0]["artifacts"][0], first)
        page = (archive.ROOT / entries[0]["page"]).read_text()
        self.assertIn("../../versions/epsilon/art/food.png", page)
        self.check()

    def test_explicit_markdown_is_a_raw_source_attachment(self):
        (archive.ROOT / "versions/epsilon/PLAN.md").write_text("# Original plan\n")
        self.entry(1, ["versions/epsilon/PLAN.md"])
        artifact = self.build()[0]["artifacts"][0]
        self.assertTrue(artifact["snapshot"].endswith(".md.txt"))
        self.assertEqual(artifact["kind"], "attachment")
        self.check()

    def test_ci_skill_and_explicit_dotfile_sources_can_be_archived(self):
        for filename in [".github/workflows/quality.yml", ".agents/skills/delivery/SKILL.md", ".gitignore"]:
            path = archive.ROOT / filename
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text("maintained project configuration\n")
        self.entry(1, [".github/**/*", ".agents/skills/delivery/SKILL.md", ".gitignore"])
        entry = self.build()[0]
        self.assertEqual(len(entry["artifacts"]), 3)
        self.check()

    def test_verification_commands_and_inline_code_are_not_document_links(self):
        self.entry(1, [])
        path = archive.HISTORY / "entries/change-1.json"
        entry = json.loads(path.read_text())
        entry["details"] = ["The expression `f['checks'](Path.cwd())` is code, not a file link."]
        entry["verification"] = {"commands": ["python3 -c \"f['checks'](Path.cwd())\""], "outcome": "Passed"}
        path.write_text(json.dumps(entry))
        page = archive.ROOT / self.build()[0]["page"]
        self.assertIn('```sh\npython3 -c', page.read_text())
        self.check()
        page.write_text(page.read_text() + "\n[Real broken link](missing.md)\n")
        with self.assertRaisesRegex(ValueError, "Broken link"):
            self.check()

    def test_scoped_coverage_preserves_global_snapshot_integrity(self):
        source = archive.ROOT / "versions/epsilon/art/owned.png"
        source.write_bytes(b"owned painting")
        self.entry(1, ["versions/epsilon/art/owned.png"])
        artifact = self.build()[0]["artifacts"][0]
        (archive.ROOT / "versions/epsilon/art/parallel.png").write_bytes(b"another task in progress")
        scoped = SimpleNamespace(coverage_scope=["versions/epsilon/art/owned*"])
        with redirect_stdout(io.StringIO()):
            archive.check(scoped)
        with self.assertRaisesRegex(ValueError, "Unrecorded current file state"):
            self.check()
        source.write_bytes(b"unrecorded owned revision")
        with self.assertRaisesRegex(ValueError, "Unrecorded current file state"):
            archive.check(scoped)
        source.write_bytes(b"owned painting")
        (archive.ROOT / artifact["snapshot"]).write_bytes(b"broken historical bytes")
        with self.assertRaisesRegex(ValueError, "modified snapshot"):
            archive.check(scoped)


if __name__ == "__main__":
    unittest.main()
