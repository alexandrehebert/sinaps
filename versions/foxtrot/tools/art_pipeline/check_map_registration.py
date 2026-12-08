"""Check that the shipped Foxtrot map layers agree with their uniform bakes."""

import hashlib
import json
from pathlib import Path
from tempfile import TemporaryDirectory

from PIL import Image, ImageChops

from map_registration import place_painting
from prepare_biome_campaign import MARGIN, PLAY, SOURCE as EXPANSION, UNIFORM, foreground_layer, registered_world
from prepare_campaign_scenery import SOURCE as SCENERY, render_ground as render_scenery
from prepare_first_bites_expanded import SOURCE as FOREST, render_ground as render_forest
from prepare_first_bites_foliage import FOLIAGE_SCENE, foliage_atlases, foliage_scene, ground_with_depth
from prepare_forest_exterior import MAPS as FOREST_EXTERIORS, join_painting
from prepare_forest_campaign import MAPS as FOREST_MAPS, SOURCES as FOREST_CAMPAIGN, compose_populated, ground_for, plate_atlas
from prepare_forest_kit import LIBRARY, SOURCE as FOREST_KIT, build as build_forest_kit, floor_tile, landmarks, read_layout, scenery_scene
from prepare_painted_forest_campaign import bake as bake_painted_forest
from prepare_playable_boundary_paint import CAMPAIGN, RUNTIME, render_campaign, render_courts
from prepare_urban_drainworks import SOURCE as DRAINWORKS, portal_drain_art

FOREST_SCENES = {
    "first-bites": "sluice_first_bites",
    "the-key": "sluice_key_level",
    "portal-crossing": "sluice_portal_crossing",
    "vortex-riff": "sluice_vortex_pass",
    "threefold-gate": "sluice_threefold_gate_forest",
}


def check_pixels(path, expected):
    with Image.open(path) as baked:
        if baked.size != expected.size or ImageChops.difference(
                baked.convert("RGBA"), expected.convert("RGBA")).getbbox(alpha_only=False):
            raise ValueError(f"{path.name} differs from its uniform map bake")


def check_placement():
    # A non-square canvas must still render a square landmark as a square.
    source = Image.new("L", (24, 16))
    source.paste(255, (4, 4, 12, 12))
    placed = place_painting(source, (70, 50), 2, (6, 8))
    bounds = placed.point(lambda value: 255 if value >= 128 else 0).getbbox()
    if bounds != (14, 16, 30, 32):
        raise ValueError("Map registration must use one scale and preserve the pixel anchor")


def check_landmark_scale():
    art = RUNTIME.parent
    with Image.open(art / "heads/right-skin.png") as head:
        x1, _, x2, _ = head.getchannel("A").getbbox()
        head_width = x2 - x1
    with Image.open(art / "forage/sluice-forage-idle.png") as atlas:
        x1, _, x2, _ = atlas.crop((96, 0, 192, 96)).getchannel("A").getbbox()
        food_width = x2 - x1
    ranges = {
        "sidewalk": (1.5 * food_width, 3.5 * food_width),
        "fitting": (1.5 * food_width, 3.5 * food_width),
        "drain": (0.75 * head_width, 1.35 * head_width),
    }

    urban = DRAINWORKS / "scale-measurements.json"
    check_scale_manifest(urban, ranges)
    for manifest in sorted(DRAINWORKS.parent.glob("**/scale-measurements.json")):
        if manifest != urban:
            check_scale_manifest(manifest, ranges)


def check_scale_manifest(manifest, ranges):
    measurements = json.loads(manifest.read_text())
    if not measurements:
        raise ValueError(f"{manifest.name} must record at least one full-map painting")
    for entry in measurements:
        if len(entry["landmarks"]) < 2:
            raise ValueError(f"{entry['painting']} needs at least two scale landmarks")
        with Image.open(manifest.parent / entry["painting"]) as painting:
            digest = hashlib.sha256(painting.convert("RGB").tobytes()).hexdigest()
            if digest != entry["reviewed_rgb_sha256"]:
                raise ValueError(f"Review the scale of the revised {entry['painting']} and update its measurements")
            scale = min(target / source for target, source in zip(entry["native_size"], painting.size))
            for landmark in entry["landmarks"]:
                left, top, right, bottom = landmark["bounds"]
                if not (0 <= left < right <= painting.width and 0 <= top < bottom <= painting.height):
                    raise ValueError(f"{landmark['name']} is outside {entry['painting']}")
                width = (right - left) * scale
                low, high = ranges[landmark["reference"]]
                if not low <= width <= high:
                    raise ValueError(f"{entry['painting']} {landmark['name']} is {width:.0f}px at map scale; "
                                     f"expected {low:.0f}–{high:.0f}px beside Charlie and forage")


def check_forest_channel_origin(name, layout, scene_text):
    channel = landmarks(layout).get("channel")
    if channel:
        origin = f"shader_parameter/ground_painting_origin = Vector2{channel[1]}"
        if origin not in scene_text:
            raise ValueError(f"{name} floor channel origin differs from its cropped artwork: {channel[1]}")


