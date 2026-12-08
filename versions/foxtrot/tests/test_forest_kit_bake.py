import contextlib
from io import StringIO
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools/art_pipeline"))
import prepare_forest_kit as bake


class ForestKitBakeTests(unittest.TestCase):
    def test_single_map_is_rejected_before_render_or_write(self):
        with mock.patch.object(sys, "argv", ["prepare_forest_kit.py", "portal-crossing"]), \
                mock.patch.object(bake, "render_all") as render, \
                contextlib.redirect_stderr(StringIO()) as stderr:
            with self.assertRaises(SystemExit) as exit:
                bake.main()
        self.assertEqual(exit.exception.code, 2)
        self.assertIn("use --all", stderr.getvalue())
        render.assert_not_called()

    def test_all_maps_render_before_publish_with_shared_outputs(self):
        image = Image.new("RGBA", (2, 2), "green")
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            source, library = root / "source", root / "library"
            source.mkdir()
            library.mkdir()
            names = ["first-bites", "portal-crossing"]
            with mock.patch.object(bake, "SOURCE", source), \
                    mock.patch.object(bake, "LIBRARY", library), \
                    mock.patch.object(bake, "build", return_value=image) as build, \
                    mock.patch.object(bake, "scenery_scene",
                                      side_effect=lambda name: (name, {"fern": image})), \
                    mock.patch.object(bake, "read_layout", return_value=({}, {})), \
                    mock.patch.object(bake, "floor_tile", return_value=image):
                outputs = bake.render_all(names)
                self.assertEqual(build.call_args_list, [mock.call(name) for name in names])
                self.assertFalse(any(source.iterdir()))
                self.assertFalse(any(library.iterdir()))
                bake.publish(outputs)
            self.assertTrue((library / "fern.png").exists())
            self.assertTrue((library / "floor.png").exists())
            for name in names:
                self.assertTrue((source / f"{name}-populated.webp").exists())
                self.assertEqual((library / f"{name}.tscn").read_text(), name)

    def test_conflicting_shared_resource_fails_without_writes(self):
        image = Image.new("RGBA", (2, 2), "green")
        different = Image.new("RGBA", (2, 2), "red")
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            with mock.patch.object(bake, "SOURCE", root), \
                    mock.patch.object(bake, "LIBRARY", root), \
                    mock.patch.object(bake, "build", return_value=image), \
                    mock.patch.object(bake, "scenery_scene",
                                      side_effect=[("a", {"fern": image}),
                                                   ("b", {"fern": different})]):
                with self.assertRaisesRegex(ValueError, "conflicting shared output"):
                    bake.render_all(["a", "b"])
            self.assertFalse(any(root.iterdir()))

    def test_failed_later_map_does_not_publish_earlier_outputs(self):
        image = Image.new("RGBA", (2, 2), "green")
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "a.json").write_text("{}")
            (root / "b.json").write_text("{}")
            existing = root / "a-populated.webp"
            existing.write_bytes(b"untouched")
            with mock.patch.object(bake, "SOURCE", root), \
                    mock.patch.object(bake, "LIBRARY", root), \
                    mock.patch.object(sys, "argv", ["prepare_forest_kit.py", "--all"]), \
                    mock.patch.object(bake, "build", side_effect=[image, ValueError("bad map")]), \
                    mock.patch.object(bake, "scenery_scene", return_value=("scene", {})), \
                    mock.patch.object(bake, "publish") as publish:
                with self.assertRaisesRegex(ValueError, "bad map"):
                    bake.main()
            publish.assert_not_called()
            self.assertEqual(existing.read_bytes(), b"untouched")

    def test_failed_publication_restores_old_and_removes_new_outputs(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            old, new, last = root / "old", root / "new", root / "last"
            old.write_bytes(b"original")
            real_replace = bake.os.replace
            calls = 0

            def replace(source, destination):
                nonlocal calls
                calls += 1
                if calls == 3:
                    raise OSError("simulated publication failure")
                real_replace(source, destination)

            with mock.patch.object(bake.os, "replace", side_effect=replace):
                with self.assertRaisesRegex(OSError, "simulated publication failure"):
                    bake.publish({old: b"changed", new: b"new", last: b"last"})
            self.assertEqual(old.read_bytes(), b"original")
            self.assertFalse(new.exists())
            self.assertFalse(last.exists())
            self.assertEqual(list(root.iterdir()), [old])

    def test_failed_rollback_retains_original_for_recovery(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            old, last = root / "old", root / "last"
            old.write_bytes(b"original")
            real_replace = bake.os.replace
            calls = 0

            def replace(source, destination):
                nonlocal calls
                calls += 1
                if calls >= 2:
                    raise OSError("simulated failure")
                real_replace(source, destination)

            with mock.patch.object(bake.os, "replace", side_effect=replace):
                with self.assertRaisesRegex(RuntimeError, "rollback also failed") as error:
                    bake.publish({old: b"changed", last: b"last"})
            backup = next(root.glob(".forest-bake-*/*.old"))
            self.assertEqual(backup.read_bytes(), b"original")
            self.assertIn(str(backup), str(error.exception))


if __name__ == "__main__":
    unittest.main()
