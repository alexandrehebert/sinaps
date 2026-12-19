"""Native part catalog and reusable-prefab specimens. Requires only candidate assets."""
from assemble import *
import html
from collections import defaultdict
R=D/'review'
def bounds(nodes,shadow=True):
    boxes=[]
    for z,n,x,y,sg,_ in rows(nodes):
        if 'contact' in n:
            if shadow:
                rx,ry=[i*2 for i in n['contact']];boxes.append((x-rx,y-ry,x+rx+1,y+ry+1))
            continue
        w,h=P[n['sprite']]['size'];a,b=P[n['sprite']]['pivot'];a=a if sg>0 else w-a
        boxes.append((x-a,y-b,x-a+w,y-b+h))
    return [f(q[i] for q in boxes) for i,f in enumerate([min,min,max,max])]
def specimen(key):
    ns=G[key];a,b,c,d=bounds(ns)
    im=render(ns,(c-a+8,d-b+8),(4-a,4-b))
    im.save(R/(key+'.png'))
    return im
keys=['rooted-hero-maple','first-bites-gate','red-fork-maple','copper-column','leaning-ember','brook-grove','upland-grove','broad-offering','river-spur','ravine-ledge','sanctuary-seat']
for key in keys:specimen(key)
font=lambda n:ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial.ttf',n)
def contact_sheet(assets,cols=3):
    widths=[max(im.width for k,im in assets[i::cols])+14 for i in range(cols)]
    heights=[max(im.height for k,im in assets[i:i+cols])+47 for i in range(0,len(assets),cols)]
    im=Image.new('RGB',(sum(widths),sum(heights)),'#33292b');d=ImageDraw.Draw(im)
    for idx,(name,obj) in enumerate(assets):
        i=idx%cols;j=idx//cols;x=sum(widths[:i]);y=sum(heights[:j]);w=widths[i];h=heights[j]
        im.paste(obj,(x+(w-obj.width)//2,y+(h-35-obj.height)//2),obj)
        d.text((x+8,y+h-30),name,font=font(16),fill='#f5dfbc')
    return im
contact_sheet([(k,A[k]) for k in ['carmine-umbrella','hanging-copper','leaning-crimson','crooked-bole','running-root','forked-limb','sumac-shrub','sickle-fern','wood-aster','ochre-boulder','windfall-log','maple-litter','plinth-top','bronze-ring','votive-pillar']]).save(R/'native-selection.png')
contact_sheet([(k,specimen(k)) for k in ['red-fork-maple','copper-column','leaning-ember','river-spur','ravine-ledge','sanctuary-seat']]).save(R/'prefab-selection.png')
# Move an entire tree between two locations without repainting soil. Undo exactly.
size=(880,464)
ground=G['woodland-floor']
fixed=[art('ochre-boulder',212,183,2),art('sickle-fern',225,190,3),art('fallen-spray',186,196,4)]
start=[prefab('red-fork-maple',104,207,6)]
end=[prefab('red-fork-maple',335,193,6)]
before=render(ground+fixed+start,size);after=render(ground+fixed+end,size);empty=render(ground+fixed,size)
allframes=[before,after,empty]
for name,im in zip(['move-from','move-to','vacated'],allframes):im.save(R/(name+'.png'))
before.save(R/'move.webp',save_all=True,append_images=[after,empty],duration=[1000,1000,800],loop=0,lossless=True)
a,b,c,d=bounds(start);e,f,g,h=bounds(end)
assert c<e and after.crop((a,b,c,d)).tobytes()==empty.crop((a,b,c,d)).tobytes()
assert before.crop((e,f,g,h)).tobytes()==empty.crop((e,f,g,h)).tobytes()
# 2x2 terrain seam check, including interior/outer corner vocabulary.
import numpy as np
edges={}
for u in range(4):
    for v in range(4):
        m=np.asarray(A['clay-'+str(u)],dtype=int);n=np.asarray(A['clay-'+str(v)],dtype=int)
        edges[f'{u}/{v}']=int(max(abs(m[:,-1]-n[:,0]).max(),abs(m[-1]-n[0]).max()))
assert max(edges.values())<=2
riverseams={}
for typ in ['stream','chasm']:
    for left in ['spur','bend','shelf']:
        for right in ['spur','bend','shelf']:
            a=np.asarray(A[typ+'-'+left]);b=np.asarray(A[typ+'-'+right])
            err=int(np.any(a[-1]!=b[0],axis=1).sum());riverseams[f'{typ}-{left}/{right}']=err
(D/'review/checks.json').write_text(json.dumps(dict(terrain_max_channel_delta=max(edges.values()),join_changed_texels=riverseams,restored_ground_after_move=True),indent=2))
usage=defaultdict(list)
for k,ns in G.items():
    for z,n,x,y,sg,path in rows(ns):
        if 'sprite' in n and (k,z) not in usage[n['sprite']]:usage[n['sprite']].append((k,z))
for k,p in P.items():
    p['depth_by_assembly']=usage[k]
    p['contact']='local soil/receiver contact' if p['material'] in ['understory','flower','rock','standing bark','altar stone','fallen wood','shrub'] else 'local mount; seat or joint supplied by assembly'
(D/'library.json').write_text(json.dumps(P,indent=2))
def tree(n,indent=''):
    for c in n:
        k=c.get('socket') or c.get('prefab') or c.get('sprite') or 'contact polygon'
        yield f"{indent}{k}   {tuple(round(2*v) for v in c['at'])}   z {c['z']}"
        if c.get('children'):yield from tree(c['children'],indent+'  ')
(D/'hierarchy.md').write_text('# Forest construction\n\nPositions are native pixels relative to the parent. Draw order adds the parent’s z value. The corresponding Godot resources are in prefabs/.\n\n'+'\n'.join('## '+k+'\n\n```text\n'+'\n'.join(tree(n))+'\n```\n' for k,n in G.items()))
def card(k):
    p=P[k]
    return f'<article><div class="well"><img loading="lazy" src="sprites/{k}.png" alt="{k}"></div><h3><a href="sprites/{k}.png">{k}</a></h3><small>{p["size"][0]} × {p["size"][1]} px · pivot {p["pivot"]}</small><small>{p["material"]} · {p["owner"]}</small><details><summary>Sockets and placement</summary>{html.escape(str(p["sockets"]))}<br>{html.escape(str(p["depth_by_assembly"]))}</details></article>'
page="""<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Forest · drawn art library</title><style>
*{box-sizing:border-box}body{margin:auto;max-width:1500px;padding:24px;background:#282226;color:#f5e5cf;font:16px system-ui}h1,h2{font-family:Georgia,serif;font-weight:normal}h1{font-size:42px}a{color:#fec785}p{max-width:80ch}section{display:grid;grid-template-columns:repeat(auto-fill,minmax(238px,1fr));gap:12px}article{padding:10px;background:#352b2d}h3{font-size:16px;margin:8px 0}small{display:block}img{image-rendering:pixelated}details{overflow-wrap:anywhere;font-size:13px}.well,#stage{background:repeating-conic-gradient(#453b3f 0% 25%,#50464a 0% 50%) 0 0/20px 20px}.well{height:170px;overflow:auto}nav{display:flex;flex-wrap:wrap;gap:14px}#stage{position:relative;width:min(100%,1000px);height:480px;overflow:hidden;touch-action:none;border:1px solid #756269}#drag{position:absolute;cursor:grab;max-height:94%;max-width:98%;object-fit:contain;user-select:none}select,button{font:inherit;padding:5px}label{display:inline-block;margin:8px 12px 8px 0}</style>
<h1>Forest · drawn art library</h1><nav><a href="review/comparison.png">Painting and Godot frame</a><a href="review/blend.png">50% blend</a><a href="review/difference.png">RGB difference</a><a href="hierarchy.md">Scene hierarchy</a><a href="library.json">Native manifest</a></nav>
<h2>Move an assembly</h2><p>Drag the tree or landmark across either surface. The checkerboard reveals its complete silhouette. The clay option repeats a native soil tile. The saved move test uses the actual child sprites, ground and stationary neighbors.</p><label>Assembly <select id="pick"></select></label><button id="surface">Switch surface</button> <a href="review/move.webp">View move and removal test</a><div id="stage"><img id="drag" draggable="false" alt="Movable assembly"></div><h2>Native sprites</h2><p>Each well displays the original PNG at native size. Scroll inside large wells or open the PNG. Socket and pivot coordinates start at the texture’s top-left corner.</p><section>"""
js="""<script>const keys=KEYS; const pick=document.getElementById('pick'),pic=document.getElementById('drag'),stage=document.getElementById('stage');let tiled=false; keys.forEach(k=>pick.add(new Option(k,k)));function show(){pic.src='review/'+pick.value+'.png';pic.style.left='34px';pic.style.top='12px'}pick.onchange=show;show();document.getElementById('surface').onclick=()=>{tiled=!tiled;stage.style.backgroundImage=tiled?"url('sprites/clay-0.png')":'';stage.style.backgroundSize=tiled?'124px 124px':''};let dx=0,dy=0;pic.onpointerdown=e=>{dx=e.clientX-pic.offsetLeft;dy=e.clientY-pic.offsetTop;pic.setPointerCapture(e.pointerId)};pic.onpointermove=e=>{if(!pic.hasPointerCapture(e.pointerId))return;pic.style.left=(e.clientX-dx)+'px';pic.style.top=(e.clientY-dy)+'px'}</script>"""
(D/'atlas.html').write_text(page+''.join(card(k) for k in P)+'</section>'+js.replace('KEYS',json.dumps(keys)))
