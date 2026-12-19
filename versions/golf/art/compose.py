"""Golf's full-map vector source. Run with --atlas only after composing the boards."""
import ast
import math
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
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


# Each glyph occupies a square 100 units wide. The board sits in a shallow inset.
cream = "#fff4cf"
apricot = "#ffaf43"
lilac = "#ccacff"
rose = "#ff5871"
ice = "#73dbff"


def shadow_of(glyph):
    # Repaint the complete silhouette first. Apply opacity once to the group
    # so overlapping shapes (berries, leaves, etc.) never stack shadows.
    silhouette = re.sub(r'(fill|stroke)="(?!none")[^"]+"', rf'\1="{SHADOW_INK}"', glyph)
    return f'<g opacity="{SHADOW_OPACITY}" transform="translate(0 {SHADOW_DROP})">{silhouette}</g>'


def wall_base(color):
    return box(3, 2, 94, 91, WALL_RADIUS, color)


# Curved sandstone layers follow the rounded edge of the Origins blocks.
tile = wall_base("#75384b")
tile += box(3, 2, 94, 81, WALL_RADIUS, "#ffb078") + box(3, 6, 94, 81, WALL_RADIUS, "#c96b51")
tile += fill("M3 42 C33 56 59 23 97 35 V68 Q97 87 78 87 H22 Q3 87 3 68Z", "#b85a50")
tile += fill("M3 64 C35 73 60 43 97 54 V68 Q97 87 78 87 H22 Q3 87 3 68Z", "#a34b4d")
tile += stroke("M19 15 Q22 13 27 13 H43", "#ffbf89", 4)
leaf = fill("M49 29 Q48 7 75 8 Q69 29 49 29", MINT)


def glint(x, y):
    return stroke(f"M{x} {y} q1 -7 8 -10", cream, 5)


def round_fruit(x, y, radius, color, shade):
    return dot(x, y+3, radius+2, shade) + dot(x, y, radius, color)


def layered(path, color, shade):
    return move(0, 5, fill(path, shade)) + fill(path, color)


fruit = round_fruit(50, 51, 27, "#ff7758", "#d54743") + leaf
fruit += stroke("M34 49 Q35 42 42 39", cream, 5)

banana = stroke("M66 28 L62 13", "#ffda52", 10) + stroke("M59 13 L65 11", "#a96132", 6)
banana += layered("M63 23 Q70 19 75 26 C97 60 54 95 18 70 Q10 64 16 58 "
                  "C41 65 60 49 60 30 Q60 25 63 23Z", "#ffda52", "#e8922f")
banana += stroke("M16 61 L14 65", "#a96132", 6) + stroke("M59 51 Q65 45 66 36", cream, 5)

bunch = [(50, 66), (39, 50), (61, 50), (29, 33), (71, 33), (50, 32)]
grapes = leaf
for x, y in bunch:
    grapes += dot(x, y+3, 13, "#7649bc") + dot(x, y, 11, "#bc85ff")
grapes += stroke("M24 33 Q24 29 28 28", cream, 5)

melon = layered("M14 33 Q14 29 18 29 H82 Q86 29 86 33 A36 36 0 0 1 14 33Z", MINT, "#249879")
melon += fill("M20 29 H80 V33 A30 30 0 0 1 20 33Z", "#ff5871")
melon += stroke("M30 37 H41", cream, 5)
melon += "".join(dot(x, y, 3, "#722c46") for x, y in [(38, 48), (50, 52), (62, 48)])

berry = layered("M50 78 C32 78 4 23 37 23 Q50 23 50 28 Q50 23 63 23 C96 23 68 78 50 78Z",
                "#ff5871", "#c33251")
berry += fill("M50 23 Q40 10 24 15 Q32 27 43 27 L38 35 Q49 34 54 27 Q66 29 76 15 Q61 11 55 21 L55 10 H49Z", MINT)
berry += glint(30, 44)
berry += "".join(dot(x, y, 3, "#be304b") for x, y in [(48, 44), (63, 42), (40, 56), (56, 59)])

