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
    def test_first_bites_preview_only_wraps_the_original_board(self):
        scene = (bake.PROJECT / bake.FIRST_BITES_PREVIEW).read_text()
        maps = {"first-bites": "game/sluice/play/sluice_first_bites.tscn"}
        bake.validate_preview(scene, maps)
        for changed in (
            scene.replace("sluice_first_bites.tscn", "sluice_key_level.tscn"),
            scene.replace('[node name="Greybox"', 'fruit_growth = 4\n[node name="Greybox"'),
            scene + '\n[node name="Floor" parent="Game"]\nvisible = false',
            scene + '\n[node name="Extra" parent="." instance=ExtResource("1")]',
        ):
            with self.subTest(scene=changed), self.assertRaisesRegex(ValueError, "override"):
                bake.validate_preview(changed, maps)

    def test_channel_must_be_enabled_in_the_floor_material(self):
        _, layout = bake.read_layout("portal-crossing")
        scene_path = bake.PROJECT / "game/sluice/play/sluice_portal_crossing.tscn"
        original = scene_path.read_text()
        bake.validate_map_bindings("portal-crossing", original, "channel" in layout["landmarks"])
        for old, new in (
            ("has_floor_channel = true", "has_floor_channel = false"),
            ('material = SubResource("ShaderMaterial_forest")', 'material = SubResource("Unused")'),
        ):
            with self.subTest(old=old), self.assertRaisesRegex(ValueError, "portal-crossing.*Floor"):
                bake.validate_map_bindings("portal-crossing", original.replace(old, new), True)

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
            (root / "kit.json").write_text('{"maps":{"a":"game/a.tscn","b":"game/b.tscn"}}')
            existing = root / "a-populated.webp"
            existing.write_bytes(b"untouched")
            with mock.patch.object(bake, "SOURCE", root), \
                    mock.patch.object(bake, "LIBRARY", root), \
                    mock.patch.object(sys, "argv", ["prepare_forest_kit.py", "--all"]), \
                    mock.patch.object(bake, "build", side_effect=[image, ValueError("bad map")]), \
                    mock.patch.object(bake, "scenery_scene", return_value=("scene", {})), \
                    mock.patch.object(bake, "publish") as publish, \
                    contextlib.redirect_stderr(StringIO()) as stderr:
                with self.assertRaises(SystemExit) as exit:
                    bake.main()
            self.assertEqual(exit.exception.code, 1)
            self.assertIn("bad map", stderr.getvalue())
            publish.assert_not_called()
            self.assertEqual(existing.read_bytes(), b"untouched")

    def test_dependency_scan_rejects_unregistered_consumers_of_the_staged_kit(self):
        kit_path = bake.LIBRARY_PATH
        maps = {"first-bites": "game/first.tscn", "portal-crossing": "game/portal.tscn"}
        with tempfile.TemporaryDirectory() as directory:
            project = Path(directory)
            library = project / kit_path
            library.mkdir(parents=True)
            (project / "debug").mkdir()
            (library / "floor.png.import").write_text('uid="uid://sharedfloor"')
            outputs = {
                library / "floor.png": b"staged floor",
                library / "fern.png": b"staged fern",
                library / "first-bites.tscn": f'path="res://{kit_path}/fern.png"'.encode(),
                library / "portal-crossing.tscn": b"",
            }
            for name, scene in maps.items():
                (project / scene).write_text(
                    f'[ext_resource type="PackedScene" path="res://{kit_path}/{name}.tscn" id="kit"]\n'
                    f'[ext_resource type="Texture2D" path="res://{kit_path}/floor.png" id="floor"]\n'
                    '[node name="BoardScene" type="Control"]\n'
                    'repeatable_floor = ExtResource("floor")\n'
                    '[node name="ForestScenery" parent="Board" index="0" instance=ExtResource("kit")]\n')
            bake.validate_consumers(outputs, maps, project)
            extra = project / "debug" / "other.tscn"
            for reference in (f"res://{kit_path}/fern.png", "uid://sharedfloor", "res://game/first.tscn"):
                with self.subTest(reference=reference):
                    extra.write_text(f'path="{reference}"')
                    with self.assertRaisesRegex(ValueError, "Unregistered Forest kit consumer debug/other.tscn"):
                        bake.validate_consumers(outputs, maps, project)
            extra.unlink()
            first_scene = project / maps["first-bites"]
            original = first_scene.read_text()
            first_scene.write_text(original.replace('repeatable_floor = ExtResource("floor")\n', ''))
            with self.assertRaisesRegex(ValueError, "first-bites.*repeatable_floor"):
                bake.validate_consumers(outputs, maps, project)
            first_scene.write_text(original)
            # Disk contents cannot satisfy a dependency missing from the staged build.
            (library / "fern.png").write_bytes(b"stale fern")
            del outputs[library / "fern.png"]
            with self.assertRaisesRegex(ValueError, "references missing staged Forest outputs.*fern.png"):
                bake.validate_consumers(outputs, maps, project)
            self.assertEqual((library / "fern.png").read_bytes(), b"stale fern")

    def test_publish_is_skipped_when_a_consumer_cannot_be_validated(self):
        with mock.patch.object(sys, "argv", ["prepare_forest_kit.py", "--all"]), \
                mock.patch.object(bake, "validated_outputs", side_effect=ValueError("unregistered consumer")), \
                mock.patch.object(bake, "publish") as publish, \
                contextlib.redirect_stderr(StringIO()) as stderr:
            with self.assertRaises(SystemExit) as exit:
                bake.main()
        self.assertEqual(exit.exception.code, 1)
        self.assertIn("unregistered consumer", stderr.getvalue())
        publish.assert_not_called()

    def test_missing_layout_fails_before_render(self):
        with tempfile.TemporaryDirectory() as directory, mock.patch.object(bake, "SOURCE", Path(directory)):
            with self.assertRaisesRegex(ValueError, "missing layouts:.*portal-crossing"):
                bake.campaign_maps({"maps": {"portal-crossing": "game/portal.tscn"}})

    def test_map_anchors_require_whole_cells_and_stay_on_the_board(self):
        kit = {"cell_pitch": bake.PITCH}
        layout = {"board": [15, 7], "margin": [255, 260], "start": [2, 3], "exit": [11, -1]}
        bake.validate_layout("portal-crossing", kit, layout)
        with self.assertRaisesRegex(ValueError, "vortices.*outside"):
            bake.validate_layout("portal-crossing", kit, dict(layout, vortices=[[4, 3], [15, 3]]))
        with self.assertRaisesRegex(ValueError, "key.*integer coordinates"):
            bake.validate_layout("portal-crossing", kit, dict(layout, key=[11, 3.5]))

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
