"""Review only. Opens the reference after sprite generation, scene export and capture."""
from pathlib import Path
import json
import numpy as np
from PIL import Image,ImageDraw,ImageFont
D=Path(__file__).resolve().parent;R=D/'review'
source=Image.open(D.parent/'first-bites-copper-maple-phase1-v2/first-bites-clean.png').convert('RGB')
game=Image.open(R/'godot.png').convert('RGB')
assert game.size==source.size==(1460,888)
a,b=[np.asarray(i,dtype='int16') for i in (source,game)]
delta=np.abs(a-b);dm=delta.max(2)
combined=Image.new('RGB',(2936,928),'#30272b')
f=ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial.ttf',20)
dr=ImageDraw.Draw(combined)
for x,img,label in [(0,source,'Approved First Bites painting'),(1476,game,'Newly drawn Forest kit · Godot at 1×')]:
    combined.paste(img,(x,40));dr.text((x+12,7),label,font=f,fill='#ffead1')
combined.save(R/'comparison.png')
Image.blend(source,game,.5).save(R/'blend.png')
Image.fromarray(delta.astype('uint8')).save(R/'difference.png')
metrics={}
for k,box in {'whole':(0,0,1460,888),'gate-maple':(275,0,1175,203),'board':(327,165,1133,723),'west-bank':(0,194,305,821),'east-bank':(1160,192,1460,832),'near-verge':(0,821,1460,888)}.items():
    x,y,w,h=box;v=dm[y:h,x:w]
    metrics[k]=dict(bounds=box,pixels=int(v.size),exact=int((v==0).sum()),mean_absolute_channel_error=round(float(delta[y:h,x:w].mean()),2),within_16_each_channel_pct=round(float((v<=16).mean()*100),2))
(R/'comparison.json').write_text(json.dumps(metrics,indent=2))
print(metrics['whole'])