cherries = stroke("M33 51 Q49 36 51 25 Q66 33 67 58", MINT, 5) + leaf
for x, y in [(66, 61), (34, 54)]:
    cherries += round_fruit(x, y, 17, "#fa4264", "#ab234d")
    cherries += stroke(f"M{x-9} {y-2} q1 -5 6 -7", cream, 5)

pear = layered("M50 20 C65 20 60 34 72 46 C99 88 1 88 28 46 C40 34 35 20 50 20Z",
               "#c5e65a", "#87aa36")
pear += leaf + glint(34, 58)

pineapple = fill("M48 36 Q29 29 24 12 Q37 13 43 20 L50 6 L57 20 Q65 13 76 12 Q71 29 52 36Z", MINT)
pineapple += layered("M25 51 Q25 26 50 26 Q75 26 75 51 V54 Q75 78 50 78 Q25 78 25 54Z",
                     "#ffc642", "#d98128")
pineapple += stroke("M35 52 L51 68 M48 41 L66 59 M38 61 L57 42 M50 68 L66 52", "#e8932b", 4)
pineapple += glint(34, 46)

orange = round_fruit(50, 51, 27, "#ffa332", "#dc6727") + leaf + glint(34, 49)
orange += dot(63, 57, 3, "#e77b28") + dot(56, 64, 3, "#e77b28")

kiwi = round_fruit(50, 46, 31, "#db9953", "#995932") + dot(50, 46, 26, "#ace75b")
kiwi += dot(50, 46, 9, cream)
for i in range(8):
    angle = i*math.pi/4
    kiwi += dot(round(50+15*math.cos(angle)), round(46+15*math.sin(angle)), 2.5, "#40532c")
kiwi += glint(28, 41)

key = stroke("M43 57 L71 29 M58 42 L68 52 M70 30 L78 38", apricot, 12)
key += ring(34, 66, 15, apricot, 11) + stroke("M23 65 Q24 56 33 55 M47 51 L70 28", cream, 4)
exit_frame = box(7, 4, 86, 86, 24, apricot) + box(14, 11, 72, 72, 18, "#473642")
locked = exit_frame + stroke("M38 50 V40 A12 12 0 0 1 62 40 V50", cream, 7)
locked += box(29, 44, 42, 25, 7, cream) + dot(50, 56, 5, "#473642")
unlocked = exit_frame.replace(apricot, MINT).replace("#473642", "#18525a")
arrow = stroke("M30 47 H68 M52 30 L69 47 L52 64", "#d5ffef", 8)


def lens(color, diamond=False):
    glyph = dot(50, 50, 46, "#242a34")
    glyph += ring(50, 50, 43, color, 5)
    if diamond:
        glyph += stroke("M50 3 L97 50 L50 97 L3 50 Z", "#ffefce", 4)
    return glyph


def bezel():
    accents = stroke("M50 7 A43 43 0 0 1 80.4 19.6", "#ffffff", 5)
    accents += stroke("M85.2 25.3 L87.3 28.5 M89 32 L90.4 35.3", "#482744", 6)
    return "".join(f'<g transform="rotate({a} 50 50)">{accents}</g>'
                         for a in (0,120,240))


def aperture(color, opening):
    # The seam of each blade continues the edge of the hexagonal pupil.
    r = 10 + 24 * opening
    turn = math.pi/3
    offset = turn - math.asin(r*math.sin(turn)/37)

    def point(radius, angle):
        return f"{50+radius*math.cos(angle):.3f} {50+radius*math.sin(angle):.3f}"

    parts = []
    for i in range(6):
        a = turn*i + opening*0.64
        shape = (f"M{point(r,a)} L{point(37,a+offset)} A37 37 0 0 1 "
                 f"{point(37,a+offset+turn)} L{point(r,a+turn)} Z")
        parts.append(f'<path d="{shape}" fill="{color}" fill-opacity="{[.91,.73,.6][i%3]}" '
                     'stroke="#242a34" stroke-width="2.5" stroke-linejoin="round"/>')
    return "".join(parts) + bezel()


