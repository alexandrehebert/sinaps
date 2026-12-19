"""Golf's full-map vector source. Run with --atlas only after composing the boards."""
import ast
import math
import re
import sys
from pathlib import Path

from shapes import (SHADOW_INK, SHADOW_OPACITY, SHADOW_DROP, MINT, DARK,
                    box, dot, ring, stroke, fill, move, image, oval)
from terrain import terrain, single

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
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

# At a 30px cell the rim is 1.8px and the main mark is 2.4px.
RIM = 6
SIGN = 8
KEY = "#ffc256"
POWER = lilac
CURRENT = "#75e1ff"
SAFE = "#c397a5"
arrow = stroke("M30 47 H68 M52 30 L69 47 L52 64", MINT, SIGN)


portal_colors = {"cyan": "#42f5ff", "orange": apricot}


# Share the diamond between the puck, socket and gate.
diamond = "M37 47 L50 34 L63 47 L50 60 Z"
patrol_arrow = stroke("M45 40 L56 50 L45 60", "#fff0e7", 7)
# Reserve the board enum in order. The themed layers below fill the empty slots.
slots = ("wall food key lock exit plate pressed switch latched door rock safe "
         "warning active enemy socket exit_UP exit_DOWN exit_LEFT "
         "vertical_door patrol_arrow")
marks = dict.fromkeys(slots.split(), "")
marks.update(food=fruit, patrol_arrow=patrol_arrow)

varieties = dict(banana=banana, grapes=grapes, melon=melon, berry=berry, cherries=cherries,
                 pear=pear, pineapple=pineapple, orange=orange, kiwi=kiwi)
marks.update(varieties)
marks["stump"] = marks["mossy_stump"] = ""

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

marks["chip"] = ""
for name, face, edge in [("ion", "#56eeff", "#1580bc"), ("plasma", "#ff68d9", "#a32397"),
                         ("spark", "#ffe574", "#f17c35")]:
    cell = "M50 10 L83 29 V65 L50 84 L17 65 V29 Z"
    marks[name] = layered(cell, face, edge) + fill("M52 19 L75 33 V61 L50 75 L25 61 V33 Z", "#272058")
    marks[name] += fill("M56 23 L32 51 H47 L42 71 L68 42 H53 Z", face)

marks["coral"] = marks["ice"] = ""
for name, tint, base in [("guava", "#ff7884", "#be365e"), ("mango", "#ffbe52", "#d55e26"),
                         ("lime", "#b0ed61", "#5d982d")]:
    marks[name] = round_fruit(50, 54, 28, tint, base) + leaf + glint(34, 51)
for name, tint, base in [("frostberry", "#f993e8", "#a733a4"), ("snowberry", "#8df8ef", "#1f979b"),
                         ("sunberry", "#ffde6b", "#de8226")]:
    marks[name] = bramble(tint, base) + stroke("M28 33 L50 26 L72 33", "#edfaff", 5)

biomes = {
    "default": dict(background="#23152e", panel="#412443", soft="#e4bed0",
                    snake="#ffb998", shade="#e66c62", rim="#b96569", inset="#341c39", floor="#482744",
                    grid="#80506a", walls=["wall"], fruits=["food", *varieties, "fig", "cactus"]),
    "forest": dict(background="#081e19", panel="#16372f", soft="#b2cfc0",
                   snake="#ffda78", shade="#df9344", rim="#76a86b", inset="#10352d", floor="#194436",
                   grid="#48745a", walls=["stump", "mossy_stump"],
                   fruits=["raspberry", "blueberries", "cloudberry", "acorn", "mushroom", "plum",
                    "hazel", "apple", "fern", "honey", "blossom", "mulberry"]),
    "circuit": dict(background=DARK, panel="#1b2447", soft="#b1c3ef",
                    snake=MINT, shade="#41bbab", rim="#52d5ff", inset="#202555", floor="#101934",
                    grid="#475295", walls=["chip"], fruits=["ion", "plasma", "spark", "capacitor", "atom", "diode",
                    "coil", "cpu", "pulse", "fuse", "bit", "sun"]),
    "reef": dict(background="#071e32", panel="#103c50", soft="#accecf", snake="#ff93ac",
                 shade="#db446d", rim="#38b7b5", inset="#083a50", floor="#0b465e", grid="#27768a",
                 walls=["coral"], fruits=["guava", "mango", "lime", "starfish", "pearl", "kelp",
                    "shell", "nautilus", "bubble", "anemone", "sea_grapes", "fin"]),
    "volcano": dict(background="#21131e", panel="#482533", soft="#ffd2b8", snake="#ffda56",
                    shade="#ff712c", rim="#e26543", inset="#321823", floor="#422331", grid="#844356",
                    walls=["basalt"], fruits=[f"ember_{i}" for i in range(12)]),
    "glacier": dict(background="#191936", panel="#30335b", soft="#c5cef9", snake="#e0f9ff",
                    shade="#72bdf7", rim="#7898eb", inset="#222b56", floor="#303e75", grid="#5769a4",
                    walls=["ice"], fruits=["frostberry", "snowberry", "sunberry", "flake", "prism", "lantern",
                    "pine", "aurora", "icepop", "crystal", "snowcap", "moon"]),
}

# Extra harvests. Keep each silhouette legible at a 30-pixel cell size.
def radial(part, count, x=50, y=50):
    return "".join(f'<g transform="rotate({360*i/count} {x} {y})">{part}</g>' for i in range(count))


