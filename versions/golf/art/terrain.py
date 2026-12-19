"""Draw one raised silhouette per orthogonally connected wall region."""

import math
import random
from shapes import (
    SHADOW_INK,
    SHADOW_OPACITY,
    SHADOW_DROP,
    WALL_RADIUS,
    box,
    dot,
    ring,
    stroke,
    fill,
    move,
    oval,
    moss,
    coral,
)

colors = {
    "default": ("#75384b", "#c96b51", "#ffb078", "#a34b4d", "#b85a50", "#ed9266"),
    "forest": ("#603f32", "#ac724b", "#d5a06d", "#76442e", "#905633", "#d3935f"),
    "circuit": ("#222958", "#394482", "#6674bd", "#253066", "#4d59a0", "#7583cb"),
    "reef": ("#123447", "#206378", "#3891a1", "#144e65", "#257689", "#4eada9"),
    "volcano": ("#281927", "#694354", "#af6971", "#493044", "#845465", "#ff9054"),
    "glacier": ("#394d8b", "#6084c5", "#99c8f3", "#4e70b1", "#739cda", "#acdaff"),
}


def opacity(g, a):
    return f'<g opacity="{a}">{g}</g>'


def groups(cells):
    cells = set(cells)
    while cells:
        current = [min(cells)]
        cells.remove(current[0])
        for x, y in current:
            for p in [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]:
                if p in cells:
                    current.append(p)
                    cells.remove(p)
        yield current


# The opaque wall spans x=9..91 and y=4..90, centered on the devices at
# (50, 47). Allow for the three-unit highlight and eight-unit bottom lip.
SIDE_INSET = 9
FACE_TOP = 7
FACE_BOTTOM = 82


def contour(cells):
    # Shared edges run in opposite directions and cancel. Trace the remaining
    # loops with the material on the right, including any holes in the wall.
    edges = set()
    for x, y in cells:
        rect = [(x, y), (x + 1, y), (x + 1, y + 1), (x, y + 1), (x, y)]
        for a, b in zip(rect, rect[1:]):
            if (b, a) in edges:
                edges.remove((b, a))
            else:
                edges.add((a, b))
    paths = ""
    while edges:
        a, b = min(edges)
        edges.remove((a, b))
        v = [a, b]
        while v[-1] != v[0]:
            a, b = v[-2:]
            cands = [y for x, y in edges if x == b]
            c = max(cands, key=lambda c: (b[0] - a[0]) * (c[1] - b[1]) - (b[1] - a[1]) * (c[0] - b[0]))
            v.append(c)
            edges.remove((b, c))
        corners = []
        for a, b, c in zip([v[-2]] + v, v, v[1:] + [v[1]]):
            i, j = b[0] - a[0], b[1] - a[1]
            k, vertical = c[0] - b[0], c[1] - b[1]
            if (i, j) == (k, vertical):
                continue
            x = b[0] * 100 - SIDE_INSET * (j + vertical)
            y = b[1] * 100 + (FACE_TOP if i + k > 0 else FACE_BOTTOM - 100)
            r = WALL_RADIUS if i * vertical - j * k > 0 else 12
            corners.append((x - i * r, y - j * r, x, y, x + k * r, y + vertical * r))
        paths += "M" + " L".join(f"{x} {y} Q{xx} {yy} {a} {b}" for x, y, xx, yy, a, b in corners[:-1]) + "Z"
    return paths


def surface(path, ident, base, face, light):
    g = (
        move(0, 8 + SHADOW_DROP, opacity(fill(path, SHADOW_INK), SHADOW_OPACITY))
        + move(0, 8, fill(path, base))
        + move(0, -3, fill(path, light))
        + fill(path, face)
    )
    g += f'<defs><clipPath id="{ident}"><path d="{path}"/></clipPath></defs><g clip-path="url(#{ident})">'

    return g