portal_colors = {"aqua": ice, "gold": apricot, "violet": lilac, "pink": "#ff92ce"}


# The cap travels nine units down into the socket. Share the gate's engraving.
diamond = "M36 45 L50 31 L64 45 L50 59 Z"
socket = wall_base("#624385")
plate = box(8, 5, 84, 79, 22, "#ba93f2") + box(13, 10, 74, 69, 17, "#564282")
plate += stroke("M34 47 L50 31 L66 47 L50 63 Z", "#281e4d", 10)
plate += stroke(diamond, "#eadbff", 7)
pressed = box(4, 1, 92, 83, 19, MINT) + box(10, 7, 80, 71, 13, "#215e5d")
pressed += fill(diamond, "#cdfff0") + stroke(diamond, MINT, 7)
switch = dot(50, 51, 42, "#624385") + dot(50, 45, 42, lilac) + dot(50, 45, 36, "#312849")
switch += stroke("M38 27 A22 22 0 1 0 62 27 M50 20 V43", lilac, 7)
door = wall_base("#624385") + box(3, 2, 94, 85, WALL_RADIUS, "#8668bd")
vertical_door = door + stroke("M21 25 V67 M79 25 V67 " + diamond, "#e5d7ff", 7)
door += stroke("M29 17 H71 M29 74 H71 " + diamond, "#e5d7ff", 7)
rock = dot(50, 48, 42, "#98846b") + dot(50, 43, 38, "#ecd3a8")
rock += fill("M16 45 L30 20 L53 11 L73 30 L77 62 L55 74 L34 64Z", "#d2b992")
rock += stroke("M35 44 H65 M50 29 V59", "#846d5c", 7)
trap_base = wall_base("#242335")
trap = trap_base + box(3, 2, 94, 85, WALL_RADIUS, "#303244") + stroke("M26 62 L38 40 L50 62 L62 40 L74 62", "#bc8b94", 5)
warning = trap.replace("#303244", "#543741").replace("#bc8b94", apricot)
active = trap_base + box(3, 2, 94, 85, WALL_RADIUS, "#802c45") + fill("M13 72 L33 23 L50 65 L67 23 L87 72Z", "#ff7a84")
patrol = fill("M50 7 L93 50 L50 93 L7 50Z", rose) + dot(50, 50, 23, "#581936")
patrol_arrow = stroke("M45 40 L56 50 L45 60", "#fff0e7", 7)
marks = dict(wall=tile, food=fruit, key=key, lock=locked, exit=unlocked + arrow,
             aqua=lens(ice), gold=lens(apricot), plate=plate,
             pressed=pressed, switch=switch, latched=switch.replace(lilac, MINT).replace("#624385", "#258879"),
             door=door, rock=rock, safe=trap, warning=warning, active=active, enemy=patrol,
             violet=lens(lilac, True), pink=lens("#ff92ce", True), bezel=bezel(), socket=socket)
for direction, angle in (("UP", -90), ("DOWN", 90), ("LEFT", 180)):
    marks["exit_" + direction] = unlocked + f'<g transform="rotate({angle} 50 47)">{arrow}</g>'

marks["vertical_door"] = vertical_door
marks["patrol_arrow"] = patrol_arrow

varieties = dict(banana=banana, grapes=grapes, melon=melon, berry=berry, cherries=cherries,
                 pear=pear, pineapple=pineapple, orange=orange, kiwi=kiwi)
