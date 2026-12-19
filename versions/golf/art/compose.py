"""Golf's full-map vector source. Run with --atlas only after composing the boards."""
import ast
import math
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
MINT = "#7df6cd"
DARK = "#0b1424"
FLOOR = "#192b41"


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
tile = box(3, 8, 94, 91, 19, "#0e1d30") + box(3, 2, 94, 91, 19, "#344965")
tile += box(3, 2, 94, 81, 19, "#627d98") + box(3, 6, 94, 81, 19, "#465f7d")
tile += stroke("M20 14 H44", "#58718c", 4)
fruit = dot(50, 60, 29, "#102032") + dot(50, 54, 29, "#d54743") + dot(50, 51, 27, "#ff7758")
fruit += fill("M49 29 Q48 7 75 8 Q69 29 49 29", MINT) + stroke("M34 49 Q35 42 42 39", cream, 5)
# Each silhouette has a dark foot and a small highlight for phone sizes.
leaf = fill("M48 28 Q50 5 76 10 Q68 29 48 28", "#8be678")


def layered(path, color, shade):
    return move(0, 8, fill(path, "#102032")) + move(0, 4, fill(path, shade)) + fill(path, color)


banana = layered("M15 62 Q62 75 72 18 L82 20 Q87 61 56 75 Q30 85 15 62Z", "#ffda52", "#e58a2b")
banana += stroke("M31 69 Q61 72 73 40", cream, 5) + stroke("M77 21 L78 15", "#ba7836", 9)
grapes = leaf + stroke("M45 15 L52 34", "#82d684", 6)
for x,y in [(50,73),(38,55),(62,55),(27,36),(73,36),(50,34)]:
    grapes += dot(x,y+4,15,"#613a9c") + dot(x,y,14,"#bc85ff") + dot(x-4,y-5,4,"#f1deff")
melon = layered("M10 39 L90 39 A40 40 0 0 1 10 39Z", "#51d68c", "#239477")
melon += fill("M17 39 H83 A33 33 0 0 1 17 39Z", "#ebffb3")
melon += fill("M22 39 H78 A28 28 0 0 1 22 39Z", "#ff5169")
melon += "".join(dot(x,y,3,"#402439") for x,y in [(37,49),(50,56),(63,49)])
berry = layered("M50 80 C33 77 1 23 39 25 L61 25 C99 23 67 77 50 80Z", "#ff4866", "#bb2e55")
berry += fill("M50 24 Q38 12 24 19 L38 29 L30 36 L47 33 L53 41 L59 31 L76 33 Q69 19 57 22 L60 11 L50 10Z", "#81de78")
berry += "".join(dot(x,y,3,cream) for x,y in [(34,45),(48,52),(65,44),(55,64),(38,60)])
cherries = stroke("M29 57 Q48 41 54 17 Q67 31 68 61", "#78cb75", 6) + leaf
for x,y in [(69,62),(31,56)]:
    cherries += dot(x,y+6,20,"#8b244d") + dot(x,y,20,"#fc365d") + dot(x-6,y-6,5,"#ffe1cf")
pear = layered("M50 21 C68 21 59 35 73 47 C106 94 -6 94 27 47 C41 35 32 21 50 21Z", "#bfe453", "#74a338")
pear += stroke("M50 23 L47 12", "#b88a45", 6) + leaf + stroke("M35 54 L32 61", cream, 6)
pineapple = fill("M44 40 Q27 34 19 15 Q35 15 43 23 L50 4 L58 23 Q68 13 82 15 Q73 32 57 40Z", "#60db94")
pineapple += box(24,35,52,55,22,"#c27b30") + box(24,30,52,55,22,"#ffc642")
pineapple += stroke("M32 47 L61 76 M45 39 L69 63 M32 63 L56 39 M40 76 L68 48", "#e98c27", 4)
orange = dot(50,56,33,"#d86627") + dot(50,51,32,"#ff9c32") + leaf
orange += stroke("M29 50 Q30 39 39 35", "#ffe4a3", 6) + dot(64,57,3,"#df6d25") + dot(58,65,3,"#df6d25")
kiwi = dot(50,53,37,"#976242") + dot(50,48,36,"#d59755") + dot(50,48,30,"#a5e944") + dot(50,48,11,"#fff7bf")
for i in range(8):
    kiwi += dot(round(50+18*math.cos(i*math.pi/4)), round(48+18*math.sin(i*math.pi/4)), 3, "#324634")