marks["fig"] = layered("M49 12 Q55 30 72 41 C101 92 0 92 28 41Z", "#ff86bc", "#ba4665")
marks["fig"] += fill("M49 27 Q84 75 50 71 Q17 74 49 27Z", "#ffcd76") + leaf
marks["fig"] += radial(dot(50, 48, 3, "#d64450"), 5, 50, 56)
marks["cactus"] = layered("M28 22 Q50 14 72 22 Q83 76 50 80 Q18 76 28 22", "#a4e660", "#43865f")
marks["cactus"] += stroke("M36 42 h4 M56 53 h4 M42 64 h4", "#467f44", 5)
marks["cactus"] += fill("M50 29 Q28 30 30 10 L44 16 L51 5 L59 16 L71 10 Q70 30 50 29", "#ff7197")

marks["acorn"] = layered("M24 41 Q50 22 76 41 Q74 71 50 82 Q24 72 24 41", "#ffbd68", "#bb6534")
marks["acorn"] += stroke("M48 30 Q48 12 62 10", "#d1844a", 8)
marks["acorn"] += layered("M17 42 Q19 19 50 19 Q81 19 83 42 Q50 51 17 42", "#b5e360", "#579b54") + glint(37,65)
marks["mushroom"] = box(35, 42, 30, 40, 12, "#ffdf98")
marks["mushroom"] += layered("M11 51 Q15 11 50 11 Q85 11 89 51 Q52 63 11 51Z", "#ff6872", "#c94354")
marks["mushroom"] += dot(31,39,7,cream) + dot(53,24,8,cream) + dot(70,43,5,cream)
marks["plum"] = round_fruit(49,51,30,"#c897ff","#9254ca") + leaf + glint(31,51)
marks["plum"] += stroke("M51 33 Q65 53 53 70", "#9254ca", 5)

marks["capacitor"] = box(40, 8, 20, 12, 3, "#ffed9b") + box(25,17,50,65,10,"#ffb451")
marks["capacitor"] += box(31,23,38,53,6,"#422c5e") + stroke("M40 36 H60 M40 49 H60 M40 62 H60","#fff69a",7)
marks["atom"] = dot(50,50,11,"#fff196") + radial('<ellipse cx="50" cy="50" rx="16" ry="37" stroke="#69ffb5" stroke-width="5" fill="none"/>',3)
marks["diode"] = layered("M50 9 L89 47 L50 85 L11 47Z","#ff80c3","#9f338e")
marks["diode"] += fill("M25 47 L50 22 L75 47 L50 72Z","#302459") + stroke("M45 36 L58 47 L45 58",cream,SIGN)

marks["starfish"] = layered("M50 7 L61 34 L92 38 L69 57 L76 85 L50 69 L24 85 L31 57 L8 38 L39 34Z","#ffc157","#e96642")
marks["starfish"] += radial(dot(50,31,4,cream),5) + dot(50,50,7,"#ff8145")
marks["pearl"] = layered("M11 45 Q50 66 89 45 Q81 85 50 82 Q19 85 11 45Z","#ff78ae","#ae438f")
marks["pearl"] += round_fruit(50,39,24,"#fcf1ff","#b9a1f8") + dot(41,30,7,"#ffffff")
marks["kelp"] = stroke("M47 80 C83 43 21 46 49 16 M41 71 Q15 57 24 34 M60 66 Q86 50 76 29","#95e55d",12)
marks["kelp"] += dot(49,16,7,"#edff8f") + dot(24,34,6,"#edff8f")

marks["flake"] = radial(stroke("M50 50 V14 M39 24 L50 34 L61 24","#91fff7",6),6) + dot(50,50,9,"#ffffff")
marks["prism"] = layered("M12 37 L30 15 H70 L88 37 L50 82Z","#ff99df","#b64fa7")
marks["prism"] += fill("M12 37 L50 82 L35 37Z","#dd54a6") + fill("M35 37 L50 15 L65 37Z",cream)
marks["prism"] += stroke("M20 37 H80 L50 79","#ffd7fa",4)
marks["lantern"] = radial(fill("M50 46 L29 24 L50 9 L71 24Z","#ffad49"),4)
marks["lantern"] += dot(50,50,21,"#fff5ab") + dot(50,50,11,"#ffb04a")

# Only recessed portals and parts drawn on top of a housing are flat.
overlays = {"patrol_arrow"}
for name in marks.keys() - overlays:
    if marks[name]:
        marks[name] = shadow_of(marks[name]) + marks[name]


# Reuse the brand paths at the same scale in every HUD. The boot image stays fixed.
brand = (ROOT/"ui/brand/snake.svg").read_text().split("</defs>", 1)[1].split("</svg>")[0]
for biome, style in biomes.items():
    logo = brand.replace("#191f15", style["background"]).replace("url(#scales)", style["snake"])
    logo = logo.replace("url(#shade)", style["shade"])
    marks["logo_" + biome] = f'<g transform="scale({100/256})">{logo}</g>'


# Each material has a dark enamel face and a muted stone accent. Keep
# interaction colors separate so a lit control reads the same on every floor.
materials = {
    "default": ("#412135", "#eda077"),
    "forest": ("#183127", "#d3ad73"),
    "circuit": ("#1a2144", "#8b9df5"),
    "reef": ("#0c3045", "#71cabc"),
    "volcano": ("#341c2d", "#ff9e62"),
    "glacier": ("#22294c", "#a2cbf6"),
}


