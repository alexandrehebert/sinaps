"""Build registration and layer studies from the preserved, unwarped concept."""
from pathlib import Path
import json
from PIL import Image, ImageDraw, ImageFilter

D = Path(__file__).parent
R = D / 'review'
R.mkdir(exist_ok=True)
art = Image.open(D/'windcut-ravine.png').convert('RGBA')
ref = D/'references'
layout = json.loads((ref/'vortex_pass.json').read_text())
# Native gameplay frame = painting * 1.25 + (33.5, 4.0). ONE scale.
scale, ox, oy = 1.25, 33.5, 4.0
def src(x,y): return ((x-ox)/scale, (y-oy)/scale)
line = Image.open(ref/'boundary-alpha.png').convert('RGBA')
assert 0 < line.getchannel('A').getextrema()[1] and line.getchannel('A').getextrema()[0] == 0
line = line.transform(art.size, Image.Transform.AFFINE,(scale,0,ox,0,scale,oy),Image.Resampling.BILINEAR)
review = Image.alpha_composite(art,line)
review.convert('RGB').save(R/'boundary.webp',quality=94)
guide = Image.new('RGBA',art.size); draw = ImageDraw.Draw(guide)
x0,y0=layout['origin']; pitch=layout['pitch']
for y,row in enumerate(layout['walkable']):
 for x,cell in enumerate(row):
  a=src(x0+x*pitch,y0+y*pitch); b=src(x0+(x+1)*pitch,y0+(y+1)*pitch)
  draw.rectangle((a,b),fill=(75,55,138,65) if cell=='#' else None,outline=(255,244,190,76))
for label, cell in [('START',layout['head']),('FOOD',json.loads((ref/'fruit.json').read_text())),('IN',layout['blue']),('OUT',layout['amber']),('KEY',layout['key']),('EXIT',layout['door'])]:
 x,y=src(x0+(cell[0]+.5)*pitch,y0+(cell[1]+.5)*pitch)
 draw.ellipse((x-4,y-4,x+4,y+4),outline='white',width=2)
 draw.rectangle((x-3,y-25,x+7*len(label)+4,y-11),fill=(28,24,24,220))
 draw.text((x,y-25),label,fill='#ffefa5')
Image.alpha_composite(review,guide).convert('RGB').save(R/'grid.webp',quality=94)
# Review an illustrative standard camera width. No change to the panorama.
for name,x in [('western-approach',270),('eastern-gate',1330)]:
 im=art.crop((x,60,x+800,60+560)).resize((1000,700),Image.Resampling.LANCZOS)
 im.convert('RGB').save(R/(name+'.webp'),quality=94)
# Full-resolution material study: compare representative live art and concept.
live=Image.open(ref/'live-clean.webp')
atlas=Image.new('RGB',(1080,398),'#25231f'); d=ImageDraw.Draw(atlas)
for j,(label,xy) in enumerate([('CHARLIE',(404,438)),('BLUE MOUTH',(1086,438)),('KEY',(1954,562)),('GATE',(2326,314))]):
 x,y=xy; atlas.paste(live.crop((x-135,y-91,x+135,y+81)),(j*270,27))
 a,b=src(x-135,y-91);c,e=src(x+135,y+81)
 atlas.paste(art.crop((round(a),round(b),round(c),round(e))).resize((270,172),Image.Resampling.LANCZOS),(j*270,225))
 d.text((j*270+8,8),'LIVE / '+label,fill='white'); d.text((j*270+8,206),'CONCEPT / '+label,fill='white')
atlas.save(R/'actor-comparison.webp',quality=94)
# Feasibility sample: lift a carved stone using its silhouette and a soil underpaint.
tile=art.crop((510,325,575,373))
mask=Image.new('L',tile.size); md=ImageDraw.Draw(mask)
md.polygon([(12,19),(14,17),(33,17),(33,9),(36,9),(52,20),(53,24),(38,36),(32,36),(31,30),(13,30),(11,27)],fill=255)
stone=tile.copy();stone.putalpha(mask.filter(ImageFilter.GaussianBlur(.45)))
stone.save(R/'arrow-sprite.png')
soil=art.crop((510,284,575,332))
under=Image.composite(soil,tile,mask.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.GaussianBlur(1)))
under.convert('RGB').save(R/'arrow-ground.png')
test=under.copy();test.alpha_composite(stone);test.save(R/'arrow-assembled.png')
