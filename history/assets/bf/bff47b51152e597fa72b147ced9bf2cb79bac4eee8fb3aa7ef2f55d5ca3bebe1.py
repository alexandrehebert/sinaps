"""Failure contracts for the pinned Web exporter, without launching Godot."""

import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

import export_web


class ExportWebTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.toolchain = {
            "engine_version": "4.6.3.stable.official.7d41c59c4",
            "preset": "Web proof",
            "release_template": {
                "path": "template.zip",
                "sha256": hashlib.sha256(b"template").hexdigest(),
            },
            "template_archive": {"url": "https://example.invalid/templates.tpz", "sha256": "a" * 64},
        }

    def write_preset(self, threads="false", template="res://template.zip"):
        (self.root / "export_presets.cfg").write_text(
            '[preset.0]\nname="Web proof"\nplatform="Web"\n'
            f'[preset.0.options]\nvariant/thread_support={threads}\n'
            f'custom_template/release="{template}"\n', encoding="utf-8"
        )

    def write_recipe(self, path, content):
        target = self.root / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(content)
        return target

    def test_exact_engine_version_required(self):
        export_web.validate_version(self.toolchain["engine_version"] + "\n", self.toolchain["engine_version"])
        for value in ("4.6.3.stable.custom.7d41c59c4", "4.6.2.stable.official.7d41c59c4"):
            with self.subTest(value=value), self.assertRaises(export_web.ExportError):
                export_web.validate_version(value, self.toolchain["engine_version"])

    def test_missing_and_modified_template_rejected(self):
        with self.assertRaisesRegex(export_web.ExportError, "Missing matching"):
            export_web.validate_template(self.root, self.toolchain)
        (self.root / "template.zip").write_bytes(b"template")
        export_web.validate_template(self.root, self.toolchain)
        (self.root / "template.zip").write_bytes(b"different version")
        with self.assertRaisesRegex(export_web.ExportError, "SHA-256 mismatch"):
            export_web.validate_template(self.root, self.toolchain)

    def test_preset_requires_pinned_single_thread_template(self):
        self.write_preset()
        export_web.validate_preset(self.root, self.toolchain)
        self.write_preset(threads="true")
        with self.assertRaisesRegex(export_web.ExportError, "disable"):
            export_web.validate_preset(self.root, self.toolchain)
        self.write_preset(template="res://other.zip")
        with self.assertRaisesRegex(export_web.ExportError, "pinned"):
            export_web.validate_preset(self.root, self.toolchain)

    @patch("export_web.subprocess.run")
    def test_zero_exit_with_engine_error_fails(self, run):
        run.return_value = subprocess.CompletedProcess([], 0, "SCRIPT ERROR: invalid script\n", "")
        with self.assertRaisesRegex(export_web.ExportError, "exit 0"):
            export_web.run_engine(Path("godot.sh"), [], self.root / "export.log")
        self.assertIn("invalid script", (self.root / "export.log").read_text())

    @patch("export_web.subprocess.run")
    def test_nonzero_exit_without_error_text_fails(self, run):
        run.return_value = subprocess.CompletedProcess([], 3, "", "")
        with self.assertRaisesRegex(export_web.ExportError, "exit 3"):
            export_web.run_engine(Path("godot.sh"), [], self.root / "export.log")

    def test_missing_or_empty_output_cannot_be_a_success(self):
        for name in export_web.REQUIRED_OUTPUTS[:-1]:
            (self.root / name).write_bytes(b"output")
        with self.assertRaisesRegex(export_web.ExportError, "index.pck"):
            export_web.artifact_report(self.root, self.toolchain)
        (self.root / "index.pck").write_bytes(b"")
        with self.assertRaisesRegex(export_web.ExportError, "index.pck"):
            export_web.artifact_report(self.root, self.toolchain)

    def test_report_tracks_bytes_hashes_and_reproducible_estimates(self):
        for name in export_web.REQUIRED_OUTPUTS:
            (self.root / name).write_bytes(name.encode() * 20)
        (self.root / "export.log").write_text("not a hosted artifact")
        (self.root / "build-report.json").write_text("not a hosted artifact")
        first = export_web.artifact_report(self.root, self.toolchain)
        self.assertEqual(first, export_web.artifact_report(self.root, self.toolchain))
        self.assertEqual(len(first["artifacts"]), 4)
        self.assertEqual(first["total_bytes"], sum((self.root / n).stat().st_size for n in export_web.REQUIRED_OUTPUTS))
        for artifact in first["artifacts"]:
            self.assertEqual(artifact["sha256"], hashlib.sha256((self.root / artifact["path"]).read_bytes()).hexdigest())
        json.dumps(first)

    def test_import_normalization_changes_only_existing_alpha_setting(self):
        original = (
            b'[remap]\r\nimporter="texture"\r\n[params]\r\ncompress/mode=0\r\n'
            b'process/fix_alpha_border=true\r\nprocess/premult_alpha=false\r\n'
            b'mipmaps/generate=false\r\n'
        )
        path = self.write_recipe("art/exports/arena/walls/top.png.import", original)
        self.assertEqual(
            export_web.normalize_pixel_imports(self.root),
            ["art/exports/arena/walls/top.png.import"],
        )
        self.assertEqual(path.read_bytes(), original.replace(b"fix_alpha_border=true", b"fix_alpha_border=false"))
        self.assertEqual(export_web.normalize_pixel_imports(self.root), [])

    def test_import_normalization_preserves_scope_absent_and_false_settings(self):
        recipes = {
            "art/source/painting.png.import": b"process/fix_alpha_border=true\n",
            "art/previews/review.png.import": b"process/fix_alpha_border=true\n",
            "art/exports/frame.jpeg.import": b"process/fix_alpha_border=true\n",
            "art/exports/absent.png.import": b"[params]\ncompress/mode=0\n",
            "art/exports/false.png.import": b"process/fix_alpha_border=false\n",
            "art/exports/comment.png.import": b";process/fix_alpha_border=true\n",
        }
        for path, original in recipes.items():
            self.write_recipe(path, original)
        self.assertEqual(export_web.normalize_pixel_imports(self.root), [])
        for path, original in recipes.items():
            with self.subTest(path=path):
                self.assertEqual((self.root / path).read_bytes(), original)

    @patch("export_web.run_engine")
    def test_reimport_only_when_discovered_recipes_need_normalization(self, run):
        (self.root / "template.zip").write_bytes(b"template")
        self.write_preset()
        recipe = self.write_recipe("art/exports/arena/frame.png.import", b"process/fix_alpha_border=true\n")

        def fake_engine(_launcher, arguments, _log):
            if "--export-release" in arguments:
                stage = Path(arguments[-1]).parent
                for name in export_web.REQUIRED_OUTPUTS:
                    (stage / name).write_bytes(b"output")
            return self.toolchain["engine_version"] + "\n"

        run.side_effect = fake_engine
        first = export_web.export(self.root, self.root / "web", self.toolchain)
        self.assertEqual(first["texture_import"]["normalized_count"], 1)
        self.assertEqual(recipe.read_bytes(), b"process/fix_alpha_border=false\n")
        self.assertEqual(sum("--import" in call.args[1] for call in run.call_args_list), 2)
        run.reset_mock()
        second = export_web.export(self.root, self.root / "web", self.toolchain)
        self.assertEqual(second["texture_import"]["normalized_count"], 0)
        self.assertEqual(sum("--import" in call.args[1] for call in run.call_args_list), 1)

    @patch("export_web.run_engine")
    def test_stale_existing_output_does_not_hide_missing_export(self, run):
        (self.root / "template.zip").write_bytes(b"template")
        self.write_preset()
        output = self.root / "web"
        output.mkdir()
        for name in export_web.REQUIRED_OUTPUTS:
            (output / name).write_bytes(b"old build")
        run.return_value = self.toolchain["engine_version"] + "\n"
        with self.assertRaisesRegex(export_web.ExportError, "index.html"):
            export_web.export(self.root, output, self.toolchain)
        self.assertEqual((output / "index.html").read_bytes(), b"old build")


if __name__ == "__main__":
    unittest.main()