def devices(name):
    base, stone = materials[name]
    gold, power = KEY, POWER
    if name == "default":
        edge = "M22 5 H78 Q94 5 94 21 V74 Q94 88 78 88 H22 Q6 88 6 74 V21 Q6 5 22 5Z"
        accent = stroke("M15 54 Q20 51 24 52", stone, 5)
        bow = ring(32,65,16,gold,10) + radial(stroke("M32 40 V45",gold,5),6,32,65)
        teeth = "M13 73 L33 28 L50 63 L67 28 L87 73Z"
    elif name == "forest":
        edge = "M6 23 Q10 5 48 6 Q92 2 94 26 L91 72 Q88 90 49 87 Q7 91 7 68Z"
        accent = fill("M15 57 Q12 43 25 39 Q26 51 15 57Z", stone)
        bow = stroke("M46 51 Q48 84 13 82 Q9 47 46 51Z",gold,9) + fill("M54 42 Q40 31 43 18 Q61 24 54 42",gold)
        teeth = "M12 73 Q30 55 28 27 Q46 38 50 63 Q54 38 72 27 Q70 55 88 73Z"
    elif name == "circuit":
        edge = "M22 5 H78 L94 21 V72 L78 88 H22 L6 72 V21Z"
        accent = stroke("M15 53 V43 H21", stone, 5)
        bow = stroke("M12 56 L31 46 L48 56 V75 L30 85 L12 75Z",gold,9) + dot(30,66,5,gold)
        teeth = "M12 73 V55 H21 V41 H29 V28 H38 V45 H45 V62 H55 V45 H62 V28 H71 V41 H79 V55 H88 V73Z"
    elif name == "reef":
        edge = "M7 26 Q7 5 32 9 Q50 0 68 9 Q93 5 93 26 Q100 46 92 66 Q90 90 64 85 Q50 92 36 85 Q10 90 8 66 Q0 46 7 26Z"
        accent = dot(18,43,4,stone) + dot(20,53,2.5,stone)
        bow = ring(32,65,16,gold,9) + dot(32,65,7,"#fff3ef") + dot(16,43,5,gold) + dot(25,31,3,cream)
        teeth = "M12 73 Q25 59 16 33 Q44 40 50 65 Q56 40 84 33 Q75 59 88 73Z"
    else:
        edge = "M6 30 L31 5 H69 L94 30 V64 L69 88 H31 L6 64Z"
        accent = fill("M13 51 L21 38 L22 53 L16 58Z", stone)
        bow = stroke("M9 65 L31 43 L53 65 L31 87Z",gold,9) + fill("M23 65 L31 53 L39 65 L31 77Z",gold)
        teeth = "M12 73 L24 46 L36 24 L46 59 L55 64 L69 24 L76 49 L88 73Z"

    # Two short, low-contrast accents stay outside the central symbol.
    detail = f'<g opacity=".58">{radial(accent, 2, 50, 47)}</g>'

    def frame(color, face=base, *, decorated=True):
        return fill(edge, face) + stroke(edge, color, RIM) + (detail if decorated else "")

    art = {}
    art["key"] = stroke("M42 56 L77 21 M60 39 L72 51 M74 25 L84 35",gold,11) + bow
    art["key"] += stroke("M48 46 L73 21",cream,3)
    art["lock"] = frame(gold) + stroke("M37 49 V39 A13 13 0 0 1 63 39 V49",cream,SIGN)
    art["lock"] += box(29,44,42,26,6,gold) + dot(50,56,5,base)
    for suffix, angle in [("",0),("_UP",-90),("_DOWN",90),("_LEFT",180)]:
        art["exit"+suffix] = frame(MINT) + f'<g transform="rotate({angle} 50 47)">{arrow}</g>'
    for vertical in [False,True]:
        bars = "M25 26 V68 M75 26 V68" if vertical else "M29 22 H71 M29 72 H71"
        art["vertical_door" if vertical else "door"] = frame(power, decorated=False) + stroke(bars,power,RIM) + stroke(diamond,power,SIGN)
    # The movable face and its matching recess share an axis and a diamond.
    # Keep the material accents outside the diamond at overview scale.
    relief = {
        "default": stroke("M23 34 Q30 28 38 27 M62 59 Q71 57 77 51", "#ffe0ae", 5),
        "forest": fill("M25 46 Q16 23 42 22 Q41 37 25 46 M75 40 Q84 63 58 64 Q59 49 75 40", "#edffbe"),
        "circuit": "",
        "reef": ring(29, 32, 5, "#c4fff4", 3) + dot(23, 44, 3, "#c4fff4")
                + ring(71, 54, 5, "#c4fff4", 3) + dot(77, 42, 3, "#c4fff4"),
        "volcano": stroke("M23 41 L36 21 L50 18 M77 45 L64 65 L50 68",cream,4),
        "glacier": fill("M19 37 L36 13 L50 11 L29 31Z M81 49 L64 73 L50 75 L71 55Z", "#dcf7ff"),
    }[name]
    ink = "#111833" if name == "circuit" else base
    face = dot(50,43,34,power) + ring(50,43,34,"#f0dfff",5) + relief
    face += fill("M50 24 L69 43 L50 62 L31 43Z",ink)
    art["rock"] = dot(50,50,37,"#7454ba") + face
    art["seated"] = move(0,4,face)
    art["socket"] = dot(50,47,44,ink)
    for powered, color in [(False, power), (True, MINT)]:
        rim = ring(50,47,42 if powered else 41,color,RIM)
        recess = dot(50,47,37,"#080f25") + ring(50,48,32,"#544783",4)
        symbol = fill(diamond,color) if powered else stroke(diamond,color,RIM)
        art["pressed" if powered else "plate"] = rim + recess + symbol
        art["latched" if powered else "switch"] = (dot(50,47,42,base) + ring(50,47,42,color,RIM)
            + detail + stroke("M38 30 A21 21 0 1 0 62 30 M50 22 V44",color,SIGN))
    for state, color in [("safe",SAFE),("warning",apricot),("active",rose),("disabled",MINT)]:
        plate_bg = frame(color)
        if state == "active":
            plate_bg += fill(teeth,rose)
        elif state == "disabled":
            plate_bg += stroke("M30 48 L44 62 L71 33",MINT,SIGN)
        else:
            plate_bg += stroke("M26 65 L38 39 L50 65 L62 39 L74 65",color,SIGN)
        art[state] = plate_bg
    patrol = "M50 5 L94 49 L50 91 L6 49Z"
    art["enemy"] = fill(patrol, "#581936") + stroke(patrol, rose, RIM) + ring(50,50,21,rose,RIM)
    art["bridge"] = frame(stone) + stroke("M30 27 H70 M30 47 H70 M30 67 H70",stone,SIGN)
    art["bridge"] += stroke("M56 19 L43 39 L57 51 L44 76",base,RIM)
    art["pit"] = frame(rose, "#090e21") + stroke("M35 32 L65 62 M35 62 L65 32",rose,SIGN)
    art["current"] = frame(CURRENT) + stroke("M32 29 L48 47 L32 65 M53 29 L69 47 L53 65",CURRENT,SIGN)
    shield = "M20 30 L50 19 L80 30 Q81 68 50 84 Q19 68 20 30Z"
    art["shield"] = leaf + fill(shield,"#29c698") + stroke(shield,"#baffdf",RIM)
    art["shield"] += fill("M50 23 L77 32 Q77 63 50 81Z","#13938b")
    art["shield"] += stroke("M38 48 H62 M50 36 V60","#ffffff",SIGN)
    return art


