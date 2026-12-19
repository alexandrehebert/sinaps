"""Evaluate the real scene at native registration. The reference is used only here."""
from pathlib import Path
import json, html, math
from PIL import Image,ImageDraw,ImageFont
import numpy as np
D=Path(__file__).resolve().parent;R=D/'review'
m=json.loads((D/'manifest.json').read_text()); box=m['aperture']; parts=m['parts']
ref=Image.open(D.parent/'first-bites-copper-maple-phase1-v2/first-bites-clean.png').convert('RGB').crop(box)
def shot(k):return Image.open(R/(k+'.png')).convert('RGB')
live=shot('godot');assert live.size==ref.size==(782,266)
ref.save(R/'reference-region.png')
font=lambda n:ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial.ttf',n)
def pair(im1,im2,l1,l2,name):
    o=Image.new('RGB',(1576,308),'#302729');d=ImageDraw.Draw(o)
    for x,im,label in [(0,im1,l1),(794,im2,l2)]:d.text((x+8,10),label,font=font(19),fill='#fce9d4');o.paste(im,(x,42))
    o.save(R/name)
pair(ref,live,'Approved First Bites · native region','Maple and gate slice · Godot at 1×','comparison.png')
Image.blend(ref,live,.5).save(R/'overlay.png')
a,b=[np.asarray(im,dtype='int16') for im in [ref,live]]
delta=np.abs(a-b);Image.fromarray(delta.astype('uint8')).save(R/'difference.png')
rgb=lambda k:np.asarray(shot(k))
home=rgb('godot'); moved=rgb('moved'); shared=rgb('shared'); empty=rgb('empty')
old=np.any(home!=empty,axis=2);new=np.any(moved!=empty,axis=2)
assert old.any() and new.any() and not (old&new).any()
assert np.array_equal(moved[old],empty[old]) and np.array_equal(home[new],empty[new])
assert np.array_equal(shared[new],moved[new]) and np.array_equal(shared[old],home[old])
assert np.array_equal(home,rgb('restored')) and not np.array_equal(home,rgb('behind-fork'))
tile=np.asarray(Image.open(D/'sprites/soil.png')).astype('int16')
seam=int(max(np.abs(tile[:,-1]-tile[:,0]).max(),np.abs(tile[-1]-tile[0]).max()))
(R/'checks.json').write_text(json.dumps(dict(source_box=box,native_size=live.size,excluded_pixels=0,mean_abs_rgb_delta=round(float(delta.mean()),2, ),
  exact_pixels=int((delta.max(2)==0).sum()),repeat_tile_max_channel_step=seam,fern_delta_native=[164,70],vacated_pixels_exact=int(old.sum()),
  second_fern_rendered=True,restored_frame_exact=True),indent=2))
frames=[shot(k) for k in ['godot','moved','shared','empty','restored']]
frames[0].save(R/'move-and-reuse.webp',save_all=True,append_images=frames[1:],duration=[1200,1200,1300,950,1100],loop=0,lossless=True)
pair(live,shot('behind-fork'),'Front fork planted','Front fork lifted · rear bough and masonry exposed','root-lift.png')
order=['red-fan','copper-fan','red','copper','red-sprig','buttress','fork','rear-bough','stone','fern','crossbar','arch','west-door','east-door','soil','diagonal-light']
colors=Image.new('RGB',(24,24),'#544a4e');dr=ImageDraw.Draw(colors);dr.rectangle((0,0,11,11),fill='#60565a');dr.rectangle((12,12,23,23),fill='#60565a')
groups=[['red-fan','copper-fan','red-sprig'],['buttress','fork','rear-bough'],['stone','fern','arch','west-door','east-door']]
sheets=[]
for keys in groups:
    h=max(parts[k]['size'][1] for k in keys)+52;w=sum(parts[k]['size'][0]+24 for k in keys)
    sheets.append((keys,w,h))
sheet=Image.new('RGB',(max(t[1] for t in sheets),sum(t[2] for t in sheets)),'#30272c')
y=0
for keys,_,h in sheets:
    x=0
    for k in keys:
        im=Image.open(D/'sprites'/(k+'.png')).convert('RGBA');w=im.width+24
        bg=Image.new('RGB',(w-4,h-35))
        for i in range(0,bg.width,24):
            for j in range(0,bg.height,24):bg.paste(colors,(i,j))
        bx=(bg.width-im.width)//2;by=(bg.height-im.height)//2
        bg.paste(im,(bx,by),im);sheet.paste(bg,(x,y));ImageDraw.Draw(sheet).text((x+5,y+h-28),k,font=font(16),fill='#ffe6ce');x+=w
    y+=h
