"""Exercise published pilot checks with controlled artwork and engine regressions."""

from copy import deepcopy
from pathlib import Path
import tempfile
import unittest

from PIL import Image

from animation_factory import add_outer_ink, clean_crown_rim, raster_crown, load_manifest, limit_outer_ink, read_json, register, registered, validate, visible_match, write_json


PROJECT = Path(__file__).resolve().parents[1]
ANIMATION = PROJECT / "animation"
EVIDENCE = PROJECT / "art/review/animation-factory-east-to-south-v1"


class AnimationFactoryTests(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.TemporaryDirectory()
        self.addCleanup(self.folder.cleanup)
        self.output = Path(self.folder.name)
        self.manifest = load_manifest(ANIMATION / "east-to-south-v1.json")
        self.plan = read_json(EVIDENCE / "plan.json")
        write_json(self.output / "plan.json", self.plan)

    def codes(self, manifest):
        return [(item["check"], item["corner"], item["pose_or_frame"])
                for item in validate(manifest, self.output)]

    def test_reordered_exit_catches_the_original_backwards_gaze(self):
        previous = load_manifest(ANIMATION / "east-to-south-previous.json")
        register(previous, self.output)
        self.assertIn(("backward_gaze", 1, 11), self.codes(previous))
        register(self.manifest, self.output)
        self.assertEqual(self.codes(self.manifest), [("backward_gaze", 2, 12)])

    def test_head_jump_palette_and_endpoint_regressions(self):
        register(self.manifest, self.output)
        path = self.output / "registration.json"
        rows = read_json(path)
        rows[2]["landmarks"]["jaw"][1] += 30
        rows[12]["artwork_id"] = "different-drawing"
        write_json(path, rows)

        sprite = self.output / "sprites/corner-01-pose-03.png"
        with Image.open(sprite) as original:
            alpha = original.getchannel("A")
        flooded = Image.new("RGBA", alpha.size, (0, 220, 10))
        flooded.putalpha(alpha)
        flooded.save(sprite)

        codes = self.codes(self.manifest)
        self.assertIn(("head_jump", 1, 3), codes)
        self.assertIn(("palette_step", 1, 3), codes)
        self.assertIn(("authored_handoff", 2, 1), codes)

    def test_native_drift_and_fold_findings_include_capture_evidence(self):
        register(self.manifest, self.output)
        data = read_json(EVIDENCE / "native-index.json")
        data["poses"][1]["actual_socket"][0] += 3
        data["heads"][0]["folded"] = [{"from_pose": 5, "to_pose": 6, "triangle": [1, 2, 3],
                                      "minimum_area": -5}]
        self.output.joinpath("runtime").symlink_to(EVIDENCE / "runtime", target_is_directory=True)
        write_json(self.output / "native-index.json", data)
        findings = validate(self.manifest, self.output)
        for check, expected_pose in [("native_socket", 2), ("folded_inbetween", 6)]:
            event = next(row for row in findings if row["check"] == check)
            self.assertEqual(event["pose_or_frame"], expected_pose)
            self.assertTrue((EVIDENCE / event["evidence"]).is_file())

    def test_socket_comparison_checks_visible_bytes_and_ignores_hidden_rgb(self):
        first = Image.new("RGBA", (8, 8), (255, 0, 0, 0))
        second = Image.new("RGBA", (8, 8), (0, 0, 255, 0))
        first.putpixel((2, 3), (31, 39, 7, 255))
        second.putpixel((4, 3), (31, 39, 7, 255))
        self.assertTrue(visible_match(first, [2, 3], second, [4, 3]))
        self.assertFalse(visible_match(first, [2, 3], second, [3, 3]))
        second.putpixel((4, 3), (32, 39, 7, 255))
        self.assertFalse(visible_match(first, [2, 3], second, [4, 3]))

    def test_held_capture_uses_exact_art_and_does_not_select_west_11(self):
        manifest = load_manifest(ANIMATION / "east-to-south-held-v2.json")
        evidence = PROJECT / "art/review/animation-factory-east-to-south-held-v2"
        register(manifest, self.output)
        self.output.joinpath("runtime").symlink_to(evidence / "runtime", target_is_directory=True)
        native = read_json(evidence / "native-index.json")
        write_json(self.output / "native-index.json", native)
        self.assertEqual(self.codes(manifest), [])
        west_frame = next(row for row in native["frames"] if row["sprite_corner"] == 2)
        west_frame["sprite_index"] = 10
        write_json(self.output / "native-index.json", native)
        self.assertIn(("omitted_cel_played", 2, west_frame["frame"]), self.codes(manifest))

    def test_outer_ink_changes_only_bright_edge_rgb(self):
        image = Image.new("RGBA", (5, 5))
        image.paste((100, 120, 40, 255), (1, 1, 4, 4))
        image.putpixel((1, 1), (7, 10, 0, 255))
        alpha = image.getchannel("A").tobytes()
        self.assertEqual(limit_outer_ink(image, 20), 7)
        self.assertEqual(image.getchannel("A").tobytes(), alpha)
        self.assertEqual(image.getpixel((2, 2)), (100, 120, 40, 255))
        self.assertEqual(image.getpixel((1, 1)), (7, 10, 0, 255))
        self.assertLess(max(image.getpixel((1, 2))[:3]), 25)

    def test_outer_ink_adds_one_pixel_without_repainting_original_art(self):
        image = Image.new("RGBA", (6, 6))
        painted = (108, 148, 32, 255)
        dark = (20, 24, 14, 255)
        image.paste(painted, (2, 2, 4, 4))
        self.assertEqual(add_outer_ink(image, dark[:3]), 8)
        self.assertEqual(image.getbbox(), (1, 1, 5, 5))
        self.assertEqual(image.getpixel((2, 2)), painted)
        self.assertEqual(image.getpixel((2, 1)), dark)
        self.assertEqual(image.getpixel((1, 1)), (0, 0, 0, 0))

    def test_crown_cleanup_preserves_shape_and_face_paint(self):
        image = Image.new("RGBA", (8, 36))
        paint = (110, 140, 28, 255)
        ink = (15, 19, 3, 255)
        image.paste(paint, (2, 3, 6, 32))
        image.paste(ink, (2, 3, 6, 5))
        image.putpixel((3, 24), ink)
        before = image.copy()
        self.assertEqual(clean_crown_rim(image), 8)
        self.assertEqual(image.getpixel((3, 4)), paint)
        self.assertEqual(image.getpixel((3, 24)), ink)
        self.assertEqual(before.getchannel("A").tobytes(), image.getchannel("A").tobytes())
        self.assertEqual(raster_crown(before, (3, 5), silhouette=True),
                         raster_crown(image, (3, 5), silhouette=True))

    def test_register_rejects_clipped_artwork(self):
        raster = deepcopy(self.manifest["turns"][0]["poses"][0]["raster"])
        raster["socket"] = [0, 0]
        with self.assertRaisesRegex(ValueError, "clip"):
            registered(raster, [54, 83], [144, 152])

    def test_v2_registration_records_generated_full_snake_panels(self):
        manifest = deepcopy(self.manifest)
        manifest["schema_version"] = 2
        planned = self.output / "planned.json"
        write_json(planned, manifest)
        self.assertEqual(load_manifest(planned), manifest)
        with self.assertRaisesRegex(ValueError, "full_snake_sources"):
            register(manifest, self.output)

        source = {
            "image": "art/review/sluice-b-bandana-turn-concepts-v17/full-turn.png",
            "prompt": "art/review/sluice-b-bandana-turn-concepts-v17/full-turn-prompt.txt",
        }
        panel = {"source": "turn-sheet", "crop": [9, 10, 496, 493]}
        manifest["full_snake_sources"] = {"turn-sheet": source}
        for turn in manifest["turns"]:
            for pose in turn["poses"]:
                pose["full_snake"] = panel

        first = manifest["turns"][0]["poses"][0]
        first["full_snake"] = {**panel, "crop": [9, 10, 1600, 493]}
        with self.assertRaisesRegex(ValueError, "Crop goes outside east-to-south pose 1"):
            register(manifest, self.output)
        self.assertFalse((self.output / "sprites").exists())

        first["full_snake"] = panel
        register(manifest, self.output)
        result = read_json(self.output / "registration.json")
        self.assertEqual(result[0]["full_snake"], {**panel, **source})
        with Image.open(PROJECT / source["image"]) as sheet, Image.open(
                self.output / "full-snake/corner-01-pose-01.png") as saved:
            self.assertEqual(saved.tobytes(), sheet.crop((9, 10, 505, 503)).convert("RGBA").tobytes())
        self.assertEqual(len(list((self.output / "full-snake").glob("*.png"))), 24)


if __name__ == "__main__":
    unittest.main()