marks.update(varieties)
# A cut log fills the same rounded footprint as a stone wall.
log = wall_base("#623d30")
log += stroke("M18 75 v10 M35 77 v13 M61 78 v10 M82 71 v13", "#986044", 5)
log += box(3, 2, 94, 79, WALL_RADIUS, "#996345") + box(9, 6, 82, 69, 17, "#dcab70")
log += box(11, 11, 78, 63, 16, "#c38a57")
log += stroke("M29 61 C9 45 24 19 49 19 C88 16 90 62 56 63 C25 65 25 30 49 31 C67 30 69 51 52 51 Q43 51 46 42", "#a56b45", 4)
log += stroke("M89 29 l-14 7 6 4", "#845038", 3)
moss = fill("M4 31 Q1 2 25 2 H54 Q54 14 41 15 Q36 29 22 24 Q17 36 4 31", "#427440")
moss += fill("M4 23 Q4 2 24 2 H53 Q48 10 35 10 Q28 22 18 17 Q12 25 4 23", "#91bf59")
moss += stroke("M13 11 l9 -4", "#c6df79", 4)
marks["stump"] = log + moss
marks["mossy_stump"] = log + '<g transform="translate(100 82) rotate(180)">' + moss + '</g>'

def bramble(light, dark):
    cluster = ""
    for x, y in [(50, 68), (39, 55), (61, 55), (30, 41), (50, 40), (70, 41)]:
        cluster += dot(x, y+3, 13, dark) + dot(x, y, 12, light) + dot(x-3, y-4, 3, cream)
    return cluster + fill("M50 32 Q28 30 24 12 Q44 9 50 26 Q55 9 77 11 Q70 30 50 32", "#b4ed65")

marks["raspberry"] = bramble("#ff5475", "#a52656")
marks["blueberries"] = leaf + fill("M50 30 Q24 26 22 9 Q45 6 50 30", "#b4ed65")
for x,y in [(33,43), (66,44), (48,64)]:
    marks["blueberries"] += round_fruit(x,y,18,"#92adff","#5351b3")
    marks["blueberries"] += move(x,y,fill("M0 -9 L4 -4 L10 -5 L7 1 L9 6 L2 5 L-2 9 L-4 3 L-9 0 L-3 -3", "#414699"))
    marks["blueberries"] += dot(x-9,y-9,4,cream)
marks["cloudberry"] = bramble("#ffb435", "#d96025")

# Keep static walls quieter than charges and powered mechanisms.
chip = wall_base("#24295a") + box(3, 2, 94, 85, WALL_RADIUS, "#626cc0")
chip += box(3, 6, 94, 81, WALL_RADIUS, "#394482")
chip += stroke("M23 35 H41 L60 54 H77", "#5663a7", 5)
marks["chip"] = chip + dot(23, 35, 5, "#5663a7")
for name, face, edge in [("ion", "#56eeff", "#1580bc"), ("plasma", "#ff68d9", "#a32397"),
                         ("spark", "#ffe574", "#f17c35")]:
    cell = "M50 10 L83 29 V65 L50 84 L17 65 V29 Z"
    marks[name] = layered(cell, face, edge) + fill("M52 19 L75 33 V61 L50 75 L25 61 V33 Z", "#272058")
    marks[name] += fill("M56 23 L32 51 H47 L42 71 L68 42 H53 Z", face)

# Branching coral on a submerged rock and a faceted sheet of ice.
reef = wall_base("#14435a") + box(3, 2, 94, 82, WALL_RADIUS, "#27758a")
reef += box(6, 8, 88, 73, 16, "#206378")
coral = "M49 71 V34 M49 51 Q25 51 25 33 V24 M49 59 Q73 59 73 42 V36 M49 42 Q61 42 61 25"
reef += stroke(coral, "#103f59", 14) + stroke(coral, "#60caba", 9)
reef += dot(25, 23, 5, "#b7f1d5") + dot(61, 24, 5, "#b7f1d5")
marks["coral"] = reef
iceberg = wall_base("#455799") + box(3, 2, 94, 82, WALL_RADIUS, "#a3defb")
iceberg += fill("M4 31 L33 10 L73 14 L96 35 V65 L73 83 H23 L4 64Z", "#738fdb")
iceberg += fill("M4 31 L33 10 L73 14 L55 43Z", "#c2edff")
iceberg += fill("M4 31 L55 43 L23 83 L4 64Z", "#90bef1")
iceberg += fill("M55 43 L96 35 L73 83 L23 83Z", "#6084c5")
iceberg += stroke("M16 34 L55 43 L77 39 M55 43 L40 61", "#d6faff", 3)
marks["ice"] = iceberg
for name, tint, base in [("guava", "#ff7884", "#be365e"), ("mango", "#ffbe52", "#d55e26"),
                         ("lime", "#b0ed61", "#5d982d")]:
    marks[name] = round_fruit(50, 54, 28, tint, base) + leaf + glint(34, 51)