# Logical slots are shared by the renderer, camera markers and board studies.
for name, style in biomes.items():
    themed = devices(name)
    style["devices"] = {}
    for symbol, glyph in themed.items():
        slot = symbol if name == "default" else name + "_" + symbol
        marks[slot] = glyph if symbol in ("plate","pressed","seated","pit","current","bridge") else shadow_of(glyph) + glyph
        style["devices"][symbol] = slot


# Both portal pairs share a single rim and six biome-specific vanes.
vanes = {
    "default": "M37 23 Q48 14 62 20 L54 36 L44 37Z",
    "forest": "M37 20 Q59 13 59 35 Q39 44 37 20Z",
    "circuit": "M40 21 L50 17 L60 21 V30 L50 26 L40 30Z",
    "reef": "M38 24 Q39 15 50 21 Q61 15 62 24 Q50 47 38 24Z",
    "volcano": "M34 32 L50 12 L62 29 L48 23Z",
    "glacier": "M38 24 L54 17 L60 30 L46 37Z",
}


for biome, style in biomes.items():
    frames, blades = [], []
    base, _ = materials[biome]
    for name, color in portal_colors.items():
        key = biome + "_" + name
        marks[key] = dot(50, 50, 43, base) + ring(50, 50, 43, color, RIM)
        marks[key + "_blade"] = fill(vanes[biome], color)
        # Match the runtime's A, B, C, F order. Each pair shares its artwork.
        frames.extend([key, key])
        blades.extend([key + "_blade"] * 2)
    style.update(portals=frames, blades=blades)


def portal(style, name, opening):
    index = 2 * list(portal_colors).index(name)
    frame = marks[style["portals"][index]]
    blade = marks[style["blades"][index]]
    scale = 1 - 0.74 * opening
    part = f'<g transform="translate(50 {50-24*opening}) scale({scale}) translate(-50 -50)">{blade}</g>'
    return frame + radial(part, 6)


directions = {">":0, "v":90, "<":180, "^":270}
legend = {"~":"bridge", "!":"shield", **dict.fromkeys(directions,"current"),
          "#": "wall", "f": "food", "k": "key", "A": "cyan", "B": "cyan",
          "C": "orange", "F": "orange", "S": "switch", "D": "door", "P": "plate", "b": "rock", "T": "safe"}


# Six additional pickups per biome. These inherit the game's original shadow treatment.
def add(name, code):
    marks[name] = shadow_of(code) + code


def turn(a, g):
    return f'<g transform="rotate({a} 50 50)">{g}</g>'


def jewel(c, s):
    return layered("M50 9 L79 33 L68 68 L50 83 L32 68 L21 33Z", c, s) + fill("M50 9 L50 80 L31 35Z", cream)


