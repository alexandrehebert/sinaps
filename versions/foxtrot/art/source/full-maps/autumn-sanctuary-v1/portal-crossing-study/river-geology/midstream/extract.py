"""Extract warm rock faces and their broken foam contacts in the bank coordinate system."""
from pathlib import Path
import sys
import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from extract_banks import MAPLE, SOURCE, OUTLINES, points, position

DEST = MAPLE / 'sprites' / 'midstream'
# Locally traced rock and waterline outlines in the river detail.
STONES = [
    ('upper_cap', '234,183 239,174 248,168 260,166 271,170 279,180 280,188 272,192 255,194 240,190',
     '216,179 235,173 239,177 276,177 286,181 295,192 269,201 241,197 215,190'),
    ('split_buttress', OUTLINES['split_buttress'],
     '228,353 259,346 276,360 312,370 327,367 320,379 303,382 270,376 231,368'),
    ('low_crest', '153,518 158,508 168,500 180,495 193,494 207,499 218,511 222,522 215,528 188,531 167,527',
     '131,514 151,503 168,511 210,513 224,514 241,523 235,533 207,540 159,537 130,529'),
    ('outlet_cap', '288,637 293,628 301,623 311,621 321,627 332,640 327,645 309,647 295,645',
     '276,633 292,628 296,632 323,629 337,636 340,644 329,651 297,652 276,643'),
]

def region(outline):
    mask = Image.new('L', (510, 700))
    ImageDraw.Draw(mask).polygon(points(outline), fill=255)
    return np.asarray(mask) != 0

def main():
    DEST.mkdir(exist_ok=True)
    painting = Image.open(SOURCE/'composition.png').convert('RGB').crop((480,250,990,950))
    red, green, blue = np.asarray(painting,dtype=float).transpose(2,0,1)
    for name, rock, foam in STONES:
        face = region(rock) & (red > green * 1.12) & (red > blue * 1.30)
        # Pale highlights enclosed by sandstone are part of the face too.
        exterior = Image.fromarray((face * 255).astype('uint8')).copy()
        ImageDraw.floodfill(exterior, (0, 0), 128)
        face = np.asarray(exterior) != 128
        # Retain foam pigment only. The game supplies the bed and moving current.
        contact = region(foam) & ~face & (green > red * .96) & (blue > red * .85)
        opacity = np.clip((green - 88) / 85, 0, 1) * contact
        for suffix,alpha in [('', face), ('_foam', opacity)]:
            obj=painting.copy()
            obj.putalpha(Image.fromarray((alpha*255).astype('uint8')))
            x,y,r,b=obj.getbbox()
            crop=obj.crop((x,y,r,b))
            if name == 'split_buttress' and not suffix:
                # The same cutout is owned by the bank extraction recipe.
                continue
            crop.save(DEST/(name+suffix+'.png'))
            print(name+suffix,position((x+r)/2,(y+b)/2))

if __name__ == '__main__':
    main()
