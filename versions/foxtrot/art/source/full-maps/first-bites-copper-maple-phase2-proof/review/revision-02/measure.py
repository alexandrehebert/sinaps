"""Inspect native render pixels and build the review from uncropped Godot frames."""
import json, re, sys
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont

root=Path(__file__).resolve().parent
e=Path(sys.argv[1]) if len(sys.argv)>1 else root/'reviewed'
old=root.parents[1]
def read(name):return json.loads((e/name).read_text())
def im(name):return Image.open(e/name).convert('RGB')
def array(image):return np.asarray(image,dtype=int)
def font(sz):return ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial.ttf',sz)
def colorim(name):return array(im(name))
def measure_original():
    pixels=array(Image.open(old/'review/ready.png').convert('RGB'))
    sides=[]
    for limits,ref in [((328,337),-4),((1123,1133),4)]:
        strokes=[]
        for x in range(*limits):
            contrast=(pixels[275:650,x]-pixels[275:650,x+ref]).mean(1)
            if np.count_nonzero(contrast>12)>80:strokes.append(x)
        sides.append(float(np.mean(strokes)))
    return sides
native=im('native.png')
meta=read('native-layout.json')
render=colorim('native.png')
m=np.max(abs(render-colorim('boundary-off.png')),axis=2)>5
strokes=np.where(m[340:647].sum(0)>110)[0]
left=float(strokes[(strokes>315)&(strokes<350)].mean())
right=float(strokes[(strokes>1107)&(strokes<1141)].mean())
oldleft,oldright=measure_original()
def pitch(l,r):return (r-l+2*5)/13
assert pitch(left,right)==pitch(oldleft,oldright)==62
view_stats={}
for view in ['native','campaign','wide','tall']:
    md=read(view+'-layout.json'); sw,sh=im(view+'.png').size
    result={'frame':[sw,sh],'logical':md['view'],'board':md['board'],
            'screen_scale':[sw/md['view'][0],sh/md['view'][1]],'solid_sprite_clips':[], 'hud_intersections':[]}
    vw,vh=md['view']
    for name,x,y,w,h in md['shapes']:
        if name.startswith('altar-r'):name='altar-r2'
        else:name=re.sub(r'\d+$','',name)
        png=root/'kit'/(name+'.png')
        if not png.exists(): png=old/'kit'/(name+'.png')
        if not png.exists() or name in ('verge','soil'):continue
        a=np.array(Image.open(png).convert('RGBA'))[:,:,3]>127
        yy,xx=np.where(a);x,y=round(x),round(y)
        if xx.min()+x<0 or yy.min()+y<0 or xx.max()+x>=vw or yy.max()+y>=vh:result['solid_sprite_clips'].append(name)
        caption=next(v for v in md['hud'] if v[0]=='Caption')
        gx=(vw-806)/2
        gy=(vh-558)*0.5
        right_radius=min(gx*0.5,vh*0.5-29)-10
        low_radius=(gy-29)*0.5-10
        rr=min(85,max(34,right_radius,low_radius))
        jx=caption[1]+caption[3]/2
        jy=caption[2]-7-np.ceil(rr)
        if max(right_radius,low_radius)>=34 and ((xx+x-jx)**2+(yy+y-jy)**2<=rr**2).any():
            result['hud_intersections'].append([name,'joystick disc'])
        for control,hx,hy,hw,hh in md['hud']:
            x0=max(x,round(hx));y0=max(y,round(hy));x1=min(x+w,round(hx+hw));y1=min(y+h,round(hy+hh))
            if x0<x1 and y0<y1:
                count=int(a[y0-y:y1-y,x0-x:x1-x].sum())
                if count:result['hud_intersections'].append([name,control,count])
    view_stats[view]=result
    assert not result['solid_sprite_clips'] and not result['hud_intersections'],result
