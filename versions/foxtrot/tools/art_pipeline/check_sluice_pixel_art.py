"""Verify the pixel pitch and registration of Foxtrot's gameplay artwork."""

import json

from PIL import Image, ImageChops, ImageFilter

from prepare_biome_map_doors import FOREST_FRAME_SIZE
from prepare_campaign_scenery import check as check_campaign_scenery
from prepare_campaign_scenery import volcanic_lava_coverage
from prepare_first_bites_forest import check as check_first_bites_forest
from prepare_sluice_biome_mechanisms import HOUSING_COLORS
from prepare_sluice_fitted_housings import HOUSING_SIZE, portal_body
from prepare_sluice_forage_v2 import SHADOW_BANDS
from prepare_sluice_terrain import (GROUND_COLORS, GROUND_SIZE, OUTPUT, PIXEL_SCALE,
                                    RIM_COLORS, RIM_SIZE, ROOT, TERRAIN_SETS, validate)
from prepare_sluice_upright_portals import (
    ART, BASE_JOIN, BASELINE, CRACK_FRAME, CRACK_SIZE, ENERGY_FRAMES, ENERGY_SIZE,
)
from prepare_sluice_vortex_surfaces import LOGICAL_SIZE
from prepare_snow_court_glacier_portals import CEL as GLACIER_CEL, THRESHOLD as GLACIER_THRESHOLD
from prepare_vortex_paint import MOUTH_COUNT, PAINT_COLORS, REGISTRATION, atlas_cel_size, frame_count
from prepare_vortex_riff_arrows import check as check_vortex_riff_arrows
from prepare_vortex_riff_gate import check as check_vortex_riff_gate


def check_size(path, size):
    with Image.open(path) as image:
        if image.size != size:
            raise ValueError(f"{path.name} must be {size[0]} × {size[1]}; found {image.size}")


def check_glacier_portals():
    size = (2 * GLACIER_CEL[0], GLACIER_CEL[1])
    art = OUTPUT / "snow-court-glacier-portals.png"
    mask = OUTPUT / "snow-court-glacier-apertures.png"
    for path in (art, mask):
        check_size(path, size)
    with Image.open(art) as frames, Image.open(mask) as apertures:
        alpha = frames.getchannel("A")
        if ImageChops.subtract(apertures, alpha).getbbox():
            raise ValueError("Glacier aperture animation must stay inside the painted frame.")
        for left in (0, GLACIER_CEL[0]):
            cel = alpha.crop((left, 0, left + GLACIER_CEL[0], GLACIER_CEL[1]))
            bounds = cel.getbbox()
            if not bounds or bounds[0] == 0 or bounds[1] == 0 or bounds[2] == GLACIER_CEL[0] \
                    or bounds[3] == GLACIER_CEL[1]:
                raise ValueError("Glacier portal artwork must retain a transparent cel margin.")
            if cel.getpixel((GLACIER_THRESHOLD[0], GLACIER_THRESHOLD[1] - 2)) != 255:
                raise ValueError("Each glacier portal must reach its registered ground threshold.")


