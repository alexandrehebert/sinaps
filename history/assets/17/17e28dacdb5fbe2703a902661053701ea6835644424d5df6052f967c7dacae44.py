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
        archive.COVERAGE_ROOTS = ["epsilon/art"]
        (archive.HISTORY / "entries").mkdir(parents=True)
        (archive.ROOT / "epsilon/art").mkdir(parents=True)
        (archive.ROOT / "epsilon/README.md").write_text("# Epsilon\n")
        (archive.ROOT / "epsilon/PLAN.md").write_text("# Plan\n")
        (archive.HISTORY / "inbox").mkdir()
        (archive.HISTORY / "inbox/motion-grid-guide-v6-user-saved.png").write_bytes(b"saved capture")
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
        source = archive.ROOT / "epsilon/art/food.png"
        source.write_bytes(b"first painting")
        self.entry(1, ["epsilon/art/food.png"])
        first = self.build()[0]["artifacts"][0]
        source.write_bytes(b"second painting")
        self.entry(2, ["epsilon/art/food.png"])
        entries = self.build()
        self.assertEqual(entries[0]["artifacts"][0], first)
        self.assertEqual((archive.ROOT / first["snapshot"]).read_bytes(), b"first painting")
        self.assertNotEqual(entries[1]["artifacts"][0]["sha256"], first["sha256"])
        self.check()

    def test_duplicates_share_bytes_and_video_has_player_and_fallback(self):
        for filename in ["original.png", "copy.png"]:
            (archive.ROOT / "epsilon/art" / filename).write_bytes(b"same pixels")
        (archive.ROOT / "epsilon/art/movie.mp4").write_bytes(b"movie bytes")
        self.entry(1, ["epsilon/art/**"])
        entry = self.build()[0]
        self.assertEqual(len({a["snapshot"] for a in entry["artifacts"]}), 2)
        text = (archive.ROOT / entry["page"]).read_text()
        self.assertEqual(text.count("!["), 1)
        self.assertIn("<video controls", text)
        self.assertIn("[Open video]", text)
        self.check()

    def test_a_new_unrecorded_file_fails_coverage(self):
        source = archive.ROOT / "epsilon/art/food.png"
        source.write_bytes(b"painting")
        self.entry(1, ["epsilon/art/food.png"])
        self.build()
        (archive.ROOT / "epsilon/art/new.png").write_bytes(b"new artwork")
        with self.assertRaisesRegex(ValueError, "Unrecorded current file state"):
            self.check()

    def test_corruption_fails_and_missing_working_file_keeps_history_readable(self):
        source = archive.ROOT / "epsilon/art/food.png"
        source.write_bytes(b"painting")
        self.entry(1, ["epsilon/art/food.png"])
        artifact = self.build()[0]["artifacts"][0]
        source.unlink()
        self.build()
        self.check()
        (archive.ROOT / artifact["snapshot"]).write_bytes(b"modified archive")
        with self.assertRaisesRegex(ValueError, "modified snapshot"):
            self.check()

    def test_explicit_markdown_is_a_raw_source_attachment(self):
        (archive.ROOT / "epsilon/PLAN.md").write_text("# Original plan\n")
        self.entry(1, ["epsilon/PLAN.md"])
        artifact = self.build()[0]["artifacts"][0]
        self.assertTrue(artifact["snapshot"].endswith(".md.txt"))
        self.assertEqual(artifact["kind"], "attachment")
        self.check()


if __name__ == "__main__":
    unittest.main()