def check():
    check_placement()
    check_landmark_scale()
    with Image.open(RUNTIME / "forest-terrain-floor.png") as floor:
        for name, (origin, fringe) in FOREST_EXTERIORS.items():
            with Image.open(RUNTIME / f"{name}.png") as painting:
                check_pixels(RUNTIME / f"{name}-joined.png", join_painting(painting, floor, origin, fringe))
    kit, _ = read_layout("first-bites")
    check_pixels(LIBRARY / "floor.png", floor_tile(kit))
    for name, scene_name in FOREST_SCENES.items():
        check_pixels(FOREST_KIT / f"{name}-populated.webp", build_forest_kit(name))
        scene, pieces = scenery_scene(name)
        if (LIBRARY / f"{name}.tscn").read_text() != scene:
            raise ValueError(f"{name} runtime scenery differs from its populated layout")
        for piece, sprite in pieces.items():
            check_pixels(LIBRARY / f"{piece}.png", sprite)
        _, layout = read_layout(name)
        check_forest_channel_origin(name, layout, (PLAY / f"{scene_name}.tscn").read_text())
    placements = json.loads((UNIFORM / "placement.json").read_text())
    for layout in json.loads((EXPANSION / "layouts.json").read_text()):
        if layout.get("wide_painting"):
            continue
        scene = layout["scene"]
        name = scene.removeprefix("sluice_")
        populated, ground, (frames, _), _ = registered_world(layout, name, placements[name])
        directory = DRAINWORKS if name == "switchyard" else UNIFORM
        check_pixels(directory / f"{name}-populated.webp", populated)
        check_pixels(RUNTIME / f"{scene}-ground.png", ground.convert("RGB"))
        if "foreground" in layout:
            depth = layout.get("depth_scenery")
            cover, (left, top) = foreground_layer(layout["foreground"], ground,
                                                 exclude=depth["contour"] if depth else None)
            check_pixels(RUNTIME / f"{scene}-foreground.png", cover)
            scene_text = (PLAY / f"{scene}.tscn").read_text()
            node = ('[node name="ForegroundScenery" type="Sprite2D" parent="Board"]\n'
                    f'z_index = 1\nposition = Vector2({left - MARGIN}, {top - MARGIN})\n'
                    'texture = ExtResource("8")\ncentered = false')
            resource = f'path="res://game/sluice/art/biomes/{scene}-foreground.png" id="8"'
            if resource not in scene_text or node not in scene_text:
                raise ValueError(f"{scene} foreground must use its baked texture and board position above the actors")
            if depth:
                cover, (left, top) = foreground_layer(layout["foreground"], ground, contour=depth["contour"])
                check_pixels(RUNTIME / f"{scene}-depth-scenery.png", cover)
                node = ('[node name="DepthScenery" type="Sprite2D" parent="Board"]\n'
                        f'position = Vector2({left - MARGIN}, {top - MARGIN})\n'
                        'texture = ExtResource("9")\ncentered = false\n'
                        f'metadata/ground_y = {depth["ground_y"]}')
                resource = f'path="res://game/sluice/art/biomes/{scene}-depth-scenery.png" id="9"'
                if resource not in scene_text or node not in scene_text:
                    raise ValueError(f"{scene} depth scenery differs from its map registration")
        width, height = frames[0].size
        with Image.open(RUNTIME / f"{scene}-shutter.png") as atlas:
            if atlas.size != (width * len(frames), height):
                raise ValueError(f"{scene} has the wrong shutter frame size")
            for index, frame in enumerate(frames):
                baked = atlas.crop((index * width, 0, (index + 1) * width, height))
                if ImageChops.difference(baked, frame).getbbox(alpha_only=False):
                    raise ValueError(f"{scene} shutter frame {index} differs from its full-map painting")

    for filename, image in portal_drain_art().items():
        check_pixels(RUNTIME / filename, image)

    with Image.open(SCENERY / "snow.png") as snow:
        check_pixels(RUNTIME / "snow-campaign-ground.png", render_scenery("snow", snow.convert("RGB")).convert("RGB"))
    with Image.open(FOREST / "generated.png") as forest:
        ground, _ = render_forest(forest.convert("RGB"))
        ground = ground_with_depth(ground)
        check_pixels(RUNTIME / "forest-expanded-ground.png", ground)
        for filename, atlas in foliage_atlases(ground).items():
            check_pixels(RUNTIME / filename, atlas)
        if FOLIAGE_SCENE.read_text() != foliage_scene():
            raise ValueError("First Bites foliage sprite positions differ from the foliage bake")

    for name in CAMPAIGN:
        filename, image = render_campaign(name, CAMPAIGN[name])
        check_pixels(RUNTIME / filename, image)
    for filename, image in render_courts():
        check_pixels(RUNTIME / filename, image)

    plates = plate_atlas()
    check_pixels(RUNTIME / "forest-threefold-gate-plates.png", plates)
    for phase, (name, layout) in enumerate(FOREST_MAPS.items()):
        ground = ground_for(layout, phase)
        check_pixels(FOREST_CAMPAIGN / f"{name}.webp", compose_populated(ground, layout, plates))
        check_pixels(RUNTIME / f"forest-{name}-ground.png", ground)
    with TemporaryDirectory() as output:
        bake_painted_forest(Path(output), report=False)
        for raster in Path(output).iterdir():
            with Image.open(raster) as expected:
                check_pixels(RUNTIME / raster.name, expected)


if __name__ == "__main__":
    check()
    print("Verified uniform Foxtrot map bakes and their runtime layers.")