def check_vortex_paint():
    for name, entries in json.loads(REGISTRATION.read_text()).items():
        count = frame_count(entries)
        size = atlas_cel_size(entries) // 2
        native_size = (2 * count * size, 2 * MOUTH_COUNT * size)
        logical_size = (count * size, MOUTH_COUNT * size)
        path = OUTPUT / f"{name}-vortex-paint.png"
        check_size(path, native_size)
        with Image.open(path) as image:
            logical = image.resize(logical_size, Image.Resampling.NEAREST)
            rebuilt = logical.resize(native_size, Image.Resampling.NEAREST)
            if image.mode != "RGBA" or any(high for _, high in ImageChops.difference(image, rebuilt).getextrema()):
                raise ValueError(f"{path.name} must use aligned 2 × 2 terrain pixels")
            for mouth in range(MOUTH_COUNT):
                top = mouth * size
                iris = "iris" in entries[mouth]
                closed_coverage = None
                previous_throat = 0
                for index in range(count):
                    left = index * size
                    cel = logical.crop((left, top, left + size, top + size))
                    if cel.convert("RGB").getcolors(PAINT_COLORS) is None:
                        raise ValueError(f"{path.name} exceeds the paint palette in cel {index}")
                    alpha = cel.getchannel("A")
                    bounds = alpha.getbbox()
                    if not bounds or bounds[0] == 0 or bounds[2] == size:
                        raise ValueError(f"{path.name} has incorrect coverage in cel {index}")
                    center = size // 2
                    core = alpha.crop((center - 4, center - 4, center + 4, center + 4))
                    opacity = core.getextrema()[0]
                    if "sealed" in entries[mouth]:
                        throat = cel.crop((center - 8, center - 8, center + 8, center + 8)).convert("L")
                        dark = sum(throat.histogram()[:22])
                        if opacity != 255 or dark < previous_throat or (index == 0 and dark) \
                                or (index == count - 1 and dark < 100):
                            raise ValueError(f"{path.name} must uncover the amber throat from solid ice")
                        previous_throat = dark
                    elif entries[mouth].get("black_hole"):
                        core_ink = cel.crop((center - 4, center - 4, center + 4, center + 4)).convert("L")
                        if opacity != 255 or core_ink.getextrema()[1] > 20:
                            raise ValueError(f"{path.name} must have a solid dark event horizon")
                    elif iris:
                        if index == 0:
                            closed_coverage = alpha.tobytes()
                        if opacity != 255 or alpha.tobytes() != closed_coverage:
                            raise ValueError(f"{path.name} must keep the iris rim and blade coverage fixed")
                        center_patch = cel.crop((center - 12, center - 12, center + 12, center + 12))
                        throat = sum(center_patch.convert("L").histogram()[:41])
                        if throat < previous_throat or (index == 0 and throat > 4) \
                                or (index == count - 1 and throat < 160):
                            raise ValueError(f"{path.name} must progressively uncover the dark iris throat")
                        previous_throat = throat
                    elif (index == 0 and opacity > 115) or (index == count - 1 and opacity != 255):
                        raise ValueError(f"{path.name} has incorrect throat depth in cel {index}")


def check_biome(name, aperture):
    for layer, size, colors in (("floor", GROUND_SIZE, GROUND_COLORS),
                                ("exterior", GROUND_SIZE, GROUND_COLORS),
                                ("rim", RIM_SIZE, RIM_COLORS)):
        path = OUTPUT / f"{name}-terrain-{layer}.png"
        with Image.open(path) as image:
            validate(image, size, colors, path.name)

    housing = OUTPUT / f"{name}-portal-housing-v2.png"
    check_size(housing, HOUSING_SIZE)
    with Image.open(housing) as image:
        alpha = image.getchannel("A").getcolors() if image.mode == "RGBA" else []
        if {value for _, value in alpha} != {0, 255}:
            raise ValueError(f"{housing.name} needs opaque paint and a hard transparent cutout")
        if image.getcolors(HOUSING_COLORS + 1) is None:
            raise ValueError(f"{housing.name} exceeds the {HOUSING_COLORS}-color housing palette")
        frame = image.getchannel("A")
        inner = aperture.filter(ImageFilter.MinFilter(13))
        core_edge = ImageChops.subtract(aperture, aperture.filter(ImageFilter.MinFilter(3)))
        if ImageChops.multiply(frame, inner).getbbox():
            raise ValueError(f"{housing.name} must leave the portal core open")
        edge_contact = ImageChops.multiply(frame, core_edge).histogram()[255]
        if edge_contact < core_edge.histogram()[255] * 0.85:
            raise ValueError(f"{housing.name} must meet the rim around the portal")

    surface = OUTPUT / f"{name}-vortex-surface.png"
    size = (LOGICAL_SIZE * PIXEL_SCALE,) * 2
    check_size(surface, size)
    with Image.open(surface) as image:
        logical = image.resize((LOGICAL_SIZE, LOGICAL_SIZE), Image.Resampling.NEAREST)
        native = logical.resize(size, Image.Resampling.NEAREST)
        if image.mode != "RGBA" or any(high for _, high in ImageChops.difference(image, native).getextrema()):
            raise ValueError(f"{surface.name} must use aligned 2 × 2 terrain pixels")
        if logical.convert("RGB").getcolors(32) is None:
            raise ValueError(f"{surface.name} exceeds the 32-color vortex paint palette")

    frame_size = FOREST_FRAME_SIZE if name == "forest" else (186, 142)
    for layers, size in ((("exit", "exit-shadow", "exit-glow"), frame_size),
                         (("locked", "keyless", "open"), (136, 144)),
                         (("shutter", "keyless-shutter"), (1088, 288))):
        for layer in layers:
            check_size(OUTPUT / f"{name}-{layer}.png", size)

    arrow = OUTPUT / f"{name}-exit-arrow.png"
    check_size(arrow, (48, 48))
    with Image.open(arrow) as image:
        native = image.resize((24, 24), Image.Resampling.NEAREST).resize(
            image.size, Image.Resampling.NEAREST)
        alpha = image.getchannel("A").getcolors(256) if image.mode == "RGBA" else []
        if {value for _, value in alpha} != {0, 255} \
                or ImageChops.difference(image, native).getbbox(alpha_only=False):
            raise ValueError(f"{arrow.name} must use opaque paint on a 2 × 2 pixel grid")


