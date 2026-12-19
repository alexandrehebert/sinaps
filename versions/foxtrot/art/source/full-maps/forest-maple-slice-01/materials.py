from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
D=Path(__file__).resolve().parent
tile=Image.open(D/'sprites/soil.png').convert('RGBA')
motif=Image.open(D/'sprites/diagonal-light.png').convert('RGBA')
w,h=motif.size
soil=Image.new('RGBA',(w,h))
for x in range(0,w,128):
 for y in range(0,h,128):soil.alpha_composite(tile,(x,y))
check=Image.new('RGBA',(w,h),'#54484c');draw=ImageDraw.Draw(check)
for x in range(0,w,12):
 for y in range(0,h,12):
  if (x//12+y//12)%2:draw.rectangle((x,y,x+11,y+11),fill='#64595c')
check.alpha_composite(motif);lit=soil.copy();lit.alpha_composite(motif)
out=Image.new('RGB',(w,3*(h+40)),'#302729');d=ImageDraw.Draw(out);f=ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial.ttf',18)
for i,(label,im) in enumerate([('Repeatable clay · 128 px tile',soil),('Diagonal canopy light · transparent decal',check),('Clay with the light applied',lit)]):
 y=i*(h+40);d.text((8,y+8),label,font=f,fill='#ffe0c2');out.paste(im,(0,y+40))
out.save(D/'review/materials.png')
