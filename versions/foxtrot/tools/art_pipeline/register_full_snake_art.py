#!/usr/bin/env python3
"""Build Foxtrot's game sprites from annotated, complete painted snake artwork."""

import argparse
import heapq
import json
import math
from collections import deque
from pathlib import Path
from statistics import median

from PIL import Image, ImageChops, ImageDraw, ImageFilter


FOXTROT = Path(__file__).resolve().parents[2]
SOURCE = FOXTROT / "art/source/sluice-b-full-snake-turns-v22"
RUNTIME = FOXTROT / "archive/art/runtime/sluice-b-full-snake-v22"
SIZE = 528
HEAD_SIZE = 144, 152
HEAD_SOCKET = 54, 83
BODY_LENGTH = 312
BODY_WIDTH = 30
ALPHA_CUTOFF = 172
NEIGHBORS = [(x, y, math.hypot(x, y)) for y in (-1, 0, 1)
             for x in (-1, 0, 1) if x or y]


def matte_for(image):
    """Pick the snake's silhouette and remove the faint generation fringe."""
    mask = image.getchannel("A").point(lambda value: 255 if value >= ALPHA_CUTOFF else 0)
    points = {(index % image.width, index // image.width)
              for index, value in enumerate(mask.getdata()) if value}
    biggest = []
    while points:
        seed = points.pop()
        component = [seed]
        queue = deque([seed])
        while queue:
            x, y = queue.popleft()
            for dx, dy, _ in NEIGHBORS:
                adjacent = x + dx, y + dy
                if adjacent in points:
                    points.remove(adjacent)
                    queue.append(adjacent)
                    component.append(adjacent)
        if len(component) > len(biggest):
            biggest = component
    if not biggest:
        raise ValueError("The quadrant has no connected snake.")
    matte = Image.new("L", image.size)
    ImageDraw.Draw(matte).point(biggest, fill=255)
    return matte


def path_inside(mask, tail, collar):
    bbox = mask.getbbox()
    opaque = mask.load()
    # Rank pixels by how many erosions they survive. Following the center
    # of the paint makes both sides of the elbow available for sampling.
    rim_distance = Image.new("L", mask.size, 0)
    eroded = mask
    for _ in range(30):
        if not eroded.getbbox():
            break
        rim_distance = ImageChops.add(rim_distance, eroded.point([0] * 255 + [1]))
        eroded = eroded.filter(ImageFilter.MinFilter(3))
    depth = rim_distance.load()

    def pin(point):
        px, py = point
        visible = [(x, y) for y in range(max(bbox[1], py - 14), min(bbox[3], py + 15))
                   for x in range(max(bbox[0], px - 14), min(bbox[2], px + 15)) if opaque[x, y]]
        if not visible:
            raise ValueError(f"Pin {point} is outside the snake silhouette.")
        return min(visible, key=lambda p: math.dist(point, p))

    start, end = pin(tail), pin(collar)
    links = {}
    cost = {start: 0.0}
    heap = [(0.0, start)]
    while heap:
        distance, point = heapq.heappop(heap)
        if point == end:
            break
        if distance != cost[point]:
            continue
        x, y = point
        for dx, dy, step in NEIGHBORS:
            nx, ny = x + dx, y + dy
            if not (bbox[0] <= nx < bbox[2] and bbox[1] <= ny < bbox[3]) or not opaque[nx, ny]:
                continue
            neighbor = nx, ny
            next_cost = distance + step * (1 + 144 / (depth[nx, ny] + 3) ** 2)
            if next_cost < cost.get(neighbor, math.inf):
                cost[neighbor] = next_cost
                links[neighbor] = point
                heapq.heappush(heap, (next_cost, neighbor))
    if end not in cost:
        raise ValueError(f"No painted body connects tail {tail} to collar {collar}.")
    line = [end]
    while line[-1] != start:
        line.append(links[line[-1]])
    line.reverse()
    return line


def cross_sections(image, matte, line):
    """Read every cross-section from the same full painting."""
    centers = []
    for index in range(len(line)):
        section = line[max(0, index - 4):index + 5]
        centers.append(tuple(sum(values) / len(section) for values in zip(*section)))
    sections = []
    alpha = matte.load()
    paint = image.load()
    for index, (cx, cy) in enumerate(centers):
        ax, ay = centers[max(index - 10, 0)]
        bx, by = centers[min(index + 10, len(centers) - 1)]
        norm = math.hypot(bx - ax, by - ay)
        nx, ny = (ay - by) / norm, (bx - ax) / norm
        limits = []
        for direction in (-1, 1):
            edge = 0
            for step in range(1, 75):
                offset = direction * step
                x, y = round(cx + nx * offset), round(cy + ny * offset)
                if not (0 <= x < image.width and 0 <= y < image.height) or not alpha[x, y]:
                    break
                edge = offset
            limits.append(edge)
        low, high = limits
        samples = []
        for row in range(BODY_WIDTH):
            offset = low + (high - low) * row / (BODY_WIDTH - 1)
            x, y = round(cx + nx * offset), round(cy + ny * offset)
            samples.append((*paint[x, y][:3], 255))
        sections.append((high - low + 1, samples))
    return sections


def head_sprite(source, matte, spec, scale):
    stencil = Image.new("L", source.size)
    ImageDraw.Draw(stencil).polygon([tuple(point) for point in spec["head_mask"]], fill=255)
    head = source.copy()
    head.putalpha(ImageChops.multiply(matte, stencil))
    box = head.getbbox()
    head = head.crop(box)
    head = head.resize(tuple(round(side * scale) for side in head.size), Image.Resampling.NEAREST)
    socket = tuple(round((pin - origin) * scale) for pin, origin in zip(spec["socket"], box))
    if any(width > limit for width, limit in zip(head.size, HEAD_SIZE)):
        raise ValueError(f"Head artwork does not fit the native sprite: {spec}")
    destination = tuple(max(0, min(limit - width, pin - source_pin))
                        for pin, source_pin, width, limit in zip(HEAD_SOCKET, socket, head.size, HEAD_SIZE))
    sprite = Image.new("RGBA", HEAD_SIZE)
    sprite.alpha_composite(head, destination)
    return sprite


def register(source, spec, output, key):
    locked_board = spec.get("board_locked", False)
    if not locked_board:
        width, height = source.size
        column, row = spec["cell"] % 2, spec["cell"] // 2
        source = source.crop((column * width // 2, row * height // 2,
                              (column + 1) * width // 2, (row + 1) * height // 2))
    matte = matte_for(source)
    if any(margin < 2 for margin in (*matte.getbbox()[:2], source.width - matte.getbbox()[2],
                                      source.height - matte.getbbox()[3])):
        raise ValueError(f"Artwork crosses its quadrant boundary: {key}")
    line = path_inside(matte, spec["tail"], spec["collar"])
    sections = cross_sections(source, matte, line)
    usual_width = median(width for width, _ in sections[len(sections) // 5:-len(sections) // 5])
    scale = 1.0 if locked_board else round(28.0 / usual_width, 4)
    head = head_sprite(source, matte, spec, scale)
    body = Image.new("RGBA", (BODY_LENGTH, BODY_WIDTH))
    for x in range(BODY_LENGTH):
        width, samples = sections[round((len(sections) - 1) * x / (BODY_LENGTH - 1))]
        for y, color in enumerate(samples):
            body.putpixel((x, y), color)
    source.putalpha(matte)
    box = (0, 0, source.width, source.height) if locked_board else matte.getbbox()
    full = source.crop(box)
    full = full.resize(tuple(round(side * scale) for side in full.size), Image.Resampling.NEAREST)
    if any(side >= SIZE for side in full.size):
        raise ValueError(f"Full artwork does not fit the native panel: {key}")
    display = Image.new("RGBA", (SIZE, SIZE))
    offset = tuple(math.ceil((SIZE - side) / 2) if locked_board else (SIZE - side) // 2
                   for side in full.size)
    display.alpha_composite(full, offset)
    for kind, image in (("head", head), ("body", body), ("full", display)):
        image.save(output / kind / f"{key}.png")
    def display_point(point):
        return [round((value - origin) * scale + padding)
                for value, origin, padding in zip(point, box, offset)]

    return {"source": spec["sheet"], "cell": spec.get("cell"), "scale": scale,
            "native_socket": HEAD_SOCKET, "body_width_in_source": usual_width,
            "artwork_socket": display_point(spec["socket"]),
            "artwork_spine": [display_point(point) for point in line[::8] + [line[-1]]]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=SOURCE)
    parser.add_argument("--output", type=Path, default=RUNTIME)
    parser.add_argument("--annotation", type=Path)
    options = parser.parse_args()
    annotation = json.loads((options.annotation or options.source / "registration.json").read_text())
    for kind in ("head", "body", "full"):
        (options.output / kind).mkdir(parents=True, exist_ok=True)
    sheets = {}
    records = {}
    for key, spec in annotation.items():
        sheet = spec["sheet"]
        if sheet not in sheets:
            sheets[sheet] = Image.open(options.source / f"{sheet}.png").convert("RGBA")
        records[key] = register(sheets[sheet], spec, options.output, key)
        print(f"Registered {key}", flush=True)
    (options.output / "registration.json").write_text(json.dumps(records, indent=2) + "\n")


if __name__ == "__main__":
    main()
