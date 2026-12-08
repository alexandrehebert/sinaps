"""Register the expanded forest painting and its three forage stones."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from map_registration import cover_painting, place_painting
from prepare_first_bites_foliage import bake_foliage, ground_with_depth
from prepare_playable_boundary_paint import MAPS, ROOT, RUNTIME, box_distance, fade, native_grid, rgba_paint

SOURCE = MAPS / "first-bites-expanded"
BOARD = (277, 245, 1083, 803)
# Each silhouette follows a stone and its small contact shadow in the full-map generation.
STONE_CUTS = (
    ((508, 423), [(7, 22), (17, 12), (31, 7), (42, 5), (57, 5), (67, 10), (72, 15),
                  (78, 21), (84, 29), (84, 36), (76, 42), (59, 46), (30, 46), (12, 43), (7, 34)]),
    ((940, 500), [(9, 20), (22, 11), (33, 7), (49, 5), (64, 10), (75, 16), (80, 23),
                  (84, 33), (80, 41), (65, 44), (45, 46), (20, 45), (10, 39), (7, 30)]),
    ((790, 711), [(10, 21), (20, 12), (32, 7), (43, 5), (57, 5), (70, 10), (76, 16),
                  (81, 23), (85, 30), (85, 38), (72, 44), (56, 47), (30, 46), (14, 43), (9, 34)]),
)
GAMEPLAY_CELL = 62
STONE_CELL = 84
# One possible First Bites layout, in atlas order (crabapple, berries, pear).
FRUIT_CELLS = ((6, 5), (3, 2), (9, 3))


def paint_forage_stones(generated):
    stones = []
    for (x, y), silhouette in STONE_CUTS:
        stone = generated.crop((x, y, x + 96, y + 53)).convert("RGBA")
        alpha = Image.new("L", stone.size)
        ImageDraw.Draw(alpha).polygon(silhouette, fill=255)
        stone.putalpha(alpha.filter(ImageFilter.GaussianBlur(1.4)))
        # Widen the mossy shoulders and extend the face below the fruit's foot.
        stone = stone.resize((STONE_CELL // 2, 25), Image.Resampling.LANCZOS)
        stone.putalpha(stone.getchannel("A").point(lambda alpha: alpha if alpha >= 24 else 0))
        cel = Image.new("RGBA", (STONE_CELL, STONE_CELL))
        cel.paste(stone.resize((STONE_CELL, 50), Image.Resampling.NEAREST), (0, 34))
        stones.append(cel)
    return stones


def edge_paint(generated, size):
    paint = cover_painting(generated, size)
    # Align the top border and board center. The mask reveals the original
    # surrounding forest at the edges where the two compositions diverge.
    scale = 806 / 1002
    offset = (BOARD[0] - 178 * scale, BOARD[1] - 268 * scale)
    paint = place_painting(paint, size, scale, offset)
    x, y = native_grid(size)
    distance = box_distance(x, y, BOARD)
    doorway = 1 - (1 - fade(110, 187, abs(x - 680))) * (1 - fade(18, 56, abs(y - BOARD[1])))
    coverage = np.minimum(np.minimum(x - offset[0], offset[0] + size[0] * scale - x),
                          np.minimum(y - offset[1], offset[1] + size[1] * scale - y))
    opacity = 0.82 * fade(-32, -5, distance) * (1 - fade(14, 76, distance)) * doorway
    opacity *= fade(0, 24, coverage)
    return rgba_paint(paint, opacity)


def render_ground(generated):
    base = Image.open(RUNTIME / "forest-map-ground.png").convert("RGBA")
    edge = edge_paint(generated, base.size)
    return Image.alpha_composite(base, edge).convert("RGB"), edge


def main():
    generated = Image.open(SOURCE / "generated.png").convert("RGB")
    ground, edge = render_ground(generated)
    bake_foliage(ground_with_depth(ground))
    stones = paint_forage_stones(generated)
    registered = SOURCE / "uniform-registration"
    registered.mkdir(exist_ok=True)
    fruit = Image.open(ROOT / "game/sluice/art/forage/sluice-forage-idle.png").convert("RGBA")
    for state, name in (("closed", "forest-soft-wind-recessed-closed.png"),
                        ("open", "forest-soft-wind-open.png")):
        composition = Image.alpha_composite(Image.open(MAPS / name).convert("RGBA"), edge)
        for index, ((column, row), stone) in enumerate(zip(FRUIT_CELLS, stones)):
            x = BOARD[0] + column * GAMEPLAY_CELL + GAMEPLAY_CELL // 2
            y = BOARD[1] + row * GAMEPLAY_CELL + GAMEPLAY_CELL // 2
            composition.alpha_composite(stone, (x - STONE_CELL // 2, y - STONE_CELL // 2))
            if state == "closed":
                item = fruit.crop((index * 96, 0, (index + 1) * 96, 96))
                composition.alpha_composite(item, (x - 48, y - 48))
        composition.convert("RGB").save(registered / f"larger-stones-{state}.webp", lossless=True)

    atlas = Image.new("RGBA", (len(stones) * STONE_CELL, STONE_CELL))
    for index, stone in enumerate(stones):
        atlas.paste(stone, (index * STONE_CELL, 0))
    atlas.save(RUNTIME / "forest-forage-stones.png", optimize=True)


if __name__ == "__main__":
    main()