add(
    "hazel",
    layered("M49 8 Q28 22 23 46 Q16 74 50 81 Q84 74 77 46 Q70 22 49 8Z", "#ffa657", "#9d452b")
    + stroke("M44 27 Q32 47 42 64 M59 39 L58 53", cream, 5)
    + fill("M50 78 Q17 85 10 54 Q37 54 50 78 M50 78 Q64 54 90 52 Q79 84 50 78", "#c1ea63"),
)
add(
    "apple",
    layered("M50 31 C5 2 13 82 41 78 Q50 74 59 78 C86 82 94 3 50 31Z", "#ff536c", "#b22b4e")
    + stroke("M50 33 L47 16", "#edba80", 5)
    + leaf
    + glint(30, 48),
)
add(
    "fern",
    stroke("M26 78 L69 20", "#d4fa6f", 7)
    + fill(
        "M36 61 Q8 60 15 33 Q36 34 36 61 M51 40 Q28 36 36 12 Q56 18 51 40 M54 40 Q51 9 81 9 Q80 34 54 40 M35 62 Q62 47 76 69 Q55 86 35 62 M49 44 Q70 25 90 46 Q72 62 49 44",
        "#70e69a",
    )
    + dot(30, 73, 7, cream),
)
add(
    "honey",
    layered("M50 6 C41 24 20 40 23 56 C26 91 74 91 77 56 Q78 40 50 6Z", "#ffb321", "#d8672b")
    + stroke("M35 52 L43 38", cream, 7)
    + dot(57, 67, 6, "#ffeb66"),
)
add(
    "blossom",
    radial(oval(50, 29, 12, 20, "#ff91cc"), 5)
    + dot(50, 50, 17, "#ed5a8c")
    + dot(50, 49, 12, "#ffeb78")
    + dot(46, 45, 4, "#fffbdc"),
)
add(
    "mulberry",
    stroke("M49 20 Q65 6 76 20", "#a7ef6c", 7)
    + "".join(
        round_fruit(x, y, 12, "#bf8cfb", "#7746cb") + dot(x - 3, y - 3, 3, cream)
        for x, y in [(50, 68), (39, 50), (61, 50), (29, 32), (50, 30), (71, 32)]
    )
    + leaf,
)
add(
    "coil",
    stroke("M11 50 H22 C22 14 43 14 43 50 C43 83 57 83 57 50 C57 14 78 14 78 50 H89", "#f475ae", 11)
    + dot(11, 50, 7, cream)
    + dot(89, 50, 7, cream),
)
add(
    "cpu",
    radial(stroke("M39 13 V23 M61 13 V23", "#ffcf62", 7), 4)
    + box(21, 21, 58, 58, 11, "#ffa554")
    + box(30, 30, 40, 40, 6, "#432553")
    + box(40, 40, 20, 20, 4, cream),
)
add("pulse", ring(50, 49, 34, "#6a79f4", 8) + stroke("M14 48 H34 L44 30 L55 66 L66 48 H86", "#76fff1", 7))
add(
    "fuse",
    turn(
        -40,
        box(10, 34, 80, 33, 6, "#c7f5ff")
        + box(22, 30, 56, 40, 8, "#e45275")
        + box(29, 36, 42, 28, 5, "#512e61")
        + stroke("M29 50 H39 L45 43 L55 57 L61 50 H71", "#ffda60", 5),
    ),
)
add(
    "bit",
    layered("M50 9 L83 27 V64 L50 83 L17 64 V27Z", "#b69bff", "#6e4eb5")
    + fill("M17 27 L50 45 L83 27 L50 9Z", "#f1d9ff")
    + fill("M50 45 L83 27 V64 L50 83Z", "#8f6bea")
    + stroke("M34 28 L50 37 L66 28 L50 19Z", "#543a9a", 5),
)
add(
    "sun",
    radial(stroke("M50 14 V21", "#ffbf47", 7), 8)
    + dot(50, 50, 24, "#ffed6d")
    + fill("M50 28 L63 51 L50 71 L37 51Z", "#ff9731")
    + dot(50, 47, 6, cream),
)
add(
    "shell",
    layered(
        "M50 77 Q12 66 12 39 Q14 24 26 26 Q30 12 42 16 Q50 4 61 15 Q77 12 78 26 Q93 27 88 42 Q82 65 50 77Z",
        "#ff979e",
        "#ce4761",
    )
    + stroke("M27 36 L44 65 M50 23 V65 M72 35 L56 65", "#ffdfba", 5)
    + box(33, 68, 34, 10, 5, "#ffd795"),
)
add(
    "nautilus",
    round_fruit(49, 47, 35, "#ffad4c", "#d55a30")
    + stroke("M74 65 Q86 24 51 24 C13 24 23 72 49 64 C73 56 59 31 45 42 Q38 48 48 52", cream, 7),
)
add(
    "bubble",
    dot(46, 53, 30, "#46cce8")
    + dot(46, 53, 23, "#338dd8")
    + glint(31, 50)
    + dot(58, 64, 4, "#90f7ff")
    + dot(74, 19, 11, "#9bfaff")
    + dot(72, 16, 4, "#fff"),
)
add(
    "anemone",
    radial(stroke("M50 48 Q66 26 50 15", "#ff75b6", 10) + dot(50, 14, 5, cream), 7)
    + dot(50, 50, 16, "#fb4b7d")
    + dot(50, 50, 10, "#ffdf7b"),
)
add(
    "sea_grapes",
    stroke("M39 79 Q68 54 55 14", "#78ddba", 7)
    + "".join(
        round_fruit(x, y, 11, "#c395ff", "#8a4fcb") + dot(x - 3, y - 4, 3, cream)
        for x, y in [(59, 16), (39, 29), (68, 37), (32, 52), (58, 61)]
    ),
)
add(
    "fin",
    layered("M13 45 Q33 9 69 41 L89 25 V70 L69 55 Q33 82 13 45Z", "#ff9549", "#db4742")
    + stroke("M42 34 Q51 46 42 62 M60 38 Q67 46 60 56", cream, 7)
    + dot(28, 45, 5, DARK),
)
add(
    "pine",
    box(44, 58, 12, 25, 4, "#f3be8e")
    + layered("M50 7 L74 39 H65 L83 68 H17 L35 39 H26Z", "#58e3b3", "#188995")
    + fill("M50 7 L70 34 L53 30 L46 37 L31 33Z", "#eefaff")
    + stroke("M35 52 L50 48 L67 52", "#aeffec", 5),
)
add(
    "aurora",
    stroke("M14 57 Q31 19 50 43 Q66 64 86 25", "#62f0c9", 10)
    + stroke("M17 75 Q32 42 48 60 Q66 81 84 48", "#f092f9", 8)
    + dot(30, 16, 6, cream),
)
add(
    "icepop",
    turn(
        24,
        box(44, 56, 12, 36, 5, "#ffcb8c")
        + box(26, 11, 48, 59, 15, "#b83674")
        + box(26, 7, 48, 57, 15, "#ff7598")
        + box(26, 38, 48, 10, 0, "#ffc39a")
        + stroke("M38 28 Q38 18 47 18", cream, 6),
    ),
)
add(
    "crystal",
    jewel("#79efff", "#3b92e6")
    + fill("M50 9 L79 33 L50 43Z", "#b7fbff")
    + fill("M50 43 L79 33 L50 83Z", "#4fbdec"),
)
add(
    "snowcap",
    layered("M26 44 H74 L65 78 H35Z", "#ed9c51", "#ae4b4f")
    + stroke("M37 60 L52 72 M63 60 L48 72", "#ffdc93", 5)
    + layered(
        "M16 45 Q15 31 26 30 Q29 10 49 13 Q71 9 76 31 Q87 31 84 46 Q79 57 61 50 Q54 63 41 50 Q23 56 16 45Z",
        "#eaffff",
        "#85cdf2",
    )
    + dot(52, 14, 9, "#ff658e"),
)
add(
    "moon",
    layered("M65 15 C38 25 39 68 81 60 C56 100 9 72 17 38 Q26 8 65 15Z", "#ffdc66", "#ee8652")
    + fill("M71 14 L76 29 L90 34 L76 39 L71 54 L66 39 L52 34 L66 29Z", "#defeff"),
)

