"""Review the tile field, tile edges and window-independent lighting separately."""
from assemble import *
from PIL import Image, ImageDraw, ImageFont
r=D/'review'
base=render(G['woodland-floor'],(620,372))
patches=render(G['woodland-floor']+[art('warm-clay-wash',140,78,1),art('sun-break',28,22,2),art('slant-glade',38,74,1),art('clay-drift',184,132,2)],(620,372))
rim=base.copy()
for i in range(5):
    for j in range(3):
        if i not in (0,4) and j not in (0,2):continue
        if (i,j) in [(0,0),(4,0),(4,2),(0,2)]:
            shape=A['clay-convex'];rot={(0,0):0,(4,0):270,(4,2):180,(0,2):90}[(i,j)]
        else:
            shape=A['clay-edge'];rot=0 if j==0 else 180 if j==2 else 90 if i==0 else 270
        rim.alpha_composite(shape.rotate(rot),(130+i*62,75+j*62))
rim.alpha_composite(A['clay-concave'],(254,137))
out=Image.new('RGB',(620,3*416),'#34272a');draw=ImageDraw.Draw(out);font=ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial.ttf',18)
for i,(img,label) in enumerate([(base,'Repeatable clay · native 124 px tiles'),(patches,'The same clay with independent sunlight and drift motifs'),(rim,'Terrace vocabulary · straight, outside and inside corners')]):
    draw.text((12,i*416+8),label,fill='#f9e8ce',font=font);out.paste(img,(0,i*416+42))
out.save(r/'ground-system.png')