arch=next(s for s in meta['shapes'] if s[0]=='arch');_,x,y,w,h=arch
tex=array(Image.open(root/'kit/arch.png').convert('RGBA'))
opaque=tex[:,:,3]==255
err=(abs(render[y:y+h,x:x+w]-tex[:,:,:3]).max(2))[opaque]
assert err.max()==0
overlay=native.convert('RGBA');lines=Image.new('RGBA',overlay.size);d=ImageDraw.Draw(lines)
ox,oy=meta['board']
for i in range(14):d.line((ox+i*62,oy,ox+i*62,oy+558),fill=(202,231,238,91))
for i in range(10):d.line((ox,oy+i*62,ox+806,oy+i*62),fill=(202,231,238,91))
for dash in meta['dashes']:d.line([(round(ox+x),round(oy+y)) for x,y in dash],fill=(255,196,79,235),width=2)
anchors={}
for item,col,row,x,y in meta['anchors']:
    name=['Crabapple','Berries','Pear'][item]
    cx,cy=ox+62*col+31,oy+62*row+31
    assert (x,y)==(cx,cy-8)
    d.line((cx-7,cy,cx+7,cy),fill='white',width=2);d.line((cx,cy-5,cx,cy+6),fill='white',width=2)
    d.ellipse((x-4,y-4,x+4,y+4),outline='#40ffee',width=2)
    tag=f'{name} ({col},{row})';box=d.textbbox((cx,cy+46),tag,font=font(15),anchor='mt')
    d.rectangle((box[0]-5,box[1]-3,box[2]+5,box[3]+3),fill=(36,24,28,235))
    d.text((cx,cy+46),tag,font=font(15),anchor='mt',fill='white')
    altar_box=next(piece for piece in meta['shapes'] if piece[0].startswith('altar-r') and abs(piece[1]+piece[3]/2-x)<1 and abs(piece[2]+piece[4]-y)<64)
    altar_alpha=np.array(Image.open(root/'kit/altar-r2.png'))[:,:,3]
    ax,ay=altar_box[1:3]
    assert altar_alpha[y+18-ay,x-ax-12:x-ax+13].min()==255
    anchors[name]={'cell':[col,row],'cell_center':[cx,cy],'sprite_origin':[x,y],'alpha_foot_y':y+17}
registered=Image.alpha_composite(overlay,lines).convert('RGB')
registered.save(e/'registered.png')
# Native close-ups remain at their original scale; gutters are separate review space.
groups=[('Charlie • ready',(319,579,577,737)),('Berries • revised',(444,225,635,375)),
    ('Pear • placeholder',(821,225,1012,375)),('Crabapple • placeholder',(633,473,824,623)),
    ('West spreading maple • branch socket and roots',(39,99,286,311)),
    ('East fork • margin and root contact',(1195,547,1459,731)),
    ('Gate • crest to threshold',(625,40,835,177))]
sheet=Image.new('RGB',(966,471),'#241c20');d=ImageDraw.Draw(sheet)
positions=[(10,9),(284,9),(502,9),(726,9),(10,212),(347,212),(665,212)]
for (name,box),(x,y) in zip(groups,positions):
    d.text((x,y),name,font=font(15),fill='#ffe4b9');sheet.paste(native.crop(box),(x,y+23))
sheet.save(e/'native-details.png')
for name,box in [('left-edge',(0,0,320,888)),('right-edge',(1140,0,1460,888))]:
    native.crop(box).save(e/(name+'.png'))
# Film from normal, wall-clock physics. Keep the observed Godot time between captures.
frames=read('live-run.json');assert all(s['before'][3] and s['after'][3] for s in frames)
images=[im(f'live-{i:03d}.png') for i in range(len(frames))]
times=[f['before'][5] for f in frames]; durations=[max(20,b-a) for a,b in zip(times,times[1:])]+[350]
images[0].save(e/'shadow-on-run.webp',save_all=True,append_images=images[1:],duration=durations,loop=0,lossless=True)
panels=sorted(e.glob('panel-*.png'))
if panels:
    imgs=[Image.open(p).convert('RGB') for p in panels]
    imgs[0].save(e/'gate.webp',save_all=True,append_images=imgs[1:],duration=[450]+[50]*(len(imgs)-2)+[650],loop=0,lossless=True)
state=read('route.json')
assert state[-1]['phase']=='WON' and state[-1]['score']==3
perf={}
for p in sorted(e.glob('bench*.json')):
    sample=json.loads(p.read_text());us=np.array(sample['interval_us'])
    perf[p.stem]={'renderer':sample['environment']['renderer'],'frames':len(us),'seconds':round(us.sum()/1e6,2),
        'fps':round(1e6/us.mean(),2),'p99_ms':round(np.percentile(us,99)/1000,2),'over_18ms':int((us>18000).sum()),
        'moving_frames':sample['moving_frames']}
result={'boundary':{'original_strokes':[oldleft,oldright],'new_strokes':[left,right],'native_pitch':pitch(left,right)},
        'viewports':view_stats,'arch_opaque_texels_equal':int(opaque.sum()),'anchors':anchors,'fps':perf}
if (e/'charlie-actor.png').exists():
    silhouette=np.max(abs(colorim('charlie-stone.png')-colorim('charlie-actor.png')),axis=2)>15
    ys,xs=np.where(silhouette)
    assert min(xs)>0 and min(ys)>0 and max(xs)<silhouette.shape[1]-1 and max(ys)<silhouette.shape[0]-1
    result['unobstructed_Charlie_visible_bounds_xyxy']=[int(xs.min()+285),int(ys.min()+548),int(xs.max()+285),int(ys.max()+548)]
(e/'measurements.json').write_text(json.dumps(result,indent=2))
print(json.dumps(result,indent=2))
