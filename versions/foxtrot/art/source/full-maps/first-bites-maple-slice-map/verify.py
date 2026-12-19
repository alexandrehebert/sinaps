"""Check rendered door motion and ground the three pickups in their gameplay state."""
from pathlib import Path
import json
import numpy as np
from PIL import Image,ImageDraw,ImageFont
D=Path(__file__).resolve().parent;R=D/'review'
read=lambda p:Image.open(R/p).convert('RGB')
start=read('first-bites.png')
opened=read('open.png')
assert start.size==(1460,888)
# Above Charlie and below the title, the brass and plank areas must change.
region=(688,86,772,135)
diff=np.abs(np.asarray(start.crop(region),dtype=int)-np.asarray(opened.crop(region),dtype=int))
changed=int((diff.max(2)>12).sum())
assert changed>1700,changed
route=json.loads((R/'route.json').read_text())
assert sorted(route['initial']['cells'])==[[3,2],[6,6],[9,2]]
assert route['final']['score']==3 and route['final']['phase']=='WON' and route['final']['head']==[6,-1]
assert read('portrait.png').size==(480,800)
(R/'checks.json').write_text(json.dumps(dict(native=list(start.size),portrait=[480,800],cell_pitch=62,changed_gate_pixels=changed,
    initial_pickups=route['initial']['cells'],final=route['final']),indent=2))
src=Image.open(D.parent/'first-bites-copper-maple-phase1-v2/first-bites-clean.png').convert('RGB')
out=Image.new('RGB',(2936,926),'#30262a');draw=ImageDraw.Draw(out);font=ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial.ttf',19)
for x,im,title in [(0,src,'Approved First Bites painting'),(1476,start,'Playable First Bites · Godot at native 1×')]:
    draw.text((x+12,8),title,fill='#ffead1',font=font);out.paste(im,(x,38))
out.save(R/'comparison.png')
