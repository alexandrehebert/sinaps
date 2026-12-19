"""Bake final-size textures offline. All placed art uses unit transforms in Godot."""
from pathlib import Path
import json
import numpy as np
from PIL import Image,ImageOps
root=Path(__file__).resolve().parent
old=root.parents[1]/'kit'
kit=root/'kit'
def output(name, src, width):
    h=round(src.height*width/src.width)
    im=src.resize((width,h),Image.Resampling.NEAREST)
    im=ImageOps.expand(im,2,(0,0,0,0))
    im.save(kit/(name+'.png'))
    return im
sheet=Image.open(root/'sources/crowns.png').convert('RGBA')
pixels=np.array(sheet)
r,g,b=pixels[:,:,:3].astype(int).transpose(2,0,1)
pixels[:,:,3]=np.where((g>r+15)&(b>r+15),0,255)
sheet=Image.fromarray(pixels)
bounds={}
for i,(name,width,small) in enumerate([('spreading',211,125),('spire',172,116),('forked',188,134)]):
    im=sheet.crop((sheet.width*i//3,0,sheet.width*(i+1)//3,sheet.height))
    bounds[name]=im.getbbox()
    assert 0<bounds[name][0]<bounds[name][2]<im.width
    im=im.crop(bounds[name])
    for suffix,w in [('',width),('-low',small)]: output(name+suffix,im,w)
for name,src,width in [('root','trunk',96),('root-low','trunk',72),('arch','gate-frame',187),('altar-r2','altar',114),('fern-low','fern',39),('stone-low','rock',68)]:
    output(name,Image.open(old/(src+'.png')).convert('RGBA'),width)
# Match the native opening in the arch by using uniformly sized halves of the whole door.
doors=Image.open(old/'doors.png').convert('RGBA').resize((70,82),Image.Resampling.NEAREST)
for i,name in enumerate(['panel-left','panel-right']):
    ImageOps.expand(doors.crop((35*i,0,35*(i+1),82)),2,(0,0,0,0)).save(kit/(name+'.png'))
(root/'sources/extraction.json').write_text(json.dumps(bounds,indent=2))
# Register the source with the same scale on both axes. Darker floor litter joins
# the existing clean soil; the entire verge can be hidden along with the woodland.
floor=Image.open(root/'sources/forest-floor.png').convert('RGB')
h=round(floor.height*1460/floor.width)
native=floor.resize((1460,h),Image.Resampling.NEAREST)
native=ImageOps.pad(native,(1460,888),method=Image.Resampling.NEAREST)
rgb=np.array(native,dtype=float)
y,x=np.ogrid[:888,:1460]
edge=np.minimum(np.minimum(x/290,(1459-x)/290),np.minimum(y/175,(887-y)/128))
opacity=np.clip((1.25-edge)*1.8,0,1)
# In the periphery, the leaf bed sits in shade under the individual upright trees.
rgb=rgb*(0.56+0.20*np.clip(edge,0,1))[:,:,None]+np.array([10,4,7])
layer=Image.fromarray(rgb.astype('uint8')).convert('RGBA')
layer.putalpha(Image.fromarray(np.uint8(238*opacity)))
# Extend the outer woodland material into portrait outboard space. Its reflection
# occupies only the first 110 px, fading into the continuous dark earth.
extended=Image.new('RGBA',(1460,888+2*550))
extended.paste(layer,(0,550))
for top in (True,False):
    band=layer.crop((0,0 if top else 778,1460,110 if top else 888)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    # Continue the floor with 1x reflected soil grain and broad, quiet banks.
    soil=Image.open(old/'soil.png').convert('RGB')
    land=np.array(soil.crop((0,80 if top else 240,1460,630 if top else 790)),dtype=float)
    if top: land=land[::-1]
    yy,xx=np.ogrid[:550,:1460]
    grain=(land[:,:,0]-84)*0.32
    edge_depth=np.minimum(xx,1459-xx)/500
    mottled=grain+np.minimum(edge_depth,1)*8
    values=np.stack([50+mottled,24+mottled*.48,27+mottled*.32],axis=2)
    ext=Image.fromarray(np.uint8(values.clip(0,255))).convert('RGBA')
    ext.putalpha(244)
    for k in range(110):
        edge_y=109-k if top else k
        row=band.crop((0,edge_y,1460,edge_y+1))
        fade=Image.new('L',(1460,1),round(255*(1-k/110)))
        ext.paste(row,(0,549-k if top else k),fade)
    extended.paste(ext,(0,0 if top else 1438))
extended.save(kit/'verge.png')
