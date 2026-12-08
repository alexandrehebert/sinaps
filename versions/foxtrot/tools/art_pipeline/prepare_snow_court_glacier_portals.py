"""Trace the glacier fins and their apertures from the populated Snow Court painting."""

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art/source/full-maps/snow-court-glacier-portals/generated.png"
OUTPUT = ROOT / "game/sluice/art/biomes"
CEL = (164, 208)
THRESHOLD = (82, 194)
NATIVE_WIDTH = 1470

# Source coordinates in the unscaled full painting. Trace the contact snow
# inside the silhouette and leave the surrounding painted floor behind.
PORTALS = (
    (
        (354, 503),
        [(379, 339), (380, 370), (389, 399), (396, 414), (398, 440),
         (398, 465), (404, 480), (407, 493), (418, 500), (416, 503),
         (388, 504), (369, 507), (342, 507), (317, 506), (302, 504),
         (287, 502), (288, 498), (301, 493), (301, 485), (302, 448),
         (317, 442), (326, 430), (330, 417), (326, 416), (330, 409),
         (344, 389), (351, 377), (366, 357)],
        [(354, 406), (362, 416), (372, 423), (376, 439), (381, 452),
         (382, 462), (375, 475), (367, 489), (361, 501), (349, 501),
         (344, 491), (339, 481), (334, 464), (333, 450), (336, 435),
         (343, 422)],
    ),
    (
        (906, 833),
        [(928, 665), (929, 698), (937, 713), (942, 724), (947, 749),
         (949, 766), (951, 786), (956, 792), (963, 803), (965, 817),
         (969, 824), (975, 829), (974, 833), (956, 836), (929, 837),
         (907, 839), (881, 838), (861, 834), (842, 834), (843, 830),
         (855, 825), (855, 795), (861, 790), (862, 771), (868, 758),
         (876, 745), (877, 733), (897, 704), (910, 685)],
        [(905, 732), (913, 744), (923, 749), (925, 764), (933, 784),
         (930, 793), (923, 812), (915, 826), (914, 833), (898, 833),
         (890, 818), (885, 803), (882, 790), (881, 772), (889, 758),
         (897, 746)],
    ),
)


def paint_atlas():
    painting = Image.open(SOURCE).convert("RGB")
    scale = NATIVE_WIDTH / painting.width
    artwork = Image.new("RGBA", (2 * CEL[0], CEL[1]))
    openings = Image.new("L", artwork.size)
    for index, (contact, outline, opening) in enumerate(PORTALS):
        origin = tuple(center - anchor / scale for center, anchor in zip(contact, THRESHOLD))
        # A single scale registers both axes. The sampling origin places each
        # threshold at the same pixel within its cel.
        cel = painting.transform(
            CEL, Image.Transform.AFFINE,
            (1 / scale, 0, origin[0], 0, 1 / scale, origin[1]),
            resample=Image.Resampling.NEAREST,
        )
        silhouette = Image.new("L", CEL)
        aperture = Image.new("L", CEL)
        for mask, points in ((silhouette, outline), (aperture, opening)):
            ImageDraw.Draw(mask).polygon([
                (round((x - origin[0]) * scale), round((y - origin[1]) * scale))
                for x, y in points
            ], fill=255)
        cel.putalpha(silhouette)
        offset = (index * CEL[0], 0)
        artwork.paste(cel, offset)
        openings.paste(aperture, offset)
    artwork.save(OUTPUT / "snow-court-glacier-portals.png")
    openings.save(OUTPUT / "snow-court-glacier-apertures.png")


if __name__ == "__main__":
    paint_atlas()