def check_head_layers(art):
    heads = art / "heads"
    cardinal_and_diagonal = {
        "down": (144, 152), "down-left": (144, 152), "down-right": (145, 152),
        "left": (144, 152), "right": (145, 152),
        "up": (90, 101), "up-left": (94, 95), "up-right": (88, 104),
    }
    turns = {f"{turn}-{phase}": (160, 152)
             for turn in ("left-down", "left-up", "right-down", "right-up")
             for phase in ("early", "late")}
    for pose, size in (cardinal_and_diagonal | turns).items():
        check_size(heads / f"{pose}-skin.png", size)
        check_size(heads / "bandana" / f"{pose}-cloth.png", size)
        check_size(heads / "bandana" / f"{pose}-dye.png", size)


def check_portal_energy():
    for frame in ENERGY_FRAMES:
        path = ART / "native" / frame
        check_size(path, ENERGY_SIZE)
        with Image.open(path) as image:
            if image.mode != "RGBA" or not image.getbbox():
                raise ValueError(f"{frame} must have visible paint on a transparent canvas")
            if frame not in ENERGY_FRAMES[:2]:
                continue
            mask = image.getchannel("A").point(lambda alpha: 255 if alpha >= 128 else 0)
            for y in range(BASE_JOIN, BASELINE):
                pixels = mask.crop((0, y, ENERGY_SIZE[0], y + 1))
                bounds = pixels.getbbox()
                if bounds is None or pixels.crop(bounds).getextrema() != (255, 255):
                    raise ValueError(f"{frame} must have a continuous base at row {y}")
            if mask.getbbox()[3] != BASELINE:
                raise ValueError(f"{frame} must meet the portal ground contact")
    check_size(ART / "native" / CRACK_FRAME, CRACK_SIZE)


