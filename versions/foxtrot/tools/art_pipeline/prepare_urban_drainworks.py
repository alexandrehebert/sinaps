"""Register the populated Urban paintings and extract their moving drain shutters."""

import argparse

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from map_registration import cover_painting, place_painting, shutter_frames
from prepare_sluice_terrain import OUTPUT, ROOT

SOURCE = ROOT / "art/source/full-maps/urban-drainworks"
SWITCHYARD_SIZE = (1218, 970)
COURT_SIZE = (1468, 1344)
SWITCHYARD_SILL = (361, 198)
COURT_SILL = (734, 261)
# The boxes are painted curb footprints, excluding raised pipes and shadows above them.
ISLANDS = (
    ((303, 298, 684, 533), (330, 330, 578, 454)),
    ((776, 303, 1182, 527), (702, 330, 888, 454)),
    ((286, 568, 678, 781), (330, 516, 516, 640)),
    ((773, 568, 1179, 784), (640, 516, 888, 640)),
)
# Crops within the four generated islands. Preserve the actual size of each pipe.
MACHINERY = (
    ((343, 304, 620, 480), (350, 313)),
    ((821, 305, 1015, 474), (710, 313)),
    ((415, 598, 601, 751), (342, 505)),
    ((828, 580, 1051, 752), (666, 500)),
)


def source_image(name):
    with Image.open(SOURCE / f"{name}.png") as image:
        return image.convert("RGB")


