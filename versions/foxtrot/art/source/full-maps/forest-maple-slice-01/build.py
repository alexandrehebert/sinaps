"""Prepare generated standalone art and register it at native game scale."""
import json, math
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
D=Path(__file__).resolve().parent
S=D/'sprites'; R=D/'review'; parts={}; images={}
# All positions are original First Bites pixels. The aperture stops above the berries.
BOX=(54,0,836,266)
def save(name,img,pivot,role):
    img.save(S/(name+'.png'));images[name]=img
    parts[name]=dict(size=list(img.size),pivot=list(pivot),role=role)
def sprite(key,source,width,contact,mul=(1,1,1),add=(0,0,0)):
    im=Image.open(D/'sources'/(source+'.png')).convert('RGBA')
    mask=im.getchannel('A').point(lambda x:255 if x>=150 else 0)
    im=im.crop(mask.getbbox())
    h=max(1,round(width/2*im.height/im.width))
    im=im.resize((width//2,h),Image.Resampling.LANCZOS)
    a=np.array(im);alpha=a[:,:,3]>=148
    rgb=np.clip(a[:,:,:3].astype(float)*mul+add,0,255).astype('uint8')
    # Quantize foreground alone, so hidden RGB never pollutes the visible palette.
    swatch=Image.fromarray(rgb[alpha][None,:,:]).quantize(44,method=Image.Quantize.MEDIANCUT)
    mapped=Image.fromarray(rgb).quantize(palette=swatch,dither=Image.Dither.NONE).convert('RGBA')
    mapped.putalpha(Image.fromarray((alpha*255).astype('uint8')))
    im=mapped.resize((width,2*h),Image.Resampling.NEAREST)
    save(key,im,(round(width*contact[0]),round(2*h*contact[1])),role[key])
role={'red':'branch seat · canopy','copper':'branch seat · canopy','red-sprig':'branch seat · small growth','buttress':'planted toe · static wood','rear-bough':'wood junction · behind buttress','gate':'threshold · fixed architecture','crossbar':'beam seat · behind arch','stone':'soil contact · fixed','fern':'soil contact · rooted foliage'}
role.update({'fork':'wood junction · front root','red-fan':'branch seat · canopy','copper-fan':'branch seat · canopy'})
sprite('fork','fork-refined',138,(.79,.98),(.94,.83,.79))
sprite('red-fan','fan',184,(.50,.73),(.97,.88,.87))
sprite('copper-fan','copper-fan',212,(.49,.75),(1.02,.89,.80))
sprite('red','red',218,(.54,.77),(.90,.66,.78))
sprite('copper','copper',238,(.52,.75),(1.04,.86,.75))
sprite('red-sprig','red',86,(.54,.9),(.81,.61,.76))
sprite('buttress','root',344,(.79,.96),(.90,.81,.82))
sprite('rear-bough','bough',350,(.89,.92),(.82,.75,.79))
sprite('gate','gate',190,(.5,.99),(.97,.87,.81))
sprite('crossbar','lintel',274,(.5,.5),(.91,.80,.76))
sprite('stone','stone',98,(.55,.95),(.94,.83,.78))
sprite('fern','fern-refined',120,(.49,.98),(.83,.77,.74))
# Periodic earth, with gentle drifting clay pigment. It contains no silhouettes or light patches.
n=64;y,x=np.mgrid[:n,:n];u=2*math.pi*x/n;v=2*math.pi*y/n
field=1.35*np.sin(u+v)+1.0*np.cos(2*v-u)+.66*np.sin(3*u+v)+.38*np.cos(4*v-2*u)
rng=np.random.default_rng(823);grain=rng.normal(0,.48,(n,n))
rgb=np.stack([93+field+grain,33+field*.46+grain*.48,18+field*.18+grain*.34],axis=2)
soil=Image.fromarray(np.uint8(np.rint(rgb))).convert('RGBA').resize((128,128),Image.Resampling.NEAREST)
save('soil',soil,(0,0),'repeat in both axes · unlit terrain')
# Break down the newly painted architectural fixture. The inner contour is defined
# in its own local space. Both door leaves seat behind the dark inside bevel.
gate=images.pop('gate');gate_info=parts.pop('gate')
aw,ah=gate.size;yy,xx=np.mgrid[:ah//2,:aw//2];xx=2*xx+1;yy=2*yy+1
arc=106-56*np.sqrt(np.maximum(0,1-((xx-94)/61)**2))
inside=(xx>=34)&(xx<=154)&(yy>=arc)&(yy<ah-3)
inside=np.repeat(np.repeat(inside,2,0),2,1)
arr=np.array(gate)
for k,mask in [('arch',~inside),('west-door',inside&(np.arange(aw)[None,:]<96)),('east-door',inside&(np.arange(aw)[None,:]>=96))]:
    buf=arr.copy();buf[~mask]=0
    piece=Image.fromarray(buf);box=piece.getbbox()
    pivot=[gate_info['pivot'][j]-box[j] for j in range(2)]
    save(k,piece.crop(box),pivot,'threshold socket · '+ ('arch masonry' if k=='arch' else 'door panel with ring'))
(S/'gate.png').unlink(missing_ok=True)
# Broad diffuse clay light with separate pools of direct light on one material decal.
# Its shape is defined locally; it carries no earth or tree pixels.
w,h=305,111;Y,X=np.mgrid[:h,:w]
u=(X-137)/142;v=(Y-49-.23*(X-137))/43
glow=np.maximum(0,1-u*u-v*v)**1.25
# A second soft pool under the near crown widens the warm reflection below the
# two sharp openings. The outer edge of the decal fades to transparent.
near=np.maximum(0,1-((X-71)/80)**2-((Y-51-.20*(X-71))/52)**2)**1.45
glow=np.minimum(1.28,glow+.88*near)
img=Image.new('RGBA',(w,h));img.putdata([(174,54,13,int(81*q)) for q in glow.ravel()])
def patch(points,alpha,shade,softness):
    m=Image.new('L',(w,h));ImageDraw.Draw(m).polygon(points,fill=255)
    f=np.array(m.filter(ImageFilter.GaussianBlur(softness)))/255
    strength=(.77+.18*np.sin(X/25+Y/35)+.05*np.cos(Y/6))
    overlay=Image.new('RGBA',(w,h),shade);overlay.putalpha(Image.fromarray(np.uint8(np.clip(f*strength*alpha,0,255))))
    img.alpha_composite(overlay)
patch([(24,32),(36,30),(49,31),(62,33),(78,37),(91,44),(103,52),(89,53),(69,52),(50,49),(34,45),(25,41),(21,37),(21,34)],245,(238,78,10),.65)
patch([(52,19),(63,16),(73,16),(91,19),(107,24),(119,30),(128,36),(103,37),(85,34),(69,31),(55,25)],248,(231,73,11),.7)
patch([(117,19),(137,17),(156,21),(177,28),(188,34),(171,34),(149,32),(126,26)],118,(192,60,15),2.2)
patch([(92,52),(109,50),(128,52),(148,58),(163,65),(143,65),(117,62),(103,59)],105,(189,59,13),1.6)
patch([(58,73),(76,72),(89,75),(101,81),(79,81),(64,78)],48,(177,54,12),2)
save('diagonal-light',img.resize((2*w,2*h),Image.Resampling.NEAREST),(0,0),'material decal · fixed sunlight')
# Each record is an independent node. Shadows are receiver geometry attached to an owner.
layers=[]
def place(group,key,x,y,z,tint=1,flip=False,contact=None):
    layers.append(dict(group=group,key=key,at=[x,y],z=z,tint=tint,flip=flip,contact=contact))
place('Floor','diagonal-light',190,154,-80)
# Rear canopy is kept in separate instances, with local shade modulation.
for key,x,y,z,t in [('red',110,69,-55,.51),('copper',202,32,-51,.61),('red',292,30,-53,.46),('red',412,49,-53,.48),('red',504,22,-52,.55)]:
    place('RearCanopy',key,x,y,z,t)
place('Maple','rear-bough',574,134,-34,.91,False,[125,19])
place('Maple','buttress',589,173,-22,.88,False,[115,13])
place('Maple','rear-bough',871,151,-35,.82,True,[102,14])
place('Maple','buttress',868,180,-23,.96,True,[100,13])
place('Maple','fork',622,185,-17,1,False,[54,7])
place('Gate','crossbar',670,22,-16)
place('Gate','crossbar',784,22,-16,1,True)
place('Gate','west-door',730,179,-14)
place('Gate','east-door',730,179,-14)
place('Gate','arch',730,179,-12,1,False,[83,9])
place('Understory','red-sprig',437,165,-13,.94,False,[30,5])
place('Understory','stone',285,176,-11,1,False,[42,6])
place('Understory','fern',339,169,-9,1,False,[17,4])
place('Canopy','red',79,147,3,.82)
place('RearCanopy','red-fan',161,134,-43,.59)
place('RearCanopy','red-fan',8,212,-44,.67)
place('Canopy','red',134,234,4,.67)
place('Canopy','red-fan',155,215,5)
place('Canopy','red',399,34,2,.92)
place('Canopy','copper',190,65,3,.78)
place('Canopy','copper-fan',196,48,4)
def painted(k,t=1,flip=False):
    im=images[k]
    if t!=1:
        a=np.array(im);a[:,:,:3]=np.rint(a[:,:,:3]*t).astype('uint8');im=Image.fromarray(a)
    return im.transpose(Image.Transpose.FLIP_LEFT_RIGHT) if flip else im
def offset(p):
    x,y=p['at'];w,h=parts[p['key']]['size'];px,py=parts[p['key']]['pivot']
    return (x-(w-px if p['flip'] else px),y-py)
def render(omit=None,move=None):
    x0,y0,x1,y1=BOX;out=Image.new('RGBA',(x1-x0,y1-y0))
    for x in range(0,x1,128):
        for y in range(0,y1,128):out.alpha_composite(soil,(x-x0,y-y0))
    # Soft woodland occlusion is cast from the rear tree line, distinct from clay.
    Y,X=np.mgrid[:out.height,:out.width];a=np.clip((187-Y)/48,0,1)
    back=Image.new('RGBA',out.size,(48,20,20));back.putalpha(Image.fromarray(np.uint8(230*a*a*(3-2*a))));out.alpha_composite(back)
    for p in sorted(layers,key=lambda p:p['z']):
        k=p['key']
        if k==omit:continue
        dx,dy=move[1] if move and move[0]==k else (0,0)
        x,y=offset(p);X0,Y0=p['at']
        if p['contact']:
            rx,ry=p['contact'];sh=Image.new('RGBA',(rx*2+10,ry*2+10));sd=ImageDraw.Draw(sh)
            for i in range(4):sd.ellipse((3+rx*i*.11,3+ry*i*.1,3+rx*(2-i*.11),3+ry*(2-i*.1)),fill=(40,13,9,20+i*20))
            out.alpha_composite(sh.filter(ImageFilter.GaussianBlur(2)),(X0-rx-x0+dx,Y0-ry-y0+dy))
        out.alpha_composite(painted(k,p['tint'],p['flip']),(x-x0+dx,y-y0+dy))
    return out
if __name__=='__main__':
    (D/'manifest.json').write_text(json.dumps(dict(aperture=BOX,parts=parts,placements=layers),indent=2))
    render().save(R/'assembled.png')