def single(biome, a, ident):
    base, face, light, deep, mid, hi = colors[biome]
    g = surface(contour([(0, 0)]), ident, base, face, light)
    t = ""
    if a == 0 and biome == "forest":
        t += stroke("M29 64 Q7 30 44 21 C82 13 93 62 58 67 C29 70 26 37 49 37 Q67 37 57 52", "#875338", 6)
        t += move(5, 4, moss)
    elif biome == "default":
        t += fill("M0 43 C33 60 65 22 100 43 V110 H0Z", mid)
        t += fill("M0 65 C36 85 65 46 100 65 V110 H0Z", deep)
        if a == 1:
            t += stroke("M27 31 Q36 36 52 30 T75 27", hi, 5) + dot(28, 57, 5, deep) + dot(43, 55, 3, deep)
        if a == 2:
            t += stroke("M45 3 L57 21 L46 35 L52 48 M56 21 L72 18", deep, 5) + stroke("M45 4 L54 20", light, 3)
        if a != 2:
            t += stroke("M16 16 Q24 12 40 14", light, 4)
    elif biome == "forest":
        t += stroke("M-1 29 Q18 17 48 28 T101 29 M-1 64 C29 75 79 50 101 64", mid, 6)
        t += stroke("M-1 49 Q12 43 32 46 M68 47 Q80 54 101 49", hi, 4)
        if a == 1:
            t += dot(50, 45, 32, face) + stroke(
                "M23 58 C3 13 66 1 77 35 C91 76 35 84 35 50 Q35 27 56 34 Q66 38 57 50", deep, 6
            )
        else:
            t += stroke("M20 38 Q38 28 48 39 T82 44 M18 53 H36", deep, 5)
        t += moss
        if a == 1:
            t += '<g transform="translate(100 91) rotate(180)">' + moss + "</g>"
        if a == 2:
            t += fill("M69 27 Q49 26 49 10 Q67 8 69 27 M69 27 Q71 8 89 10 Q88 25 69 27", "#91bd5e")
    elif biome == "circuit":
        if a == 0:
            t += stroke("M23 35 H41 L60 54 H77", "#6876b7", 6)
            t += dot(23, 35, 7, "#6876b7") + dot(77, 54, 7, "#6876b7")
        if a == 1:
            t += stroke("M21 63 V42 L37 26 H76 M44 62 L60 46 H76", hi, 6) + dot(21, 63, 7, hi) + dot(76, 26, 7, hi)
        if a == 2:
            t += (
                box(28, 25, 44, 44, 8, deep)
                + box(37, 34, 26, 26, 5, mid)
                + stroke("M20 38 H29 M20 55 H29 M71 38 H80 M71 55 H80", hi, 5)
            )
    elif biome == "reef":
        t += fill("M0 67 Q24 54 50 69 T100 67 V110 H0Z", deep)
        if a == 0:
            t += stroke(coral, hi, 9)
        if a == 1:
            t += stroke("M27 68 Q34 34 70 39 M44 57 Q62 37 59 18 M40 48 Q26 39 32 21", hi, 7)
            t += dot(72, 39, 6, hi) + dot(59, 18, 5, hi)
        if a == 2:
            t += ring(31, 45, 12, hi, 6) + ring(58, 30, 7, hi, 5) + dot(62, 61, 6, hi) + dot(79, 52, 3, hi)
    elif biome == "volcano":
        t += fill("M4 35 L53 10 L95 40 L63 68Z", mid)
        t += stroke(["M15 27 L53 41 L48 58 L68 73", "M64 12 L50 35 L72 52", "M23 74 L31 47 L55 38"][a], hi, 4)
    else:
        if a == 0:
            t += fill("M5 29 L37 8 L75 11 L95 34 L54 43Z", "#8db9eb")
            t += fill("M5 29 L54 43 L22 82 L5 63Z", mid)
            t += stroke("M20 34 L54 43 L79 37 M54 43 L39 61", hi, 5)
        if a == 1:
            t += (
                fill("M0 28 L44 15 L100 28 L63 66Z", mid)
                + fill("M44 15 L100 0 V28Z", "#8db9eb")
                + fill("M63 66 L100 28 V94Z", deep)
            )
            t += stroke("M0 28 L44 15 L100 28 M44 15 L54 41", hi, 4)
        if a == 2:
            t += fill("M0 28 L31 61 L100 28 V0 H0Z", "#8db9eb") + fill("M31 61 L98 29 L72 84Z", mid)
            t += stroke("M0 28 L31 61 L100 28 M31 61 L23 79", hi, 4)
    return g + t + "</g>"