# Faceted fire fruit and the new interactive tiles.
for i, tint in enumerate(["#ff7387", "#8bfff2", "#ffc44b", "#ce99ff"]):
    for j, outline in enumerate(["M50 6 L85 42 L68 76 L32 76 L15 42Z",
                                 "M50 6 L80 29 L76 62 L50 82 L24 62 L20 29Z",
                                 "M50 5 L64 26 L86 30 L72 58 L50 80 L28 58 L14 30 L36 26Z"]):
        add(f"ember_{3*i+j}", layered(outline, tint, "#ba3b4e")
            + fill("M50 18 L50 65 L27 41Z",cream) + dot(60,36,5,cream))

ink, hot, sun = "#331e34", "#ff5137", "#ffdf62"
add("timer", dot(50,51,37,ink) + ring(50,51,35,sun,8) + stroke("M41 5 H59 M50 6 V15 M76 24 L83 17",sun,8)
    + stroke("M50 31 V52 L63 59",cream,8))
add("shrink", fill("M49 32 Q45 6 76 5 Q70 28 49 32",MINT) + dot(50,54,33,"#ce286c")
    + dot(50,49,32,"#ff509a") + stroke("M30 35 L36 30","#ffb1db",6) + stroke("M34 50 H66",cream,11))
add("emitter",box(8,9,80,78,16,ink)+box(76,23,19,50,6,hot)
    +stroke("M27 25 H16 V70 H27","#ce8daf",6)+fill("M48 17 L26 53 H43 L38 78 L66 38 H50 L60 17Z",sun))
marks["flow"] = box(0,6,100,88,15,"#126f8c")+stroke("M22 27 L43 50 L22 73 M53 27 L74 50 L53 73","#69fff6",10)
marks["frost"] = box(2,2,96,96,14,"#63b7eb")+fill("M4 69 L62 3 H81 L4 87Z M21 96 L96 10 V42 L49 96Z","#94ddff")+stroke("M19 10 H39 M10 19 V40 M71 61 V83 M60 72 H82",cream,5)
marks["magma"] = (box(2,2,96,96,20,"#d22122") + box(6,6,88,88,17,"#ff401d")
    + fill("M7 56 Q24 77 43 43 T93 33 V65 Q74 46 55 74 T7 75Z","#ff8314")
    + stroke("M14 66 Q33 79 49 51 T86 41",sun,10)
    + dot(26,26,6,"#ffe86c") + dot(77,74,4,"#ffe86c"))
# Flush basalt paving, with two cool edges parallel to the push.
marks["crossing"] = (box(0,2,100,96,12,"#39384e") + box(0,5,100,90,10,"#605e78")
    + fill("M0 37 L32 19 L69 28 L100 17 V49 L75 62 L42 47 L0 68Z","#716c84")
    + stroke("M14 11 H86 M14 89 H86",MINT,7)
    + stroke("M21 57 L40 45 M63 65 L78 54","#aaa0b2",4))