key = stroke("M43 57 L71 29 M58 42 L68 52 M70 30 L78 38", apricot, 12)
key += ring(34, 66, 15, apricot, 11) + stroke("M23 65 Q24 56 33 55 M47 51 L70 28", cream, 4)
exit_frame = box(7, 10, 86, 86, 24, DARK) + box(7, 4, 86, 86, 24, apricot) + box(14, 11, 72, 72, 18, "#473642")
locked = exit_frame + stroke("M38 50 V40 A12 12 0 0 1 62 40 V50", cream, 7)
locked += box(29, 44, 42, 25, 7, cream) + dot(50, 56, 5, "#473642")
unlocked = exit_frame.replace(apricot, MINT).replace("#473642", "#18525a")
arrow = stroke("M30 47 H68 M52 30 L69 47 L52 64", "#d5ffef", 8)


def lens(color, diamond=False):
    glyph = dot(50, 53, 47, "#081121") + dot(50, 50, 46, "#050c19")
    glyph += ring(50, 50, 43, color, 5)
    if diamond:
        glyph += stroke("M50 3 L97 50 L50 97 L3 50 Z", "#ffefce", 4)
    return glyph


def bezel():
    accents = stroke("M50 7 A43 43 0 0 1 80.4 19.6", "#ffffff", 5)
    accents += stroke("M85.2 25.3 L87.3 28.5 M89 32 L90.4 35.3", "#192b41", 6)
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
                     'stroke="#050c19" stroke-width="2.5" stroke-linejoin="round"/>')
    return "".join(parts) + bezel()


portal_colors = {"aqua": ice, "gold": apricot, "violet": lilac, "pink": "#ff92ce"}


# The cap travels nine units down into the socket. Share the gate's engraving.
diamond = "M36 45 L50 31 L64 45 L50 59 Z"
socket = box(3, 9, 94, 88, 25, "#0b1528") + box(8, 13, 84, 79, 22, "#624385")
plate = box(8, 5, 84, 79, 22, "#ba93f2") + box(13, 10, 74, 69, 17, "#564282")
plate += stroke("M34 47 L50 31 L66 47 L50 63 Z", "#281e4d", 10)
plate += stroke(diamond, "#eadbff", 7)
pressed = box(4, 3, 92, 83, 24, MINT) + box(10, 9, 80, 71, 18, "#215e5d")
pressed += fill(diamond, "#cdfff0") + stroke(diamond, MINT, 7)
switch = dot(50, 50, 41, "#312849") + ring(50, 50, 39, lilac, 5)
switch += stroke("M38 32 A22 22 0 1 0 62 32 M50 25 V48", lilac, 7)
door = box(3, 3, 94, 94, 15, "#372d50") + box(3, 3, 94, 86, 15, "#8668bd")
vertical_door = door + stroke("M21 25 V67 M79 25 V67 " + diamond, "#e5d7ff", 7)
door += stroke("M29 17 H71 M29 74 H71 " + diamond, "#e5d7ff", 7)
rock = dot(50, 55, 42, DARK) + dot(50, 48, 42, "#98846b") + dot(50, 43, 38, "#ecd3a8")
rock += fill("M16 45 L30 20 L53 11 L73 30 L77 62 L55 74 L34 64Z", "#d2b992")
rock += stroke("M35 44 H65 M50 29 V59", "#846d5c", 7)
trap = box(7, 7, 86, 86, 18, "#303244") + stroke("M26 62 L38 40 L50 62 L62 40 L74 62", "#bc8b94", 5)
warning = trap.replace("#303244", "#543741").replace("#bc8b94", apricot)
active = box(6, 6, 88, 88, 18, "#802c45") + fill("M13 72 L33 23 L50 65 L67 23 L87 72Z", "#ff7a84")
patrol = fill("M50 5 L94 50 L50 95 L6 50Z", rose) + dot(50, 50, 23, "#581936")
patrol += stroke("M45 40 L56 50 L45 60", "#fff0e7", 7)
marks = dict(wall=tile, food=fruit, key=key, lock=locked, exit=unlocked + arrow,
             aqua=lens(ice), gold=lens(apricot), plate=plate,
             pressed=pressed, switch=switch, latched=switch.replace(lilac, MINT),
             door=door, rock=rock, safe=trap, warning=warning, active=active, enemy=patrol,
             violet=lens(lilac, True), pink=lens("#ff92ce", True), bezel=bezel(), socket=socket)