def check_forage_shadows(art):
    for name in ("sluice-forage-v2-shadows.png", "sluice-forage-entrance-shadows.png",
                 "forage/sluice-forage-shadows.png", "forage/sluice-forage-entrance-shadows.png"):
        with Image.open(art / name) as image:
            alpha = image.getchannel("A")
            logical = alpha.resize((alpha.width // 2, alpha.height // 2), Image.Resampling.NEAREST)
            restored = logical.resize(alpha.size, Image.Resampling.NEAREST)
            if ImageChops.difference(alpha, restored).getbbox():
                raise ValueError(f"{name} must use aligned 2 × 2 shadow pixels")
            if {value for _, value in alpha.getcolors()} != {0, *SHADOW_BANDS}:
                raise ValueError(f"{name} must use the three shadow opacity bands")


def check_threefold_gate():
    ground_path = OUTPUT / "sluice_threefold_gate-ground.png"
    plates_path = OUTPUT / "sluice_threefold_gate-plates.png"
    check_size(ground_path, (1536, 1024))
    check_size(plates_path, (176, 228))
    with Image.open(ground_path) as ground, Image.open(plates_path) as plates:
        for image in (ground, plates):
            logical = image.resize((image.width // 2, image.height // 2), Image.Resampling.NEAREST)
            if ImageChops.difference(image.convert("RGB"), logical.resize(
                    image.size, Image.Resampling.NEAREST).convert("RGB")).getbbox():
                raise ValueError(f"{image.filename} must use aligned 2 × 2 native pixel blocks")
        for row, (x, y) in enumerate(((3, 3), (11, 4), (7, 8))):
            top = row * 76
            raised = plates.crop((0, top, 88, top + 76)).convert("RGB")
            pressed = plates.crop((88, top, 176, top + 76)).convert("RGB")
            left, ground_top = 304 + x * 62 - 14, 140 + y * 62 - 8
            ground_patch = ground.crop((left, ground_top, left + 88, ground_top + 76))
            if ImageChops.difference(raised, ground_patch).getbbox():
                raise ValueError("Threefold Gate's plate collars must match the surrounding painting")
            changes = ImageChops.difference(raised, pressed).getbbox()
            if not changes or changes[0] < 14 or changes[1] < 14 or changes[2] > 74 or changes[3] > 68:
                raise ValueError("Threefold Gate's pressed state must stay inside the plate collar")


def main():
    biomes = [name for terrain_set in TERRAIN_SETS.values() for name in terrain_set]
    aperture = portal_body()
    for name in biomes:
        check_biome(name, aperture)
    check_vortex_paint()
    check_first_bites_forest()
    check_campaign_scenery()
    check_threefold_gate()
    check_vortex_riff_arrows()
    check_vortex_riff_gate()
    with Image.open(OUTPUT / "volcanic-painted-edge-ground.png") as ground:
        coverage = volcanic_lava_coverage()
        if ground.mode != "RGBA" or ground.size != coverage.size \
                or ImageChops.difference(ground.getchannel("A"), coverage).getbbox():
            raise ValueError("Volcanic ground alpha must match its full-map liquid coverage.")
    check_portal_energy()
    check_glacier_portals()

    art = OUTPUT.parent
    check_head_layers(art)
    sizes = {
        "board-repeat.png": (868, 868),
        "portal-pools/galaxy-blue.png": (100, 100),
        "portal-pools/galaxy-orange.png": (100, 100),
        "body/source-back-paint.png": (368, 32),
        "body/source-cream-paint.png": (368, 5),
        "key-exit-v2/door-monument.png": (186, 142),
        "key-exit-v2/door-opening.png": (1088, 288),
        "key-exit-v2/door-keyless-opening.png": (1088, 288),
        "key-exit-v2/door-paving.png": (186, 124),
        "sluice-forage-v2.png": (384, 576),
        "sluice-forage-v2-shadows.png": (384, 576),
        "sluice-forage-entrances.png": (1536, 1440),
        "sluice-forage-entrance-shadows.png": (768, 1440),
        "forage/sluice-forage-idle.png": (384, 1248),
        "forage/sluice-forage-shadows.png": (384, 1248),
        "forage/sluice-forage-entrances.png": (1536, 4032),
        "forage/sluice-forage-entrance-shadows.png": (768, 4032),
        "forage/sluice-forage-reactions.png": (1536, 4032),
        "forage/sluice-forage-splashes.png": (64, 672),
    }
    for frame, size in sizes.items():
        check_size(art / frame, size)
    check_forage_shadows(art)

    settings = (ROOT / "project.godot").read_text().splitlines()
    for setting in ('window/stretch/mode="viewport"', 'window/stretch/scale_mode="integer"',
                    "textures/canvas_textures/default_texture_filter=0"):
        if setting not in settings:
            raise ValueError(f"project.godot must retain {setting}")
    print(f"Verified Foxtrot terrain, doors, vortexes and housings for {len(biomes)} biomes, plus shared sprites.")


if __name__ == "__main__":
    main()