def xy(p):
    return (p[0] * 100 + 50, p[1] * 100 + 46)


def routes(part):
    # Follow each limb, including turns, until an endpoint, a junction or loop.
    nodes = set(part)
    adj = {
        p: [(p[0] + x, p[1] + y) for x, y in ((1, 0), (0, 1), (-1, 0), (0, -1)) if (p[0] + x, p[1] + y) in nodes]
        for p in nodes
    }
    used = set()
    lines = []
    for p in sorted(nodes, key=lambda p: (len(adj[p]) == 2, p)):
        for nxt in adj[p]:
            if (p, nxt) in used:
                continue
            path = [p, nxt]
            used.update([(p, nxt), (nxt, p)])
            while len(adj[path[-1]]) == 2:
                u = path[-1]
                v = next(q for q in adj[u] if q != path[-2])
                if (u, v) in used:
                    break
                used.update([(u, v), (v, u)])
                path.append(v)
            lines.append([xy(a) for a in path])
    return lines, adj


def vec(p):
    return f"{p[0]:.2f} {p[1]:.2f}"


def curve(coords):
    d = "M" + vec(coords[0])
    if len(coords) == 2:
        return d + " L" + vec(coords[1])
    for a, b in zip(coords[1:-1], coords[2:]):
        d += " Q" + vec(a) + " " + vec(((a[0] + b[0]) / 2, (a[1] + b[1]) / 2))
    return d + " L" + vec(coords[-1])


def strand(steps, off, wave, phase):
    # Offset the smooth centerline, keeping the normals continuous at elbows.
    path = [steps[0]]
    for a, b, c in zip(steps, steps[1:], steps[2:]):
        if a[0] == c[0] or a[1] == c[1]:
            path.append(b)
            continue
        p = tuple(y + 0.42 * (x - y) for x, y in zip(a, b))
        q = tuple(y + 0.42 * (x - y) for x, y in zip(c, b))
        for j in range(17):
            t = j / 16
            path.append(tuple((1 - t) ** 2 * x + 2 * (1 - t) * t * y + t * t * z for x, y, z in zip(p, b, q)))
    path.append(steps[-1])
    samples = []
    for a, b in zip(path, path[1:]):
        length = math.dist(a, b)
        n = math.ceil(length / 8)
        for j in range(n):
            samples.append(tuple(x + (y - x) * j / n for x, y in zip(a, b)))
    samples.append(steps[-1])
    pts = []
    distance = 0
    for j, (x, y) in enumerate(samples):
        ax, ay = samples[max(0, j - 1)]
        bx, by = samples[min(len(samples) - 1, j + 1)]
        dx = bx - ax
        dy = by - ay
        r = math.hypot(dx, dy)
        distance += math.hypot(x - ax, y - ay)
        if not r:
            continue
        # A common phase at bends keeps neighbouring strands parallel.
        amp = wave * 0.67
        shift = off + amp * math.sin(distance * 0.046 + phase) + 0.25 * amp * math.cos(distance * 0.081 + phase)
        pts.append((x - dy / r * shift, y + dx / r * shift))
    return curve(pts)


