"""Shared SVG primitives in hundredths of a cell."""

# One light for all biomes. Units are hundredths of a cell.
SHADOW_INK = "#020914"
SHADOW_OPACITY = 0.42
SHADOW_DROP = 6
WALL_RADIUS = 19
MINT = "#7df6cd"
DARK = "#0b1424"


def box(x, y, w, h, r, color):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{color}"/>'


def dot(x, y, r, color):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}"/>'


def ring(x, y, r, color, w):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="none" stroke="{color}" stroke-width="{w}"/>'


def stroke(d, color, width):
    return f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}" stroke-linejoin="round" stroke-linecap="round"/>'


def fill(d, color):
    return f'<path d="{d}" fill="{color}"/>'


def move(x, y, group):
    return f'<g transform="translate({x} {y})">{group}</g>'


def image(w, h, content):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">\n{content}\n</svg>\n'


def oval(x, y, rx, ry, c):
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{c}"/>'


moss = fill("M4 28 Q4 3 24 3 H49 Q44 16 32 15 Q26 28 14 23Z", "#8eb960")
moss += stroke("M14 13 L23 9", "#c6df79", 4)
coral = "M49 71 V26 M49 51 Q25 51 25 33 V28 M49 59 Q73 59 73 42 V36"