for name, tint, base in [("frostberry", "#f993e8", "#a733a4"), ("snowberry", "#8df8ef", "#1f979b"),
                         ("sunberry", "#ffde6b", "#de8226")]:
    marks[name] = bramble(tint, base) + stroke("M28 33 L50 26 L72 33", "#edfaff", 5)

biomes = {
    "default": dict(background="#23152e", panel="#412443", soft="#e4bed0",
                    snake="#ffb998", shade="#e66c62", rim="#b96569", inset="#341c39", floor="#482744",
                    grid="#80506a", walls=["wall"], fruits=["food", *varieties]),
    "forest": dict(background="#081e19", panel="#16372f", soft="#b2cfc0",
                   snake="#ffda78", shade="#df9344", rim="#76a86b", inset="#10352d", floor="#194436",
                   grid="#48745a", walls=["stump", "mossy_stump"],
                   fruits=["raspberry", "blueberries", "cloudberry"]),
    "circuit": dict(background=DARK, panel="#1b2447", soft="#b1c3ef",
                    snake=MINT, shade="#41bbab", rim="#52d5ff", inset="#202555", floor="#101934",
                    grid="#475295", walls=["chip"], fruits=["ion", "plasma", "spark"]),
    "reef": dict(background="#071e32", panel="#103c50", soft="#accecf", snake="#ff93ac",
                 shade="#db446d", rim="#38b7b5", inset="#083a50", floor="#0b465e", grid="#27768a",
                 walls=["coral"], fruits=["guava", "mango", "lime"]),
    "glacier": dict(background="#191936", panel="#30335b", soft="#c5cef9", snake="#e0f9ff",
                    shade="#72bdf7", rim="#7898eb", inset="#222b56", floor="#303e75", grid="#5769a4",
                    walls=["ice"], fruits=["frostberry", "snowberry", "sunberry"]),
}

# Only recessed portals and parts drawn on top of a housing are flat.
overlays = {"bezel", "plate", "pressed", "patrol_arrow"}
for name in marks.keys() - portal_colors.keys() - overlays:
    marks[name] = shadow_of(marks[name]) + marks[name]


# Reuse the brand paths at the same scale in every HUD. The boot image stays fixed.
brand = (ROOT/"ui/brand/snake.svg").read_text().split("</defs>", 1)[1].split("</svg>")[0]
for biome, style in biomes.items():
    logo = brand.replace("#222320", style["background"]).replace("url(#scales)", style["snake"])
    logo = logo.replace("url(#shade)", style["shade"])
    marks["logo_" + biome] = f'<g transform="scale({100/256})">{logo}</g>'


def repeat_radial(part, count):
    return "".join(f'<g transform="rotate({360*i/count} 50 50)">{part}</g>' for i in range(count))


def forest_portal(color, alternate):
    # A vine winds around the pool. The second pair has four broad lobes.
    count = 4 if alternate else 6
    frame = dot(50, 50, 39, "#105044") + ring(50, 50, 38, "#95c969", 5)
    leaf = "M27 18 Q35 -1 61 5 Q52 24 27 18Z"
    frame += repeat_radial(fill(leaf, "#618e42") + stroke("M31 16 Q42 9 54 8", "#c9e879", 4), count)
    frame += ring(50, 50, 33, color, 3)
    petal = fill("M38 24 Q61 23 54 42 Q35 43 38 24Z", color)
    petal += stroke("M43 28 Q50 31 51 37", "#fff9d6", 3)
    return frame, petal, count