marks["vent"] = dot(50,52,40,"#875061")+dot(50,48,34,ink)+ring(50,48,28,hot,6)+fill("M50 18 L71 61 L50 49 L29 61Z",hot)
marks["roller"] = dot(50,50,46,hot)+dot(50,50,41,ink)+fill("M12 45 L29 20 L57 11 L85 34 L64 44 L40 35 L29 61Z","#885262")+stroke("M59 10 L45 34 L63 49 L39 65 L46 90 M40 65 L17 71",hot,7)+stroke("M44 34 L63 49 L39 65",sun,3)
marks["wheel"] = ring(50,50,33,sun,9)+dot(50,50,19,ink)+dot(50,50,11,sun)
marks["knob"] = dot(50,50,33,ink)+ring(50,50,26,sun,8)+dot(50,50,12,cream)
marks["notch"] = ring(50,50,30,MINT,7)+dot(50,50,7,MINT)
legend.update({"t":"timer","-":"shrink","X":"emitter","Y":"emitter","i":"frost","L":"magma",
               "V":"vent","O":"roller","@":"wheel","h":"knob","+":"notch",**dict.fromkeys("ruld","flow")})
directions.update({"r":0,"u":270,"l":180,"d":90,"Y":90})

for biome, style in biomes.items():
    # Preserve the original atlas slots and fill out each set with three designs.
    walls = style["walls"]
    walls.extend(f"{biome}_wall_{v}" for v in range(len(walls), 3))
    for variant, name in enumerate(walls):
        marks[name] = single(biome, variant, name)


def wall_layer(rows, biome):
    cells = [(x, y) for y, row in enumerate(rows) for x, c in enumerate(row) if c == "#"]
    return terrain(biome, cells)


def horizon(rows, biome, variation):
    """Continue edge walls into six decorative cells on each side."""
    strips = ("......", "####..", "...#..", "...#..", ".....#", ".#...#", ".#....",
              ".#..##", "....#.", "##....", ".#.##.", ".#....", "...##.", "...#..", "......")
    def extend(lines, seed):
        result = []
        for i, line in enumerate(lines):
            left = strips[(i + seed) % len(strips)]
            right = strips[(seed * 3 - i) % len(strips)][::-1]
            left = "..####" if line.startswith("#") else left[:5] + "."
            right = "###..." if line.endswith("#") else "." + right[1:]
            result.append(left + line + right)
        return result

    # Extend columns first so each vertical wall meets the edge of the board.
    columns = extend(["".join(col) for col in zip(*rows)], variation + 4)
    extended = extend(["".join(row) for row in zip(*columns)], variation - 6)
    w, h = len(extended[0]), len(extended)
    # Match the wall atlas resolution without exceeding a 2048px texture.
    return image(w*72, h*72, '<g transform="scale(.72)">' + wall_layer(extended, biome) + '</g>')


def compose(rows, route, locked_exit, exit_dir, loaded=False, fruit_start=0, wall_hit=False, biome="default", disarmed=False, vertical_gate=False):
    style = biomes[biome]

    def glyph_for(key):
        return marks[style["devices"].get(key,key)]

    fruits = style["fruits"]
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
                    continue
                glyph = "" if name in portal_colors else glyph_for(name)
                if c in directions:
                    glyph = f'<g transform="rotate({directions[c]} 50 50)">{glyph}</g>'
                if name == "food":
                    glyph = marks[fruits[fruit_start % len(fruits)]]
                    fruit_start += 1
                if name == "exit" and exit_dir != "RIGHT":
                    glyph = glyph_for("exit_" + exit_dir)
                if c == "T" and disarmed:
                    glyph = glyph_for("disabled")
                elif c == "T":
                    glyph += "".join(dot(x, 16, 5, MINT) for x in (26, 42, 58, 74))
                if name == "plate":
                    glyph = glyph_for("socket") + glyph
                if c == "P" and loaded:
                    glyph = glyph_for("socket") + glyph_for("pressed") + glyph_for("seated")
                if c == "S" and loaded:
                    glyph = glyph_for("latched")
                if c == "D":
                    vertical = vertical_gate or ("#" + line + "#")[x:x+3] == "#D#"
                    glyph = glyph_for("vertical_door" if vertical else "door")
                    if loaded:
                        glyph = stroke("M8 14 V86 M92 14 V86" if vertical else "M14 8 H86 M14 92 H86", MINT, RIM)
                if name in portal_colors:
                    pair = "AB" if c in "AB" else "CF"
                    distance = min(distances[k] for k in pair)
                    u = max(0, min(1, (2.6-distance)/1.6))
                    glyph = portal(style, name, u*u*(3-2*u))
                canvas.append(move(x*100, y*100, glyph))
            if c == "H":
                head = (x, y)
    canvas.append(wall_layer(rows, biome))
    if route:
        path = "M" + " L".join(f"{x*100+50} {y*100+50}" for x,y in route)
        canvas.append(stroke(path, "#824458", 4))
        x, y = route[0]
        angle = {(1,0):0, (-1,0):180, (0,1):90, (0,-1):270}[(route[1][0]-x, route[1][1]-y)]
        canvas.append(move(x*100, y*100, glyph_for("enemy") + f'<g transform="rotate({angle} 50 50)">{patrol_arrow}</g>'))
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


COLUMNS = 16