def terrain(biome, cells):
    base, face, light, deep, mid, hi = colors[biome]
    g = ""
    for index, part in enumerate(groups(cells)):
        ident = f"cut{index}"
        if len(part) == 1:
            x, y = part[0]
            variant = (x * 7 + y * 11) % 3
            glyph = single(biome, variant, ident)
            g += move(100 * x, 100 * y, glyph)
            continue
        path = contour(part)
        g += surface(path, ident, base, face, light)
        x0 = min(x for x, y in part) * 100
        x1 = max(x for x, y in part) * 100 + 100
        y0 = min(y for x, y in part) * 100
        y1 = max(y for x, y in part) * 100 + 100
        rng = random.Random(x0 * 237 + y0 * 11 + len(part))
        lines, adj = routes(part)
        nodes = sorted(p for p in part if len(adj[p]) != 2)
        if biome == "reef" and y1 - y0 > 100:
            # Follow the coral around bends. Crosswise bands on tall walls
            # otherwise look like gaps between individual blocks.
            for j, line in enumerate(lines):
                spine = list(line)
                for end, neighbor in ((0, 1), (-1, -2)):
                    x, y = line[end]
                    if len(adj[(x // 100, y // 100)]) == 1:
                        u, v = line[neighbor]
                        spine[end] = (x + (x - u) * 0.5, y + (y - v) * 0.5)
                g += stroke(strand(spine, 5, 14, j), deep, 24)
                g += stroke(strand(spine, -13, 14, j), mid, 7)
        elif biome in ("default", "reef"):
            # One field of flowing sediment across the entire connected region.
            stride = 62 if biome == "default" else 83
            for y in range(y0 + 32, y1 + 40, stride):
                for shift, tone, thick in (
                    [(4, mid, 29), (23, deep, 14)] if biome == "default" else [(10, deep, 24), (-6, mid, 7)]
                ):
                    pts = [
                        (x, y + shift + 11 * math.sin(x * 0.031 + y * 0.005) + 4 * math.cos(x * 0.054 + y * 0.015))
                        for x in range(x0 - 30, x1 + 64, 21)
                    ]
                    g += stroke(curve(pts), tone, thick)
        if biome == "default":
            for j, p in enumerate(sorted(part)):
                x, y = xy(p)
                if (p[0], p[1] - 1) not in adj[p] and (p[0] - 1, p[1]) not in adj[p]:
                    g += move(x - 50, y - 46, stroke("M16 17 Q22 12 35 13 H54", light, 4))
                if j % 4 == 1:
                    g += move(x - 16, y - 5, dot(0, 0, 5, deep) + dot(16, -6, 3, deep) + dot(6, 10, 2.5, hi))
                if j % 5 == 2 and (p[0], p[1] - 1) not in adj[p]:
                    g += move(x, y - 44, stroke("M-17 -2 L-8 15 L-16 24 L-12 39 M-8 15 L9 12", deep, 5))
        if biome == "forest":
            for j, line in enumerate(lines):
                for k, (off, c, w) in enumerate([(-21, mid, 5), (-8, hi, 4), (12, mid, 6), (24, hi, 3)]):
                    g += stroke(strand(line, off, 5, j * 2 + k * 0.65 + x0 * 0.012 + y0 * 0.005), c, w)
            for j, p in enumerate(nodes):
                x, y = xy(p)
                if (j + x0 // 100 + y0 // 100) % 3 == 1 and len(adj[p]) == 1:
                    g += move(x, y, oval(0, 0, 18, 10, mid) + oval(0, 0, 10, 5, deep))
                else:
                    g += move(
                        x,
                        y,
                        dot(0, 0, 32, face)
                        + stroke(
                            "M-23 18 C-49 -27 22 -46 27 -5 C33 32 -23 35 -15 3 Q-11 -18 7 -9 Q16 -2 6 5", deep, 5
                        ),
                    )
            for j, (x, y) in enumerate(sorted(part)):
                if (x, y - 1) not in adj[(x, y)] and ((x - 1, y) not in adj[(x, y)] or j % 3 == 0):
                    g += move(x * 100 + 4, y * 100 + 3, moss)
                if (x, y + 1) not in adj[(x, y)] and (x + 1, y) not in adj[(x, y)] and j % 2:
                    g += move(x * 100 + 95, y * 100 + 85, '<g transform="rotate(180)">' + moss + "</g>")
        if biome == "circuit":
            for j, line in enumerate(lines):
                d = "M" + vec(line[0])
                for a, b, c in zip(line, line[1:], line[2:]):
                    if a[0] != c[0] and a[1] != c[1]:
                        d += (
                            " L"
                            + vec((b[0] + 0.18 * (a[0] - b[0]), b[1] + 0.18 * (a[1] - b[1])))
                            + " L"
                            + vec((b[0] + 0.18 * (c[0] - b[0]), b[1] + 0.18 * (c[1] - b[1])))
                        )
                d += " L" + vec(line[-1])
                g += stroke(d, hi, 6)
                for a, b in list(zip(line, line[1:]))[::3]:
                    angle = math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
                    g += move(
                        *a,
                        f'<g transform="rotate({angle})">'
                        + stroke("M18 24 H31 L42 13 H68 L79 24 H88", mid, 5)
                        + dot(18, 24, 4, hi)
                        + "</g>",
                    )
            for p in nodes:
                x, y = xy(p)
                if len(adj[p]) > 2:
                    g += move(x, y, box(-16, -16, 32, 32, 6, deep) + box(-9, -9, 18, 18, 3, hi))
                else:
                    g += move(x, y, dot(0, 0, 14, deep) + ring(0, 0, 10, hi, 5) + dot(0, 0, 3.5, hi))
        if biome == "reef":
            for j, line in enumerate(lines):
                g += stroke(strand(line, 0, 10, j), hi, 6)
                for a, b in list(zip(line, line[1:]))[::2]:
                    x, y = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
                    angle = math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
                    g += move(
                        x,
                        y,
                        f'<g transform="rotate({angle})">'
                        + stroke("M-4 6 Q-9 -13 -23 -16 M2 -3 Q7 17 18 22", hi, 5)
                        + dot(-23, -16, 4, hi)
                        + dot(18, 22, 4, hi)
                        + "</g>",
                    )
            for j, p in enumerate(nodes):
                x, y = xy(p)
                if (j + x0 // 100 + y0 // 100) % 2:
                    g += move(x, y, ring(6, -8, 9, hi, 5) + ring(-10, 12, 6, hi, 4) + dot(-9, -19, 4, hi))
                else:
                    g += move(x - 50, y - 46, stroke(coral, hi, 8))
        if biome == "volcano":
            for x,y in part:
                basalt = fill("M-16 15 L44 0 L94 26 L85 72 L21 88Z", mid if rng.random() < .5 else deep)
                basalt += stroke("M-16 15 L44 0 L94 26", light, 4)
                if rng.random() < .55:
                    basalt += stroke("M44 0 L36 33 L58 48 L40 77 M58 48 L75 42", hi, 4)
                g += move(x*100,y*100,basalt)
        if biome == "glacier":
            # Shared vertices make the ice facets cross old cell boundaries.
            field = [
                [(x + rng.randint(-15, 15), y + rng.randint(-13, 13)) for x in range(x0 - 65, x1 + 145, 82)]
                for y in range(y0 - 50, y1 + 140, 64)
            ]
            faces = [deep, face, mid, "#84afe5", "#8db9eb"]
            for row1, row2 in zip(field, field[1:]):
                for a, b, c, d in zip(row1, row1[1:], row2, row2[1:]):
                    if rng.random() < 0.5:
                        a, b, c, d = b, a, d, c
                    for tri in [(a, b, c), (b, d, c)]:
                        col = rng.choice(faces)
                        g += (
                            '<path d="M'
                            + " L".join(map(vec, tri))
                            + f'Z" fill="{col}" stroke="{col}" stroke-width="1.2"/>'
                        )
                    if rng.random() < 0.45:
                        g += stroke("M" + vec(b) + " L" + vec(c), hi, 3)
            for p in nodes[::2]:
                x, y = xy(p)
                g += move(x, y, stroke("M-18 9 L-5 -8 L6 -13 M-4 7 L7 -4", hi, 4))
        g += "</g>"
    return g
