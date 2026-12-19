"""Compose the review from the approved PNG and Godot captures without resizing them."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import json
import numpy as np
here=Path(__file__).resolve().parent
captures=here/'captures'
source=here.parents[2]/'first-bites-copper-maple-phase1-v2/first-bites-clean.png'
approved=Image.open(source).convert('RGB')
live=Image.open(captures/'landscape.png').convert('RGB')
meta=json.loads((captures/'landscape.json').read_text())
font_file='/System/Library/Fonts/Supplemental/Arial.ttf'
def font(size):return ImageFont.truetype(font_file,size)
def labeled_pair():
    canvas=Image.new('RGB',(approved.width*2+12,approved.height+46),'#261f20')
    d=ImageDraw.Draw(canvas)
    for x,label,image in [(0,'Approved Phase 1 painting',approved),(approved.width+12,'Revision 03  /  Godot First Bites',live)]:
        d.text((x+12,10),label,font=font(22),fill='#fff0d6')
        canvas.paste(image,(x,46))
    canvas.save(captures/'comparison.png')
labeled_pair()
ox,oy=meta['board']; assert [ox,oy]==[327,165]
overlay=Image.new('RGBA',live.size)
d=ImageDraw.Draw(overlay)
for n in range(14):d.line((ox+n*62,oy,ox+n*62,oy+558),fill=(175,214,240,100))
for n in range(10):d.line((ox,oy+n*62,ox+806,oy+n*62),fill=(175,214,240,100))
for dash in meta['dashes']:
    d.line([(ox+x,oy+y) for x,y in dash],fill=(255,209,101,255),width=2)
def anchor(x,y,text,side=1):
    d.line((x-7,y,x+7,y),fill='white',width=2);d.line((x,y-7,x,y+7),fill='white',width=2)
    xy=(x+(14 if side==1 else -14),y+24);align='lm' if side==1 else 'rm'
    box=d.textbbox(xy,text,font=font(16),anchor=align)
    d.rounded_rectangle((box[0]-5,box[1]-4,box[2]+5,box[3]+4),radius=3,fill=(38,26,28,240))
    d.text(xy,text,font=font(16),anchor=align,fill='white')
assert {(c,r) for _,c,r,_,_ in meta['anchors']}=={(3,2),(9,2),(6,6)}
for i,c,r,x,y in meta['anchors']:
    anchor(ox+c*62+31,oy+r*62+31,['Crabapple · placeholder','Berries','Pear · placeholder'][i]+f' ({c},{r})')
    d.ellipse((x-4,y-4,x+4,y+4),outline='#56ecd3',width=2)
cx,cy=meta['charlie']; anchor(ox+cx*62+31,oy+cy*62+31,f'Charlie ({cx},{cy})')
gx,gy=meta['gate'];anchor(ox+gx*62+31,oy+gy*62+31,f'Exit ({gx},{gy})')
d.line((ox+gx*62,oy,ox+(gx+1)*62,oy),fill='#59e4c5',width=3)
registered=Image.alpha_composite(live.convert('RGBA'),overlay).convert('RGB')
registered.save(captures/'registered.png')
# Probe known landmarks away from HUD, guide, actors and pickups. Any change
# here indicates lost registration, regardless of the aesthetic review.
regions={'maple roots left':[333,75,625,187], 'east maple roots':[841,65,1070,182],
    'diagonal ground light':[280,197,513,269],'southwest rock':[161,650,246,712]}
a=np.asarray(approved);b=np.asarray(live)
samples={}
for label,(x0,y0,x1,y1) in regions.items():
    same=np.all(a[y0:y1,x0:x1]==b[y0:y1,x0:x1],axis=2)
    samples[label]=[int(same.sum()),int(same.size)]
dashes=np.vstack(meta['dashes'])
span=dashes.max(axis=0)-dashes.min(axis=0)
report={'landscape':list(live.size),'landscape_board_origin':meta['board'],'bounds_of_rendered_dash_centerlines_in_board_space':[dashes.min(0).tolist(),dashes.max(0).tolist()],'x_cell_pitch_from_dash_span':(span[0]+10)/13,'y_cell_pitch_from_dash_span':(span[1]+10)/9,'unmodified_landmark_pixels_matching_capture':samples,'portrait_logical':json.loads((captures/'portrait-fitted.json').read_text())['view'],'portrait_output':[480,800]}
(captures/'registration-checks.json').write_text(json.dumps(report,indent=2))
print(json.dumps(report))