def atlas():
    # 14-unit gutters keep adjacent glyphs separate in the phone-sized mips.
    return image(128 * COLUMNS, 128 * math.ceil(len(marks) / COLUMNS), "\n".join(move(i%COLUMNS*128+14, i//COLUMNS*128+14, glyph)
                                     for i,glyph in enumerate(marks.values())))


def biome_script(layers):
    names = list(marks)
    lines = ["# Generated by art/compose.py --atlas alongside marks.svg.", "extends RefCounted", "",
             f"const COLUMNS := {COLUMNS}", f"const RIM := {RIM}",
             f'const KEY_COLOR := Color("{KEY}")', f'const POWER_COLOR := Color("{POWER}")',
             *[f"const {k.upper()} := {names.index(k)}" for k in ("disabled","bridge","pit","current","shield","seated","timer","shrink","emitter","flow","frost","magma","vent","roller","wheel","knob","notch","crossing")], f'const SHADOW := Color(Color("{SHADOW_INK}"), {SHADOW_OPACITY})',
             f'const DROP := Vector2(0, {SHADOW_DROP})', "", "const DATA := {"]
    for name, style in biomes.items():
        lines.append(f'\t"{name}": {{')
        lines.append(f'\t\t"logo": {names.index("logo_" + name)},')
        for key, value in style.items():
            if key == "devices":
                remap = {names.index(k):names.index(v) for k,v in value.items()}
                literal = str(remap)
            elif isinstance(value, list):
                literal = [names.index(mark) for mark in value]
            else:
                literal = f'Color("{value}")'
            lines.append(f'\t\t"{key}": {literal},')
        lines.append("\t},")
    lines.extend(["}", "", "const TERRAIN := {"])
    for key, stem in layers.items():
        lines.append(f'\t"{key}": "res://presentation/terrain/{stem}.svg",')
    return "\n".join([*lines, "}", ""])


if __name__ == "__main__":
    if not (0 <= SHADOW_DROP <= 7 and 0 <= SHADOW_OPACITY <= 1):
        sys.exit("Shadow drop must fit the wall's 7-unit clearance and opacity must be 0–1.")
    if not all(marks.values()):
        sys.exit("Unfilled atlas slot")
    checking = "--check" in sys.argv
    layers = {}
    def publish(filename, expected):
        path = ROOT/"presentation"/filename
        if checking:
            if not path.exists() or path.read_text() != expected:
                sys.exit(f"Stale {filename}. Inspect the maps, then run python3 art/compose.py --atlas")
        elif "--atlas" in sys.argv:
            path.parent.mkdir(exist_ok=True)
            path.write_text(expected)

    if not checking:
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
        width = len(rows[0])
        cells = [str(j) for j,c in enumerate("".join(rows)) if c == "#"]
        if cells:
            key = f"{biome}/{width}/{len(rows)}/" + ",".join(cells)
            layers[key] = stem
            publish(f"terrain/{stem}.svg", image(width*100, len(rows)*100, wall_layer(rows, biome)))
            publish(f"horizon/{stem}.svg", horizon(rows, biome, counts[biome]))
        if checking:
            continue
        fruits = biomes[biome]["fruits"]
        vertical_gate = '"vertical_gate": true' in data
        svg = compose(rows, path, locked_exit, direction, vertical_gate=vertical_gate, fruit_start=start, biome=biome)
        count = "".join(rows).count("f")
        if count:
            (HERE/"fruit").mkdir(exist_ok=True)
            for attempt in range(1, math.ceil(len(fruits)/count)):
                study = compose(rows, path, locked_exit, direction, vertical_gate=vertical_gate, fruit_start=start+attempt*count, biome=biome)
                (HERE/"fruit"/f"{stem}-{attempt}.svg").write_text(study)
        if locked_exit:
            opened = [line.replace("k", ".").replace("f", ".").replace("!", ".") for line in rows]
            (HERE/"open-exits").mkdir(exist_ok=True)
            (HERE/"open-exits"/f"{stem}.svg").write_text(compose(opened, path, False, direction, vertical_gate=vertical_gate, biome=biome,
                                                              disarmed=any("!" in row for row in rows)))
        (HERE/"maps"/f"{stem}.svg").write_text(svg)
        if data.lstrip().startswith('"Lock & Key"'):
            # Lock & Key, straight into the central wall on tick three.
            hit = [row.replace(".ooH..#", "...ooH#") for row in rows]
            (HERE/"wall-hit.svg").write_text(compose(hit, path, locked_exit, direction, wall_hit=True, biome=biome))
        if "ooHb.P" in "".join(rows):
            # Heavy Lifting, after two rightward pushes.
            pushed = [row.replace("ooHb.P", "..ooHP") for row in rows]
            (HERE/"plate-loaded.svg").write_text(compose(pushed, path, False, direction, vertical_gate=vertical_gate, loaded=True, biome=biome))
        if any("D" in row for row in rows):
            (HERE/f"gate-open-{stem}.svg").write_text(compose(rows, path, locked_exit, direction, vertical_gate=vertical_gate, loaded=True, biome=biome))
        if data.lstrip().startswith('"Elsewhere"'):
            # Show the second supported portal pair in the same crossing study.
            alternate = [line.translate(str.maketrans("AB", "CF")) for line in rows]
            (HERE/"portal-pair-study.svg").write_text(compose(alternate, path, False, direction, biome=biome))
    publish("marks.svg", atlas())
    publish("biomes.gd", biome_script(layers))
    print("Checked" if checking else "Composed", len(boards), "maps")