def pixel_clusters(image):
    small = tuple(span // 2 for span in image.size)
    return image.resize(small, Image.Resampling.BOX).resize(image.size, Image.Resampling.NEAREST)


def composite_patch(image, source, bounds, feather=8):
    left, top, right, bottom = bounds
    patch = source.crop(bounds)
    mask = Image.new("L", patch.size)
    ImageDraw.Draw(mask).rectangle((feather, feather, right - left - feather - 1,
                                    bottom - top - feather - 1), fill=255)
    image.paste(patch, (left, top), mask.filter(ImageFilter.GaussianBlur(feather / 3)))


def registered_gate(image, size, sill, painted_sill):
    scale = min(target / span for target, span in zip(size, image.size))
    source_offset = tuple((target - span * scale) / 2 for target, span in zip(size, image.size))
    offset = tuple(target - point * scale for target, point in zip(sill, painted_sill))
    return scale, source_offset, offset


def projected(point, scale, offset):
    return tuple(round(pixel * scale + start) for pixel, start in zip(point, offset))


def replace_islands(ground, populated, paving, scale, offset):
    for (old, footprint), (body, anchor) in zip(ISLANDS, MACHINERY, strict=True):
        left, top = projected(old[:2], scale, offset)
        right, bottom = projected(old[2:], scale, offset)
        composite_patch(ground, paving, (left - 9, max(top - 9, 254), right + 9, bottom + 9), 9)

        x1, y1, x2, y2 = footprint
        brush = ImageDraw.Draw(ground)
        brush.rounded_rectangle((x1 - 3, y1 + 3, x2 + 4, y2 + 5), radius=12, fill="#493b37")
        brush.rounded_rectangle((x1, y1, x2, y2), radius=12, fill="#9a7b5b", outline="#665143", width=3)
        brush.rounded_rectangle((x1 + 8, y1 + 6, x2 - 8, y2 - 10), radius=7,
                                fill="#453e39", outline="#69564a", width=2)
        for seam in range(x1 + 24, x2 - 16, 32):
            brush.line((seam, y2 - 9, seam - 1, y2 - 2), fill="#665143", width=2)
        src_left, src_top = projected(body[:2], scale, offset)
        src_right, src_bottom = projected(body[2:], scale, offset)
        detail = populated.crop((src_left, src_top, src_right, src_bottom))
        x, y = anchor
        keep = (max(0, x1 + 6 - x), 0, min(detail.width, x2 - 6 - x),
                min(detail.height, y2 - 9 - y))
        detail = detail.crop(keep)
        mask = Image.new("L", detail.size)
        ImageDraw.Draw(mask).rounded_rectangle((3, 2, detail.width - 4, detail.height - 2),
                                              radius=8, fill=255)
        ground.paste(detail, (x + keep[0], y), mask.filter(ImageFilter.GaussianBlur(2)))


def switchyard_art(layout):
    # Curb footprints must sit on blocked tiles. A layout edit needs an
    # updated painting instead of letting equipment drift into the route.
    for _, (left, top, right, bottom) in ISLANDS:
        x1, y1, x2, y2 = ((coordinate - 144) // 62 for coordinate in (left, top, right, bottom))
        if any(layout["rows"][y][x] != "#" for y in range(y1, y2) for x in range(x1, x2)):
            raise ValueError("Switchyard's painted machinery must stay inside its collision islands")
    original = source_image("switchyard-populated")
    backing = source_image("switchyard-backing")
    paving = cover_painting(source_image("switchyard-paving"), SWITCHYARD_SIZE)
    scale, offset, gate_offset = registered_gate(original, SWITCHYARD_SIZE, SWITCHYARD_SILL, (402, 214))
    populated = cover_painting(original, SWITCHYARD_SIZE)
    ground = cover_painting(backing, SWITCHYARD_SIZE)
    replace_islands(ground, populated, paving, scale, offset)

    # Move the drain assembly together. Only its outer wall courses blend into the painting.
    gate = place_painting(original, SWITCHYARD_SIZE, scale, gate_offset)
    opening = place_painting(backing, SWITCHYARD_SIZE, scale, gate_offset)
    gate_bounds = (266, 35, 460, 232)
    composite_patch(ground, gate, gate_bounds, 15)
    ground = pixel_clusters(ground)
    panel = {
        "crop": (318, 112, 402, 200),
        "aperture": [(322, 119), (324, 111), (397, 111), (400, 118), (400, 184), (322, 184)],
    }
    frames = shutter_frames(ground.convert("RGBA"), panel, pixel_pitch=2)
    left, top, _, _ = panel["crop"]
    ground.paste(pixel_clusters(opening).crop(panel["crop"]), (left, top), frames[0].getchannel("A"))

    keyhole = projected((403, 163), scale, gate_offset)
    keyhole_offset = tuple(value - anchor for value, anchor in zip(keyhole, SWITCHYARD_SILL))
    working = ground.convert("RGBA")
    working.alpha_composite(frames[0], (left, top))
    for outline, source_anchor, target in (
        ([(178, 824), (180, 809), (195, 795), (359, 795), (365, 781), (375, 768),
          (401, 761), (429, 765), (444, 783), (446, 797), (437, 809), (413, 832),
          (401, 822), (380, 826), (179, 831)], (407, 820), (361, 671)),
        ([(507, 800), (515, 782), (535, 777), (540, 763), (557, 761), (557, 769),
          (576, 774), (584, 797), (581, 815), (565, 833), (530, 834), (511, 820)],
         (545, 817), (485, 671)),
        ([(950, 866), (952, 856), (961, 850), (974, 859), (989, 860), (991, 869),
          (977, 875), (955, 875)], (973, 866), (857, 733)),
    ):
        mask = Image.new("L", populated.size)
        ImageDraw.Draw(mask).polygon([projected(point, scale, offset) for point in outline], fill=255)
        src_x, src_y = projected(source_anchor, scale, offset)
        actor = populated.convert("RGBA")
        actor.putalpha(mask)
        working.alpha_composite(actor, (target[0] - src_x, target[1] - src_y))
    return working.convert("RGB"), ground.convert("RGBA"), (frames, (left, top)), keyhole_offset


def portal_drain_art():
    original = source_image("urban-court-populated")
    scale, _, offset = registered_gate(original, COURT_SIZE, COURT_SILL, (655, 222))
    art = pixel_clusters(place_painting(original, COURT_SIZE, scale, offset))
    ground = pixel_clusters(cover_painting(source_image("urban-court-backing"), COURT_SIZE))

    def cut(size, origin, outline):
        x, y = origin
        rgba = art.crop((x, y, x + size[0], y + size[1])).convert("RGBA")
        mask = Image.new("L", size)
        ImageDraw.Draw(mask).polygon([(px - x, py - y) for px, py in outline], fill=255)
        rgba.putalpha(mask)
        return rgba

    x, y = COURT_SILL
    # The locked gate in the full painting was cut into a fixed bronze surround
    # and a moving 68-pixel opening. All offsets match the CourtExit scene.
    opening_outline = [(700, 176), (704, 170), (762, 170), (769, 178), (770, 248), (699, 248)]
    frame_outline = [(672, 150), (683, 140), (783, 140), (794, 151), (796, 253),
                     (789, 262), (678, 262), (673, 253)]
    frame = cut((186, 142), (x - 93, y - 122), frame_outline)
    aperture = cut((136, 144), (x - 68, y - 94), opening_outline)
    cutout = Image.new("L", frame.size)
    cutout.paste(aperture.getchannel("A"), (25, 28))
    frame.putalpha(ImageChops.subtract(frame.getchannel("A"), cutout))

    # Paint the dark tunnel inside the generated gate aperture. Keep its
    # threshold fixed while the vertical bars lift above the opening.
    recess = Image.new("RGBA", aperture.size)
    brush = ImageDraw.Draw(recess)
    for row in range(0, 144, 2):
        shade = max(0, min(1, (row - 54) / 27))
        color = tuple(round(channel + shade * lift) for channel, lift in zip((21, 18, 18), (56, 35, 19)))
        brush.rectangle((0, row, 135, row + 1), fill=color + (255,))
    recess.putalpha(aperture.getchannel("A"))
    unkeyed = aperture.copy()
    unkeyed.paste(aperture.crop((51, 26, 83, 50)), (51, 50))

    def lift_atlas(face):
        atlas = Image.new("RGBA", (136 * 8, 144 * 2))
        for index in range(16):
            still = recess.copy()
            raised = Image.new("RGBA", aperture.size)
            raised.paste(face, (0, -2 * round(index * 42 / 15)))
            raised.putalpha(ImageChops.multiply(raised.getchannel("A"), aperture.getchannel("A")))
            still.alpha_composite(raised)
            atlas.paste(still, (index % 8 * 136, index // 8 * 144))
        return atlas

    return {
        "urban-drainworks-ground.png": ground,
        "urban-drainworks-exit.png": frame,
        "urban-drainworks-locked.png": aperture,
        "urban-drainworks-keyless.png": unkeyed,
        "urban-drainworks-open.png": recess,
        "urban-drainworks-keyed-shutter.png": lift_atlas(aperture),
        "urban-drainworks-keyless-shutter.png": lift_atlas(unkeyed),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Compare the runtime Court art with the source bake.")
    args = parser.parse_args()
    for name, image in portal_drain_art().items():
        path = OUTPUT / name
        if args.check:
            with Image.open(path) as baked:
                if baked.size != image.size or ImageChops.difference(
                        baked.convert("RGBA"), image.convert("RGBA")).getbbox(alpha_only=False):
                    raise ValueError(f"{name} differs from the Urban Court bake")
        else:
            image.save(path, optimize=True)


if __name__ == "__main__":
    main()