sheet.save(R/'parts.png')
cards=[]
for k in order:
    p=parts[k];sz=' × '.join(map(str,p['size']));role=html.escape(p['role'])
    cards.append(f'<article><div class="well"><img draggable="false" src="sprites/{k}.png" alt="{k}"></div><h3><a href="sprites/{k}.png">{k}</a></h3><small>{sz} px · pivot {p["pivot"]}</small><small>{role}</small></article>')
page='''<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>First Bites · maple threshold</title>
<style>*{box-sizing:border-box}body{max-width:1650px;margin:auto;padding:24px;background:#282226;color:#f5e5cf;font:16px system-ui}h1,h2{font:normal 32px Georgia,serif}a{color:#ffc47c}nav{display:flex;flex-wrap:wrap;gap:15px}p{max-width:83ch}img{image-rendering:pixelated}.stage{max-width:100%;height:266px;overflow:auto}.stack{width:782px;height:266px;position:relative}.stack img{position:absolute;inset:0;width:782px}.well,#tray{background:repeating-conic-gradient(#51464c 0 25%,#60555b 0 50%) 0 0/24px 24px}.well{height:205px;overflow:auto}section{display:grid;grid-template-columns:repeat(auto-fit,minmax(255px,1fr));gap:12px}article{padding:9px;background:#372d30}small{display:block}h3{margin:8px 0}#tray{height:278px;position:relative;overflow:hidden;touch-action:none}#part{position:absolute;cursor:grab;user-select:none}button,input,select{font:inherit}label,button{margin:6px 10px 6px 0}</style>
<h1>First Bites · maple threshold</h1><nav><a href="review/comparison.png">Same-scale comparison</a><a href="review/move-and-reuse.webp">Godot relocation test</a><a href="review/root-lift.png">Lift the root</a><a href="review/difference.png">RGB difference</a><a href="manifest.json">Placements and pivots</a></nav><h2>Registration</h2><div class="stage"><div class="stack"><img src="review/reference-region.png" alt="Approved region"><img id="live" src="review/godot.png" alt="Isolated slice" style="opacity:.5"></div></div><label>Painting → Godot <input id="blend" type="range" min="0" max="100" value="50"></label>
<h2>Try a sprite on a different surface</h2><p>Drag the sprite. Switch between transparency and repeated clay to inspect its perimeter. The saved fern test uses the actual Godot prefab, including its separate contact shadow.</p><select id="choice" aria-label="Choose a sprite"></select><button id="surface">Switch surface</button><div id="tray"><img draggable="false" id="part" alt="Movable sprite"></div><h2>Native sprite library</h2><p>Open a PNG for the complete transparent asset. The wells are scrollable at native size. Soil is opaque by design. The arch and both door leaves share the threshold pivot.</p><section>'''
js='''</section><script>const el=k=>document.getElementById(k);const list=KEYS;for(const k of list)el('choice').add(new Option(k,k));function select(){const im=el('part');im.src='sprites/'+el('choice').value+'.png';im.style.left='38px';im.style.top='22px'}select();el('choice').onchange=select;el('blend').oninput=e=>el('live').style.opacity=e.target.value/100;let clay=false;el('surface').onclick=()=>{clay=!clay;el('tray').style.backgroundImage=clay?"url('sprites/soil.png')":'';el('tray').style.backgroundSize=clay?'128px 128px':''};const pic=el('part');let dx,dy;pic.onpointerdown=e=>{dx=e.clientX-pic.offsetLeft;dy=e.clientY-pic.offsetTop;pic.setPointerCapture(e.pointerId)};pic.onpointermove=e=>{if(pic.hasPointerCapture(e.pointerId)){pic.style.left=e.clientX-dx+'px';pic.style.top=e.clientY-dy+'px'}};</script>'''
(D/'gallery.html').write_text(page+''.join(cards)+js.replace('KEYS',json.dumps(order)))