for direction, angle in (("UP", -90), ("DOWN", 90), ("LEFT", 180)):
    marks["exit_" + direction] = unlocked + f'<g transform="rotate({angle} 50 47)">{arrow}</g>'

marks["vertical_door"] = vertical_door

varieties = dict(banana=banana, grapes=grapes, melon=melon, berry=berry, cherries=cherries,
                 pear=pear, pineapple=pineapple, orange=orange, kiwi=kiwi)
marks.update(varieties)
fruits = [fruit, *varieties.values()]

legend = {"#": "wall", "f": "food", "k": "key", "A": "aqua", "B": "gold",
          "C": "violet", "F": "pink", "S": "switch", "D": "door", "P": "plate", "b": "rock", "T": "safe"}


def compose(rows, route, locked_exit, exit_dir, loaded=False, fruit_start=0, wall_hit=False):
    w, h = 100 * len(rows[0]), 100 * len(rows)
    hx, hy = next((row.index("H"), i) for i,row in enumerate(rows) if "H" in row)
    distances = {c: math.hypot(x-hx, y-hy) for y,row in enumerate(rows)
                 for x,c in enumerate(row) if c in "ABCF"}
    canvas = [box(-36, -36, w+72, h+72, 0, DARK), box(-17, -12, w+34, h+34, 38, "#060e1c"),
              box(-14, -14, w+28, h+28, 35, "#39526c"), box(-10, -10, w+20, h+20, 31, "#132236"),
              box(0, 0, w, h, 24, FLOOR)]
    for y, line in enumerate(rows):
        for x, c in enumerate(line):
            if x and y:
                canvas.append(dot(x*100, y*100, 3, "#3c526b"))
            name = ("lock" if locked_exit else "exit") if c == "E" else legend.get(c)
            if name:
                glyph = marks[name]
                if name == "food":
                    glyph = fruits[fruit_start % len(fruits)]
                    fruit_start += 1
                if name == "exit" and exit_dir != "RIGHT":
                    glyph = marks["exit_" + exit_dir]
                if c == "T":
                    glyph += "".join(dot(x, 16, 5, MINT) for x in (26, 42, 58, 74))
                if name == "plate":
                    glyph = socket + glyph
                if c == "P" and loaded:
                    glyph = socket + move(0, 9, pressed) + rock
                if c == "S" and loaded:
                    glyph = marks["latched"]
                if c == "D":
                    vertical = line[x-1:x+2] == "#D#"
                    glyph = vertical_door if vertical else door
                    if loaded:
                        glyph = stroke("M8 14 V86 M92 14 V86" if vertical else "M14 8 H86 M14 92 H86", MINT, 8)
                if name in portal_colors:
                    pair = "AB" if c in "AB" else "CF"
                    distance = min(distances[k] for k in pair)
                    u = max(0, min(1, (2.6-distance)/1.6))
                    glyph += aperture(portal_colors[name], u*u*(3-2*u))
                canvas.append(move(x*100, y*100, glyph))
            if c == "H":
                head = (x, y)
    if route:
        path = "M" + " L".join(f"{x*100+50} {y*100+50}" for x,y in route)
        canvas.append(stroke(path, "#824458", 4))
        x, y = route[0]
        angle = {(1,0):0, (-1,0):180, (0,1):90, (0,-1):270}[(route[1][0]-x, route[1][1]-y)]
        canvas.append(move(x*100, y*100, f'<g transform="rotate({angle} 50 50)">{patrol}</g>'))
    x, y = head
    tail = {(i,j) for j,line in enumerate(rows) for i,c in enumerate(line) if c == 'o'}
    segment = head
    d = "M50 50"
    while tail:
        segment = next(p for p in tail if abs(p[0]-segment[0])+abs(p[1]-segment[1]) == 1)
        tail.remove(segment)
        d += f" L{50+(segment[0]-x)*100} {50+(segment[1]-y)*100}"
    snake = stroke(d, "#103140", 67) + stroke(d, "#41bbab", 64)
    snake += move(0, -5, stroke(d, MINT, 56))
    snake += dot(50, 50, 39, "#40b9a5") + dot(50, 46, 37, MINT)
    for eye in [31, 62]:
        if wall_hit:
            snake += move(50, eye, stroke("M-6 -6 L6 6 M-6 6 L6 -6", DARK, 5))
        else:
            snake += dot(63, eye, 10, DARK) + dot(66, eye-3, 3, "#ffffff")
    if wall_hit:
        snake += ring(100, 50, 43, "#ff5871", 7) + stroke("M86 36 L114 64 M86 64 L114 36", "#ffffff", 7)
    canvas.append(move(x*100, y*100, snake))
    return image(w+72, h+72, move(36, 36, "\n".join(canvas)))


