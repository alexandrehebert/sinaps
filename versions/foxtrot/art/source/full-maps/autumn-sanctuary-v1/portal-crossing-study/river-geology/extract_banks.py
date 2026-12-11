"""Extract the visible sandstone formations at their authored proportions.

Coordinates are local to the (480, 250) detail of composition.png. Each outline
follows a rock or connected deposit. Keep soil, water and upright plants separate.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np

SOURCE = Path(__file__).resolve().parent
PROJECT = next(parent for parent in SOURCE.parents if (parent / 'project.godot').exists())
MAPLE = PROJECT / 'debug/sluice/autumn/maple'
TARGET = MAPLE / 'sprites/painted_banks'
TEXTURE_PATH = 'res://debug/sluice/autumn/maple/sprites/painted_banks'
SCALE = 0.935
# Source painting positions, including its asymmetrical gaps and projecting ledges.
OUTLINES = {
    'headwater_shingle': '88,35 110,27 143,20 162,21 179,29 177,36 155,43 148,43 141,48 117,52 149,53 157,59 144,64 99,60 90,56 101,50 127,47 113,47 85,42',
    'headwater_shelf': '248,56 252,49 268,42 274,33 295,21 324,16 343,26 349,36 341,45 319,55 304,64 278,69 257,64',
    'headwater_split': '317,65 324,55 339,47 355,48 365,53 374,68 358,77 337,78 327,75',
    'undercut_bend': '101,120 106,110 112,96 124,89 129,79 144,69 166,64 191,66 205,73 209,83 209,97 219,98 228,104 228,114 207,123 186,127 174,137 162,137 166,133 159,128 151,128 148,122 141,128 130,126 124,129 109,130 95,142 79,148 58,144 59,139 77,132 84,124',
    'outwash_pebbles': '91,155 103,152 112,146 129,143 141,147 147,153 156,149 167,147 171,143 182,139 192,144 191,152 177,157 164,156 165,164 148,169 139,169 138,165 149,159 141,159 125,164 112,162',
    'high_overhang': '270,137 278,130 294,127 301,121 318,121 326,114 346,109 355,112 349,123 367,127 368,135 381,139 391,145 404,153 399,159 389,163 378,167 368,171 351,173 344,182 337,183 341,194 352,196 352,201 332,205 315,204 304,205 296,198 283,201 282,196 298,190 298,179 289,164 278,160 269,151',
    'gravel_bar': '115,188 120,185 121,179 130,175 148,175 157,180 154,184 140,191 151,189 169,187 178,192 181,199 166,203 179,204 187,200 196,201 206,205 211,214 223,215 229,218 233,223 221,228 206,227 192,221 178,220 160,214 145,211 133,207 134,203 147,202 148,199 134,196 120,194',
    'pool_shoal': '298,233 300,225 309,217 326,210 344,207 363,207 372,215 378,228 371,234 363,236 355,241 337,244 315,242',
    'shoal_tail': '337,255 342,246 354,243 371,245 380,250 392,249 402,255 402,261 389,269 371,268 362,262 351,263',
    'mossy_bluff': '175,307 181,291 191,280 197,273 199,265 210,258 223,257 238,251 254,251 267,256 273,266 276,279 272,289 254,296 235,300 223,308 211,316 193,321 180,319',
    'bend_skerries': '336,302 341,293 353,288 363,285 365,279 374,274 389,272 397,278 397,286 383,290 373,291 377,297 365,305 349,310 337,309',
    'projecting_lip': '73,383 78,368 87,361 102,357 105,350 117,343 136,338 148,340 158,335 176,334 191,340 195,348 191,358 182,365 178,378 165,381 154,387 143,389 134,397 117,401 96,396 97,391 86,392',
    'split_buttress': '251,358 255,349 262,338 275,331 286,328 295,335 303,330 312,326 323,328 335,338 343,353 342,365 328,372 300,379 286,375 280,371 279,365 267,369 251,364',
    'low_terrace': '76,434 86,425 102,418 119,412 129,401 144,396 153,399 169,393 181,389 194,382 207,381 215,388 215,399 229,401 238,407 240,415 236,424 219,429 198,433 174,438 152,445 132,450 111,449 108,442 100,440',
    'gravel_spit': '39,525 45,519 61,514 83,512 88,504 103,500 118,500 128,505 130,512 115,521 106,524 119,525 129,531 123,537 145,534 158,539 158,548 145,553 125,557 105,554 87,552 87,547 75,544 58,540 62,534 76,531 55,533 39,530',
    'sheltered_steps': '241,479 245,467 254,457 268,453 276,444 290,442 298,444 308,451 322,447 341,447 349,442 362,441 369,447 361,454 359,463 350,472 360,471 374,474 374,481 366,489 349,490 335,494 319,500 300,501 286,496 274,495 271,486 256,488',
    'lower_shelf': '312,499 332,495 346,490 371,489 382,486 393,489 409,493 423,498 442,496 455,502 469,510 471,516 452,524 431,528 411,529 397,536 378,540 362,539 344,542 330,535 318,534 313,524 322,520 312,513',
    'moss_ribbon': '257,584 261,575 273,570 282,561 294,554 299,546 309,538 325,536 337,528 352,529 363,522 381,519 397,519 409,524 408,533 397,542 390,546 397,549 397,557 383,564 365,567 353,575 334,580 321,587 302,596 280,598 265,594 257,589',
    'scattered_chips': '298,78 305,73 320,71 328,75 327,82 315,86 302,85',
    'shingle_point': '325,91 334,84 346,82 357,86 361,93 354,98 338,99 325,97',
    'western_chips': '186,239 191,231 201,228 211,230 213,234 224,232 235,234 237,239 227,245 210,246 205,242 194,244',
    'mossy_scree': '132,330 139,322 153,318 172,318 183,315 193,317 199,324 211,322 220,322 220,327 210,330 200,331 198,338 183,343 168,341 160,337 147,338',
    'downstream_spur': '309,394 315,386 327,382 324,378 329,374 342,371 354,375 358,382 374,385 377,390 368,395 380,400 391,405 394,412 383,418 362,421 352,419 341,424 328,426 321,423 324,416 344,412 348,405 332,400 321,399',
    'scree_finger': '81,487 90,480 99,475 109,470 124,467 137,467 148,472 149,480 136,486 119,490 107,495 94,493 82,494',
    'water_side_chip': '92,460 97,453 109,449 121,450 124,456 119,465 106,466 94,465',
    'lower_moss': '140,561 151,556 159,548 171,545 182,550 183,558 193,559 202,565 205,572 197,578 183,582 177,580 168,587 155,585 157,578 142,577',
    'outlet_shale': '325,614 330,608 341,605 355,601 371,604 377,607 385,608 394,614 404,613 416,617 426,622 425,628 411,633 390,631 379,629 366,632 353,628 345,624 331,624 324,620',
}
def points(text):
    return [tuple(map(int, p.split(','))) for p in text.split()]

def position(x, y):
    # Align the spring outlet with the upper end of the painted bank.
    return (round(x * SCALE - 240 + max(0, 1 - y/85) * 42),
            round(y * SCALE - 46))

def main():
    TARGET.mkdir(exist_ok=True)
    source = Image.open(SOURCE/'composition.png').convert('RGB').crop((480,250,990,950))
    rgb = np.asarray(source, dtype=float)
    red, green, blue = rgb.transpose(2,0,1)
    water = (blue > red * 1.12) & (green > red * 1.12)
    textures = []
    placements = []
    for name, outline in OUTLINES.items():
        matte = Image.new('L',source.size)
        ImageDraw.Draw(matte).polygon(points(outline),fill=255)
        alpha = np.array(matte)
        alpha[water] = 0
        obj = source.copy()
        obj.putalpha(Image.fromarray(alpha))
        x,y,r,b = obj.getbbox()
        px,py = position((x+r)/2,(y+b)/2)
        crop = obj.crop((x,y,r,b))
        crop.save(TARGET/(name+'.png'))
        textures.append(f'[ext_resource type="Texture2D" path="{TEXTURE_PATH}/{name}.png" id="{name}"]')
        placements.append((name,px,py,SCALE))
    # The main painting ends behind the south canopy. Continue the same deposits
    # around the water polygon where a taller camera can see beyond that canopy.
    for y,left,right in [(565,-47,74),(613,-61,62),(669,-42,65),(728,-39,55),(788,-48,59),(834,-43,60)]:
        i=(565,613,669,728,788,834).index(y)
        placements.extend([( ('outwash_pebbles','projecting_lip','gravel_bar','mossy_bluff','gravel_spit','low_terrace')[i],left,y,.76),
                           ( ('bend_skerries','sheltered_steps','shoal_tail','high_overhang','outlet_shale','pool_shoal')[i],right,y+8,.81)])
    nodes = ['[gd_scene format=3]', *textures, '[node name="PaintedBanks" type="Node2D"]\ntexture_filter = 1']
    for i,(name,x,y,scale) in enumerate(placements):
        nodes.append(f'[node name="{name.title().replace("_","")}{i+1}" type="Sprite2D" parent="."]\ntexture = ExtResource("{name}")\nposition = Vector2({x}, {y})\nscale = Vector2({scale}, {scale})')
    (MAPLE/'crossing/banks/painted_shores.tscn').write_text('\n\n'.join(nodes)+'\n')

if __name__ == '__main__':
    main()