def circuit_portal(color, alternate):
    # Cut corners identify the first link, a diamond identifies the second.
    path = ("M50 3 L97 50 L50 97 L3 50Z" if alternate else
            "M30 8 H70 L92 30 V70 L70 92 H30 L8 70 V30Z")
    frame = fill(path, "#222c63") + stroke(path, color, 5)
    frame += repeat_radial(stroke("M50 5 V13" if alternate else "M39 8 H61", "#efffff", 5), 4)
    blade = fill("M36 25 L50 17 L64 25 V36 L50 29 L36 36Z", color)
    blade += stroke("M44 41 L50 38 L56 41", "#efffff", 3)
    return frame, blade, 4


# Append the flat layers after the raised marks so existing atlas slots stay fixed.
for biome, design in [("forest", forest_portal), ("circuit", circuit_portal)]:
    frames, blades, counts = [], [], []
    for name, color in portal_colors.items():
        frame, blade, count = design(color, name in ("violet", "pink"))
        key = biome + "_" + name
        marks[key], marks[key + "_blade"] = frame, blade
        frames.append(key)
        blades.append(key + "_blade")
        counts.append(count)
    biomes[biome].update(portals=frames, blades=blades, blade_counts=counts)


def portal(style, name, opening):
    if "portals" not in style:
        return marks[name] + aperture(portal_colors[name], opening)
    index = list(portal_colors).index(name)
    frame = marks[style["portals"][index]]
    blade = marks[style["blades"][index]]
    count = style["blade_counts"][index]
    scale = 1 - 0.74 * opening
    part = f'<g transform="translate(50 {50-24*opening}) scale({scale}) translate(-50 -50)">{blade}</g>'
    return frame + repeat_radial(part, count)


legend = {"#": "wall", "f": "food", "k": "key", "A": "aqua", "B": "gold",
          "C": "violet", "F": "pink", "S": "switch", "D": "door", "P": "plate", "b": "rock", "T": "safe"}