def atlas():
    # 14-unit gutters keep adjacent glyphs separate in the phone-sized mips.
    return image(640, 128 * math.ceil(len(marks) / 5), "\n".join(move(i%5*128+14, i//5*128+14, glyph)
                                     for i,glyph in enumerate(marks.values())))


if __name__ == "__main__":
    classic = (ROOT/"levels/classic.gd").read_text()
    arena = ast.literal_eval(re.search(r"const ROWS := (\[.*?\])", classic, re.S)[1])
    (HERE/"classic.svg").write_text(compose(arena, [], False, None))
    source = (ROOT/"levels/catalog.gd").read_text()
    boards = re.split(r'"title"\s*:', source)[1:]
    for i, data in enumerate(boards):
        rows = ast.literal_eval(re.search(r'"rows"\s*:\s*(\[.*?\])', data, re.S)[1])
        route = re.search(r'"patrol"\s*:\s*\[(.*?)\]', data, re.S)
        path = [(int(x),int(y)) for x,y in re.findall(r'Vector2i\((\d+),\s*(\d+)\)', route[1])] if route else []
        direction = re.search(r'"exit_dir"\s*:\s*Vector2i\.(UP|DOWN|LEFT|RIGHT)', data)[1]
        locked_exit = any("k" in line for line in rows) or '"require_food": true' in data
        offset = re.search(r'"fruit_start": (\d+)', data)
        start = int(offset[1]) if offset else 0
        svg = compose(rows, path, locked_exit, direction, fruit_start=start)
        count = "".join(rows).count("f")
        if count:
            (HERE/"fruit").mkdir(exist_ok=True)
            for attempt in range(1, math.ceil(len(fruits)/count)):
                study = compose(rows, path, locked_exit, direction, fruit_start=start+attempt*count)
                (HERE/"fruit"/f"{i+1:02}-{attempt}.svg").write_text(study)
        if locked_exit:
            opened = [line.replace("k", ".").replace("f", ".") for line in rows]
            (HERE/"open-exits").mkdir(exist_ok=True)
            (HERE/"open-exits"/f"{i+1:02}.svg").write_text(compose(opened, path, False, direction))
        (HERE/"maps"/f"{i+1:02}.svg").write_text(svg)
        if i == 1:
            # Lock & Key, straight into the central wall on tick three.
            hit = [row.replace(".ooH..#", "...ooH#") for row in rows]
            (HERE/"wall-hit.svg").write_text(compose(hit, path, locked_exit, direction, wall_hit=True))
        if "ooHb.P" in "".join(rows):
            # Heavy Lifting, after two rightward pushes.
            pushed = [row.replace("ooHb.P", "..ooHP") for row in rows]
            (HERE/"plate-loaded.svg").write_text(compose(pushed, path, False, direction, loaded=True))
        if any("#D#" in row for row in rows):
            (HERE/f"gate-open-{i+1:02}.svg").write_text(compose(rows, path, locked_exit, direction, loaded=True))
        if i == 2:
            # Show the second supported portal pair in the same crossing study.
            alternate = [line.translate(str.maketrans("AB", "CF")) for line in rows]
            (HERE/"portal-pair-study.svg").write_text(compose(alternate, path, False, direction))
    print("Composed", len(boards), "maps")
    if "--atlas" in sys.argv and boards:
        (ROOT/"presentation/marks.svg").write_text(atlas())
