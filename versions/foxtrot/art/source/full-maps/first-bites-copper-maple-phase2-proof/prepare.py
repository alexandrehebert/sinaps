"""Prepare First Bites sample parts from the separately authored reference sheets."""
import json
from pathlib import Path
import numpy as np
from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parent
KIT = ROOT / "kit"
NN = Image.Resampling.NEAREST
parts = {}
def part(sheet, box, width, name):
    tile = sheet.crop(box).convert("RGBA")
    rgb = np.asarray(tile).astype(int)
    r,g,b = rgb[:,:,:3].transpose(2,0,1)
    tile.putalpha(Image.fromarray((~((g > r+18) & (b > r+18))).astype("uint8") * 255))
    tile = tile.crop(tile.getbbox())
    w = width // 2
    tile = tile.resize((w, round(w*tile.height/tile.width)),NN)
    tile = tile.resize((tile.width*2,tile.height*2), NN)
    tile.save(KIT/(name+".png"))
    parts[name] = tile.size
    return tile

wood = Image.open(ROOT/"sources/woodland.png")
w,h=wood.size
for i,(name,width) in enumerate([("crown",342),("trunk",166),("rock",124),("fern",56)]):
    x,y=i%2,i//2
    part(wood,(x*w//2,y*h//2,(x+1)*w//2,(y+1)*h//2),width,name)
fx=Image.open(ROOT/"sources/fixtures.png")
w,h=fx.size; split=round(w*.63)
frame=part(fx,(0,0,split,h//2),380,"gate-frame")
doors=part(fx,(split,0,w,h//2),128,"doors")
for name,box in [('left',(0,0,doors.width//2,doors.height)),('right',(doors.width//2,0,doors.width,doors.height))]:
    doors.crop(box).save(KIT/('door-'+name+'.png'))
part(fx,(0,h//2,split,h),122,"altar")
part(fx,(split,h//2,w,h),66,"berries")
Image.open(ROOT/"sources/soil.png").resize((730,444),NN).resize((1460,888),NN).save(KIT/"soil.png")
print(parts)
# A second canopy palette shares the same silhouette and branch socket.
crown=np.array(Image.open(KIT/"crown.png"))
r,g,b=crown[:,:,:3].astype(float).transpose(2,0,1)
warm=(r>g+20)&(crown[:,:,3]>0)
crown[:,:,1][warm]=np.minimum(255,g[ warm ]+.34*r[warm]).astype("uint8")
Image.fromarray(crown).save(KIT/"crown-amber.png")