def compose(rows, route, locked_exit, exit_dir, loaded=False, fruit_start=0, wall_hit=False, biome="default"):
    style = biomes[biome]
    fruits = style["fruits"]
    walls = style["walls"]
    w, h = 100 * len(rows[0]), 100 * len(rows)
    hx, hy = next((row.index("H"), i) for i,row in enumerate(rows) if "H" in row)
    distances = {c: math.hypot(x-hx, y-hy) for y,row in enumerate(rows)
                 for x,c in enumerate(row) if c in "ABCF"}
    canvas = [box(-36, -36, w+72, h+72, 0, style["background"]), shadow_of(box(-17, -17, w+34, h+34, 38, DARK)),
              box(-14, -14, w+28, h+28, 35, style["rim"]), box(-10, -10, w+20, h+20, 31, style["inset"]),
              box(0, 0, w, h, 24, style["floor"])]
    for y, line in enumerate(rows):
        for x, c in enumerate(line):
            if x and y:
                canvas.append(dot(x*100, y*100, 3, style["grid"]))
            name = ("lock" if locked_exit else "exit") if c == "E" else legend.get(c)
            if name:
                if name == "wall":
                    name = walls[(x + y) % len(walls)]
                glyph = marks[name]
                if name == "food":
                    glyph = marks[fruits[fruit_start % len(fruits)]]
                    fruit_start += 1
                if name == "exit" and exit_dir != "RIGHT":
                    glyph = marks["exit_" + exit_dir]
                if c == "T":
                    glyph += "".join(dot(x, 16, 5, MINT) for x in (26, 42, 58, 74))
                if name == "plate":
                    glyph = marks["socket"] + glyph
                if c == "P" and loaded:
                    glyph = marks["socket"] + move(0, 9, marks["pressed"]) + marks["rock"]
                if c == "S" and loaded:
                    glyph = marks["latched"]
                if c == "D":
                    vertical = ("#" + line + "#")[x:x+3] == "#D#"
                    glyph = marks["vertical_door" if vertical else "door"]
                    if loaded:
                        glyph = stroke("M8 14 V86 M92 14 V86" if vertical else "M14 8 H86 M14 92 H86", MINT, 8)
                if name in portal_colors:
                    pair = "AB" if c in "AB" else "CF"
                    distance = min(distances[k] for k in pair)
                    u = max(0, min(1, (2.6-distance)/1.6))
                    glyph = portal(style, name, u*u*(3-2*u))
                canvas.append(move(x*100, y*100, glyph))
            if c == "H":
                head = (x, y)
    if route:
        path = "M" + " L".join(f"{x*100+50} {y*100+50}" for x,y in route)
        canvas.append(stroke(path, "#824458", 4))
        x, y = route[0]
        angle = {(1,0):0, (-1,0):180, (0,1):90, (0,-1):270}[(route[1][0]-x, route[1][1]-y)]
        canvas.append(move(x*100, y*100, marks["enemy"] + f'<g transform="rotate({angle} 50 50)">{patrol_arrow}</g>'))
    x, y = head
    tail = {(i,j) for j,line in enumerate(rows) for i,c in enumerate(line) if c == 'o'}
    segment = head
    d = "M50 50"
    while tail:
        segment = next(p for p in tail if abs(p[0]-segment[0])+abs(p[1]-segment[1]) == 1)
        tail.remove(segment)
        d += f" L{50+(segment[0]-x)*100} {50+(segment[1]-y)*100}"
    snake = stroke(d, style["shade"], 64)
    snake += move(0, -5, stroke(d, style["snake"], 56))
    snake += dot(50, 50, 39, style["shade"]) + dot(50, 46, 37, style["snake"])
    snake = shadow_of(snake) + snake
    for eye in [31, 62]:
        if wall_hit:
            snake += move(50, eye, stroke("M-6 -6 L6 6 M-6 6 L6 -6", DARK, 5))
        else:
            snake += dot(63, eye, 10, DARK) + dot(66, eye-3, 3, "#ffffff")
    if wall_hit:
        danger = "#ff5871"
        snake += ring(100, 50, 43, danger, 7) + stroke("M86 36 L114 64 M86 64 L114 36", danger, 7)
    canvas.append(move(x*100, y*100, snake))
    return image(w+72, h+72, move(36, 36, "\n".join(canvas)))


