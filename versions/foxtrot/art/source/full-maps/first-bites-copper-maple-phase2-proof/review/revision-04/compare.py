"""Whole-frame measurements from independent art sources and native Godot renders."""
import json
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont

root=Path(__file__).resolve().parent
rev3=root.parent/'revision-03'
e=root/'review'
def rgb(path):return Image.open(path).convert('RGB')
def arr(im):return np.asarray(im,dtype=np.int16)
def diff(a,b):return np.abs(arr(a)-arr(b))
def textfont(size):return ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial.ttf',size)
ref=rgb(root.parents[2]/'first-bites-copper-maple-phase1-v2/first-bites-clean.png')
live=rgb(e/'landscape.png')
static=rgb(e/'static.png')
# Independent source oracle. Never derive an exclusion from the candidate render.
positions=json.loads((rev3/'placements.json').read_text())
target=Image.open(rev3/'kit/ground.png').convert('RGBA')
for name in ['passage','left-door','right-door','maple-gate','west-bank','east-bank','near-bank','berry-altar','pear-altar','apple-altar']:
    target.alpha_composite(Image.open(rev3/'kit'/(name+'.png')),positions[name])
target=target.convert('RGB')
reference_change=diff(ref,target).max(2)>0
delta=diff(static,target).max(2)
live_delta=diff(live,ref)
matches=delta==0
def stat(mask,vals):
    n=int(mask.sum());same=int(np.sum(mask&(vals==0)));return {'pixels':n,'exact':same,'percent':round(100*same/n,5),'mismatch':n-same}
all_pixels=np.ones(matches.shape,bool)
md=json.loads((e/'landscape.json').read_text())
stats={'native_size':live.size,'source_vs_live':stat(all_pixels,live_delta.max(2)),
       'source_vs_static_without_actors':stat(all_pixels,diff(ref,static).max(2)),
       'static_vs_independent_empty_reference':stat(all_pixels,delta),
       'static_vs_painting_outside_intentional_actor_and_food_changes':stat(~reference_change,diff(ref,static).max(2)),
       'intended_static_changed_pixels':int(reference_change.sum()),'worst_static_channel_delta':int(delta.max())}
stats['regions']={}
for name,box in [('gate-tree',(265,0,1154,200)),('west-bank',(0,194,305,821)),('east-bank',(1160,192,1460,832)),('foreground',(0,821,1460,888)),('board',(327,165,1133,723))]:
    mask=np.zeros_like(matches);x,y,rx,by=box;mask[y:by,x:rx]=True
    stats['regions'][name]=stat(mask&~reference_change,delta)
(e/'coverage.json').write_text(json.dumps(stats,indent=2))
Image.fromarray(live_delta.astype('uint8')).save(e/'difference-rgb.png')
Image.fromarray(np.uint8((live_delta.max(2)>0)*255)).save(e/'difference-binary.png')
Image.fromarray(np.uint8((delta>0)*255)).save(e/'static-errors.png')
Image.fromarray(np.uint8(reference_change*255)).save(e/'intent-mask.png')
Image.blend(ref,live,0.5).save(e/'blend-50.png')
top=live.convert('RGBA');top.putalpha(128);top.save(e/'transparent-game.png')
out=Image.new('RGB',(2*ref.width+16,ref.height+44),'#291d20');d=ImageDraw.Draw(out)
for x,im,label in [(0,ref,'Approved First Bites painting'),(ref.width+16,live,'Revision 04    /    Godot game render')]:
    out.paste(im,(x,44));d.text((x+12,9),label,font=textfont(21),fill='#ffebd4')
out.save(e/'comparison.png')
ox,oy=md['board']; assert md['board']==[327,165] and md['view']==[1460,888]
overlay=Image.new('RGBA',live.size);d=ImageDraw.Draw(overlay)
for i in range(14):d.line((ox+62*i,oy,ox+62*i,oy+558),fill=(198,232,244,88))
for i in range(10):d.line((ox,oy+62*i,ox+806,oy+62*i),fill=(198,232,244,88))
for dash in md['dashes']:d.line([(ox+x,oy+y) for x,y in dash],fill='#ffc055',width=2)
def label(x,y,s):
    d.line((x-6,y,x+6,y),fill='white',width=2);d.line((x,y-6,x,y+6),fill='white',width=2)
    loc=(x+12,y+24);bb=d.textbbox(loc,s,font=textfont(14));d.rectangle((bb[0]-4,bb[1]-3,bb[2]+4,bb[3]+3),fill=(35,22,25,234));d.text(loc,s,font=textfont(14),fill='white')
for item,c,r,x,y in md['anchors']:
    label(ox+c*62+31,oy+r*62+31,['Crabapple · placeholder','Berries','Pear · placeholder'][item]+f' ({c},{r})')
    d.ellipse((x-3,y-3,x+3,y+3),outline='#54ffd8',width=2)
for key in ['charlie','gate']:
    c,r=md[key];label(ox+c*62+31,oy+r*62+31,f'{key.title()} ({c},{r})')
Image.alpha_composite(live.convert('RGBA'),overlay).save(e/'registered.png')
print(json.dumps(stats,indent=2))