def atlas():
    # 14-unit gutters keep adjacent glyphs separate in the phone-sized mips.
    return image(640, 128 * math.ceil(len(marks) / 5), "\n".join(move(i%5*128+14, i//5*128+14, glyph)
                                     for i,glyph in enumerate(marks.values())))


def biome_script():
    names = list(marks)
    lines = ["# Generated by art/compose.py --atlas alongside marks.svg.", "extends RefCounted", "",
             f'const SHADOW := Color(Color("{SHADOW_INK}"), {SHADOW_OPACITY})',
             f'const DROP := Vector2(0, {SHADOW_DROP})', "", "const DATA := {"]
    for name, style in biomes.items():
        lines.append(f'\t"{name}": {{')
        lines.append(f'\t\t"logo": {names.index("logo_" + name)},')
        for key, value in style.items():
            if key == "blade_counts":
                literal = value
            elif isinstance(value, list):
                literal = [names.index(mark) for mark in value]
            else:
                literal = f'Color("{value}")'
            lines.append(f'\t\t"{key}": {literal},')
        lines.append("\t},")
    return "\n".join([*lines, "}", ""])


if __name__ == "__main__":
    if not (0 <= SHADOW_DROP <= 7 and 0 <= SHADOW_OPACITY <= 1):
        sys.exit("Shadow drop must fit the wall's 7-unit clearance and opacity must be 0–1.")
    if "--check" in sys.argv:
        for filename, expected in (("marks.svg", atlas()), ("biomes.gd", biome_script())):
            if (ROOT/"presentation"/filename).read_text() != expected:
                sys.exit(f"Stale {filename}. Inspect the maps, then run python3 art/compose.py --atlas")
        sys.exit(0)
    classic = (ROOT/"levels/classic.gd").read_text()
    arena = ast.literal_eval(re.search(r"const ROWS := (\[.*?\])", classic, re.S)[1])
    for biome in biomes:
        filename = "classic.svg" if biome == "default" else f"classic-{biome}.svg"
        (HERE/filename).write_text(compose(arena, [], False, None, biome=biome))
    source = (ROOT/"levels/catalog.gd").read_text()
    boards = re.split(r'"title"\s*:', source)[1:]
    counts = {}
    for i, data in enumerate(boards):
        rows = ast.literal_eval(re.search(r'"rows"\s*:\s*(\[.*?\])', data, re.S)[1])
        route = re.search(r'"patrol"\s*:\s*\[(.*?)\]', data, re.S)
        path = [(int(x),int(y)) for x,y in re.findall(r'Vector2i\((\d+),\s*(\d+)\)', route[1])] if route else []
        direction = re.search(r'"exit_dir"\s*:\s*Vector2i\.(UP|DOWN|LEFT|RIGHT)', data)[1]
        locked_exit = any("k" in line for line in rows) or '"require_food": true' in data
        offset = re.search(r'"fruit_start": (\d+)', data)
        start = int(offset[1]) if offset else 0
        selection = re.search(r'"biome": "([^"]+)"', data)
        biome = selection[1] if selection else "default"
        counts[biome] = counts.get(biome, 0) + 1
        stem = ("" if biome == "default" else biome + "-") + f"{counts[biome]:02}"
        fruits = biomes[biome]["fruits"]
        svg = compose(rows, path, locked_exit, direction, fruit_start=start, biome=biome)
        count = "".join(rows).count("f")
        if count:
            (HERE/"fruit").mkdir(exist_ok=True)
            for attempt in range(1, math.ceil(len(fruits)/count)):
                study = compose(rows, path, locked_exit, direction, fruit_start=start+attempt*count, biome=biome)
                (HERE/"fruit"/f"{stem}-{attempt}.svg").write_text(study)
        if locked_exit:
            opened = [line.replace("k", ".").replace("f", ".") for line in rows]
            (HERE/"open-exits").mkdir(exist_ok=True)
            (HERE/"open-exits"/f"{stem}.svg").write_text(compose(opened, path, False, direction, biome=biome))
        (HERE/"maps"/f"{stem}.svg").write_text(svg)
        if i == 1:
            # Lock & Key, straight into the central wall on tick three.
            hit = [row.replace(".ooH..#", "...ooH#") for row in rows]
            (HERE/"wall-hit.svg").write_text(compose(hit, path, locked_exit, direction, wall_hit=True, biome=biome))
        if "ooHb.P" in "".join(rows):
            # Heavy Lifting, after two rightward pushes.
            pushed = [row.replace("ooHb.P", "..ooHP") for row in rows]
            (HERE/"plate-loaded.svg").write_text(compose(pushed, path, False, direction, loaded=True, biome=biome))
        if any("#D#" in row for row in rows):
            (HERE/f"gate-open-{stem}.svg").write_text(compose(rows, path, locked_exit, direction, loaded=True, biome=biome))
        if i == 2:
            # Show the second supported portal pair in the same crossing study.
            alternate = [line.translate(str.maketrans("AB", "CF")) for line in rows]
            (HERE/"portal-pair-study.svg").write_text(compose(alternate, path, False, direction, biome=biome))
    print("Composed", len(boards), "maps")
    if "--atlas" in sys.argv and boards:
        (ROOT/"presentation/marks.svg").write_text(atlas())
        (ROOT/"presentation/biomes.gd").write_text(biome_script())
