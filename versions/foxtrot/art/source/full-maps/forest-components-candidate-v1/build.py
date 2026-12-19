"""Build editor-visible scene resources and review plates. No writes to dependencies."""
from pathlib import Path
import json, os, re, sys
from collections import defaultdict
from copy import deepcopy
from PIL import Image, ImageDraw, ImageFont
import numpy as np
from materials import author

ROOT=Path(__file__).resolve().parent
FOX=ROOT.parents[3]
OLD=ROOT.parent/'first-bites-copper-maple-phase2-proof/review/revision-04'
V1=FOX/'game/sluice/art/biomes/forest-kit-v1'
SOURCE=ROOT.parent/'forest-kit-v1'
C=json.loads((OLD/'kit.json').read_text())
maps=['first-bites','the-key','portal-crossing','vortex-riff','threefold-gate']
manifest={}
graphs={}
imgs={}
def read(p):return json.loads(p.read_text())
def dump(p,data):p.write_text(json.dumps(data,indent=2)+'\n')
def uri(p):return os.path.relpath(p,ROOT)
def asset(k,path,pivot,mat,owner='static',sockets=None,scope='portable',region=None):
    im=Image.open(path).convert('RGBA')
    if region: im=im.crop(region)
    imgs[k]=im
    manifest[k]=dict(source=uri(path),size=list(im.size),pivot=list(pivot),material=mat,motion=owner,
                     sockets=sockets or {'contact':list(pivot)},scope=scope,region=region)
def node(name,xy=(0,0),children=None,**values):
    return dict(name=name,xy=list(xy),children=children or [],**values)
def s(key,x=0,y=0,z=0,**kw):return node(kw.pop('name',key),(x,y),asset=key,z=z,**kw)
def inst(key,x=0,y=0,name=None):return node(name or key,(x,y),prefab=key)
def ref(key,children):graphs[key]=node(key,children=children)
def sock(name,x,y):return node(name,(x,y),socket=True)
def module(name,ch):ref(name,ch);return inst(name)
def existing(k,path,anchor,mat,owner,region=None):
    im=Image.open(path).convert('RGBA')
    if region:im=im.crop(region)
    box=im.getbbox()
    ox,oy=region[:2] if region else (0,0)
    rect=[ox+box[0],oy+box[1],ox+box[2],oy+box[3]]
    asset(k,path,(anchor[0]-box[0],anchor[1]-box[1]),mat,owner,region=rect)

author(ROOT/'primitives')
for k,p in C['parts'].items():
    asset(k,OLD/'kit'/f'{k}.png',p['pivot'],p['family'],p['motion'],p['sockets'],p['scope'])
for f in sorted((ROOT/'primitives').glob('*.png')):
    k=f.stem
    if k.endswith('-bed'):continue
    w,h=Image.open(f).size
    edge=k.startswith(('shore-','cliff-'))
    pivot=(0,0) if edge or k in ('river-water','ravine-depth') else (w//2,h-2)
    owner={'plate-down':'plate state','plate-rest':'plate state','water-thread':'stream drift'}.get(k,'static')
    sockets={'north':[0,0],'south':[0,62]} if edge else None
    asset(k,f,pivot,'waterline' if k.startswith(('shore','water','river')) else 'cut stone' if not k.startswith('ravine') else 'deep shadow',owner,sockets)
# Real planting pivots from the production Sprite2D scenes.
native_pivots={}
for f in V1.glob('*.tscn'):
    for block in f.read_text().split('[node ')[1:]:
        texture=re.search(r'texture = ExtResource\("([^"]+)"\)',block)
        offset=re.search(r'offset = Vector2\((-?\d+), (-?\d+)\)',block)
        if texture and offset:native_pivots[texture[1]]=[-int(offset[1]),-int(offset[2])]
for k in ['fern','fan-fern','creeping-fern','low-moss-stone','boulder','ground-leaves','exposed-roots','fallen-branch','oak','forked-oak','sprig']:
    f=V1/f'{k}.png'
    if k not in native_pivots:
        # Production bake centers its crops around the world anchor; inspect placement output.
        entry=read(SOURCE/'kit.json')['pieces'][k]; pts=entry['cutout']
        pivot=[entry['anchor'][j]-min(p[j] for p in pts) for j in (0,1)]
    else:pivot=native_pivots[k]
    asset('v1-'+k,f,pivot,'inherited '+k,'plant tips' if 'fern' in k or k=='sprig' else 'static')
keydir=FOX/'game/sluice/art/key-exit-v2'
for ident,file,pivot,mat,owner in [
    ('key','key-pickup',(68,94),'brass','pickup'),('lock','door-locked',(68,94),'iron and bronze','lock state'),
    ('unlocked','door-open',(68,94),'bronze passage','lock state'),('monument','door-monument',(93,120),'masonry','static'),
    ('paving','door-paving',(93,100),'flagstone','static'),('key-in-lock','key-in-lock',(7,22),'brass','lock state')]:
    existing(ident,keydir/(file+'.png'),pivot,mat,owner)
for k in ['east','north','south']:
    f=FOX/f'debug/sluice/autumn/maple/ridge/arrow_{k}.png'
    im=Image.open(f)
    existing('carving-'+k,f,(im.width//2,im.height//2),'carved ground','static')
for i in range(7):
    existing('riff-guide-'+str(i),FOX/'game/sluice/art/biomes/forest-painted-vortex-riff-arrows.png',
             (28,22),'carved ground','static',(56*i,0,56*(i+1),44))
seal=FOX/'game/sluice/art/biomes/forest-portal-seal-vortex-paint.png'
for row,name in enumerate(['inlet','outlet']):
    for frame in range(8):
        x=232*frame;y=232*row
        existing(f'{name}-{frame}',seal,(116,116),'portal surface','vortex phase',(x,y,x+232,y+232))
for k in ['red-west-low','east-gold-low','west-fan','southwest-wedge','fallen-maple','bank-upright']:
    manifest[k]['scope']='socket-tested portable'
# One map-specific base with no props. Keep the separate motif sprites editable.
base=Image.new('RGB',(1460,888))
atlas=Image.open(OLD/'kit/clay-tiles.png')
for x,y,i in C['terrain']:
    a,b=i%12*124,i//12*124
    base.paste(atlas.crop((a,b,a+124,b+124)),(x,y))
base.save(ROOT/'assemblies/first-bites-soil.png')
asset('first-bites-soil',ROOT/'assemblies/first-bites-soil.png',(0,0),'soil grade',scope='First Bites base')
# Partition reference registration into explicit editable subscenes. Preserve global paint order.
groups=defaultdict(list); lookup={}
for p in C['placements']:
    k=p['part']; a=p['anchor']; parent=p['parent']; info=C['parts'][k]
    t=s(k,*a,p['order']-400)
    lookup[k]=t
    if parent=='world':
        if info['family']=='ground-motif':g='clearing-light'
        elif k.startswith(('berry-','apple-','pear-')):g=k.split('-')[0]+'-altar'
        elif a[1]<197 or info['family'].startswith('gate') or k in ['passage','left-door','right-door']:g='hero-maple'
        elif a[1]>778:g='near-verge'
        elif a[0]<730:g='west-verge'
        else:g='east-verge'
        groups[g].append(t)
for p in C['placements']:
    if p['parent']=='world':continue
    parent=lookup[p['parent']]; child=lookup[p['part']]
    joint=p['socket']; px,py=C['parts'][p['parent']]['pivot'];sx,sy=C['parts'][p['parent']]['sockets'][joint]
    child['xy']=[0,0];j=sock(joint,sx-px,sy-py);j['children'].append(child);parent['children'].append(j)
for g,children in groups.items():ref(g,children)
ref('first-bites',[s('first-bites-soil',z=-620)]+[inst(k) for k in groups])
# Portable components. Use contact space so swapping a crown cannot move the root.
for name,crown,fern in [('copper-maple','red-west-low','west-fan'),('honey-maple','east-gold-low','v1-creeping-fern')]:
    t=s('bank-upright'); pivot=manifest['bank-upright']['pivot'];pt=manifest['bank-upright']['sockets']['canopy']
    j=sock('canopy',pt[0]-pivot[0],pt[1]-pivot[1]);j['children']=[s(crown,z=1)]
    t['children']=[j]
    ref(name,[t,s(fern,23,2,2),sock('foot',0,0)])
ref('key-shrine',[s('paving',0,12,-2),s('monument',0,0,-1),s('lock',state='closed'),s('unlocked',state='open'),
                  sock('lock-cylinder',0,-33),sock('key-offering',0,36)])
ref('pressure-plate',[s('plate-socket'),s('plate-rest',0,-5,1,state='closed'),s('plate-down',0,-2,1,state='open'),sock('trigger',0,-16)])
ref('sanctuary-seat',[s('carved-step',-40,0),s('carved-step',28,-5),s('votive-pillar',-61,-7,1),
                      s('votive-pillar',55,-14,1),s('v1-sprig',-71,3,2),sock('shutter',0,-11)])
for k in ['inlet','outlet']:
    ref('portal-'+k,[s(f'{k}-{i}',z=1,state='phase-'+str(i)) for i in range(8)]+[sock('traveler',0,0)])
for kind in ['shore','cliff']:
    for side in ['west','east']:
        for shape in ['spur','inlet','elbow']:
            key=f'{kind}-{side}-{shape}'
            # This substrate touches the edge exactly and can run to arbitrary channel width.
            im=imgs[key]; a=np.asarray(im.getchannel('A')); fill=Image.new('RGBA',im.size)
            dr=ImageDraw.Draw(fill)
            for y,row in enumerate(a):
                xs=np.flatnonzero(row)
                if len(xs):
                    left,right=(xs[0],79) if side=='west' else (0,xs[-1])
                    dr.line((int(left),y,int(right),y),fill='#365953' if kind=='shore' else '#32252c')
            sub=key+'-bed';dest=ROOT/'primitives'/f'{sub}.png';fill.save(dest)
            asset(sub,dest,(0,0),'water' if kind=='shore' else 'ravine void',sockets={'north':[0,0],'south':[0,62]})
            ref(key+'-section',[s(sub,z=-4),s(key,z=-3),sock('north',0,0),sock('south',0,62)])
ref('river-landing',[inst('shore-west-inlet-section'),inst('shore-west-spur-section',0,62),
                     s('water-thread',58,79,-2),s('west-fan',-13,40),s('v1-ground-leaves',-28,108)])
ref('ravine-landing',[inst('cliff-east-elbow-section'),inst('cliff-east-inlet-section',0,62),
                      s('far-ledge',0,81,-2),s('v1-low-moss-stone',84,117),s('carving-east',107,53)])
# Map-specific construction fixtures use board space. No Portal Crossing map is assembled.
layouts={k:read(SOURCE/(k+'.json')) for k in maps}
def center(cell):return [cell[0]*62+31,cell[1]*62+31]
d=layouts['the-key']
ref('the-key',[inst('key-shrine',*center(d['exit'])),s('key',*center(d['key'])),inst('copper-maple',-63,153),inst('honey-maple',622,267)])
d=layouts['threefold-gate']
ref('threefold-gate',[inst('sanctuary-seat',*center(d['exit'])),inst('key-shrine',*center(d['exit'])),
                      *[inst('pressure-plate',center(c)[0],center(c)[1]+16,name='plate-'+str(i+1)) for i,c in enumerate(d['plates'])]])
d=layouts['vortex-riff']
ref('vortex-riff',[inst('key-shrine',*center(d['exit'])),s('key',*center(d['key'])),inst('portal-inlet',*center(d['vortices'][0])),
                   inst('portal-outlet',*center(d['vortices'][1])),inst('ravine-landing',1178,145),
                   *[s('riff-guide-'+str(i),*center(c),name='route-'+str(i)) for i,c in enumerate(d['arrows'])]])
ref('river-interface',[inst('river-landing'),sock('channel-extension',80,0)])
existing('sanctuary-shutter',keydir/'door-keyless-closed.png',(68,94),'bronze passage','plate circuit')
ref('sanctuary-gate',[inst('sanctuary-seat'),s('sanctuary-shutter',0,-10,2,state='closed'),s('unlocked',0,-10,2,state='open')])
graphs['threefold-gate']['children'][:2]=[inst('sanctuary-gate',*center(layouts['threefold-gate']['exit']))]
ref('bank-detail',[s('v1-fallen-branch'),s('v1-fern',-42,5,1),s('fallen-maple',31,7,2)])
ref('cliff-detail',[s('v1-boulder'),s('v1-exposed-roots',-54,7,1),s('v1-fan-fern',23,6,2)])
# Reusable assembly recipes have part-local pivots. First Bites remains world-registered.
def flatten(n,x=0,y=0,path='',inherited=None):
    x+=n['xy'][0];y+=n['xy'][1]; path+='/'+n['name']
    if 'prefab' in n:
        yield from flatten(graphs[n['prefab']],x,y,path,inherited);return
    if 'asset' in n:
        yield (n['z'],path,n['asset'],x,y,n.get('state',inherited))
    for child in n['children']:yield from flatten(child,x,y,path,n.get('state',inherited))

def state_visible(state,opened=False,phase=0):
    return state is None or state==('open' if opened else 'closed') or state==f'phase-{phase}'
def render(n,size,origin=(0,0),bg=None,opened=False,phase=0,hide=None):
    out=Image.new('RGBA',size,bg or (0,0,0,0))
    for z,path,k,x,y,state in sorted(flatten(n,*origin),key=lambda v:v[0]):
        if not state_visible(state,opened,phase) or (hide and (path==hide or path.startswith(hide+'/'))):continue
        px,py=manifest[k]['pivot']
        out.alpha_composite(imgs[k],(x-px,y-py))
    return out

# Lift the actual registered First Bites tree and altar subassemblies into portable local space.
# Instance position restores their world anchors. Keep paint-order keys on their individual leaves.
def rebase(group, name, anchor):
    children=graphs[group]['children']
    for t in children:
        t['xy']=[t['xy'][j]-anchor[j] for j in range(2)]
    ref(name,children)
    graphs[group]['children']=[inst(name,*anchor)]
for food,cell in [('berry',(3,2)),('apple',(6,6)),('pear',(9,2))]:
    rebase(food+'-altar', food+'-offering', [327+62*cell[0]+31,165+62*cell[1]+31])
for group in list(groups):
    for i,t in enumerate(graphs[group]['children']):
        if t.get('asset')=='bank-upright':
            pos=t['xy'];t['xy']=[0,0];ref('rooted-red-maple',[t])
            graphs[group]['children'][i]=inst('rooted-red-maple',*pos)
graphs['the-key']['children'][2]=inst('rooted-red-maple',-63,153)
graphs['threefold-gate']['children']+=[inst('berry-offering',*center(layouts['threefold-gate']['fruit'])),
                                       inst('bank-detail',-35,400),inst('honey-maple',970,366)]
graphs['vortex-riff']['children']+=[inst('apple-offering',*center(layouts['vortex-riff']['fruit'])),inst('cliff-detail',1240,340)]
graphs['river-interface']['children']+=[inst('portal-inlet',-141,53)]
# Pin the reusable interfaces to all the transition variants they can accept.
# Closed/open gate ownership comes from the existing key fixture. Each flap is a native source frame.
for i in range(16):
    x=(i%8)*136;y=(i//8)*144
    existing('unlock-'+str(i),keydir/'door-opening.png',(68,94),'bronze passage','shutter progress',(x,y,x+136,y+144))
    graphs['key-shrine']['children'].append(s('unlock-'+str(i),state='unlock-'+str(i)))

# Matched terminal widths allow the same material to fill a narrow stream or a broad cut.
# These are 3-cell transition specimens, separate from every campaign map.
for kind in ['shore','cliff']:
    samples=[]
    for row,(left,right) in enumerate([('spur','inlet'),('elbow','spur'),('inlet','elbow')]):
        y=row*62
        samples += [inst(f'{kind}-west-{left}-section',0,y),
                    s('river-water' if kind=='shore' else 'ravine-depth',80,y,-4,name='middle-'+str(row)),
                    inst(f'{kind}-east-{right}-section',142,y)]
    if kind=='shore':
        samples += [s('water-thread',99,49,-2),s('water-thread',142,135,-2),s('west-fan',8,47),
                    s('v1-creeping-fern',212,143),s('fallen-maple',-7,113)]
    else:
        samples += [s('far-ledge',84,101,-2),s('far-ledge',164,152,-2),s('southwest-wedge',10,70),
                    s('carving-east',-9,139),s('v1-sprig',218,155)]
    ref(kind+'-cross-section',samples)
# Distinct child names are required for editable Godot node paths.
def unique_names(n):
    seen=set()
    for ch in n['children']:
        stem=ch['name'];seq=2
        while ch['name'] in seen:
            ch['name']=stem+'-'+str(seq);seq+=1
        seen.add(ch['name'])
        unique_names(ch)
for g in graphs.values():unique_names(g)
maps_output={'first-bites','threefold-gate','the-key','vortex-riff','river-interface'}
def scene_path(k):return ('assemblies/' if k in maps_output else 'prefabs/')+k+'.tscn'
def vec(xy):return 'Vector2('+', '.join(map(str,xy))+')'
def serialize(k,n):
    refs={};body=[]
    def res(typ,path):
        if path not in refs:refs[path]=(typ,str(len(refs)+1))
        return 'ExtResource("'+refs[path][1]+'")'
    def visit(t,parent=None):
        label=t['name']; header='[node name="'+label+'"'
        prop=[]
        if t.get('prefab'):
            header+=' instance='+res('PackedScene','res://'+scene_path(t['prefab']))
        elif t.get('asset'):
            part=t['asset'];header+=' type="Sprite2D"';p=manifest[part]
            prop+=['texture = '+res('Texture2D','res://textures/'+part+'.png'),'centered = false','offset = '+vec([-v for v in p['pivot']]),
                   'z_as_relative = false','z_index = '+str(t['z'])]
            if t.get('state'):
                prop+=['metadata/state = "'+t['state']+'"','visible = '+str(state_visible(t['state'])).lower()]
            prop+=['metadata/motion_owner = '+json.dumps(p['motion'])]
        else:header+=' type="'+('Marker2D' if t.get('socket') else 'Node2D')+'"'
        if parent is not None:header+=' parent="'+parent+'"'
        else:
            prop.append('texture_filter = 1')
            if k in ('first-bites','copper-maple','honey-maple','rooted-red-maple','river-landing','shore-cross-section','cliff-cross-section'):prop.append('script = '+res('Script','res://foliage.gd'))
            if k=='hero-maple':prop.append('script = '+res('Script','res://hero.gd'))
            if k in ('key-shrine','pressure-plate','portal-inlet','portal-outlet','sanctuary-gate'):
                prop.append('script = '+res('Script','res://mechanism.gd'))
        body.extend([header+']','position = '+vec(t['xy']),*prop,''])
        childpath='.' if parent is None else (label if parent=='.' else parent+'/'+label)
        for ch in t['children']:visit(ch,childpath)
    visit(n)
    headers=[f'[ext_resource type="{typ}" path="{path}" id="{rid}"]' for path,(typ,rid) in refs.items()]
    (ROOT/scene_path(k)).write_text('\n'.join(['[gd_scene format=3]','',*headers,'',*body]))
for k,n in graphs.items():serialize(k,n)
for k,p in manifest.items():
    if k in C['parts'] and p['scope'] not in ('socket-tested portable','fitted component'):
        p['scope']='registered part; other placements unverified'
    p['maps']=[name for name in maps if any(t[2]==k for t in flatten(graphs['river-interface' if name=='portal-crossing' else name]))]
    if any(t[2]==k for name in ['portal-inlet','portal-outlet','key-shrine'] for t in flatten(graphs[name])):
        p['maps']=sorted(set(p['maps'])|{'portal-crossing'})
    if any(t[2]==k for t in flatten(graphs['shore-cross-section'])):p['maps']=sorted(set(p['maps'])|{'portal-crossing'})
    if any(t[2]==k for t in flatten(graphs['cliff-cross-section'])):p['maps']=sorted(set(p['maps'])|{'vortex-riff'})
    p['depth_by_prefab']={g:sorted({t[0] for t in flatten(n) if t[2]==k}) for g,n in graphs.items() if any(t[2]==k for t in flatten(n))}
dump(ROOT/'manifest.json',manifest)
dump(ROOT/'assemblies/recipes.json',graphs)
dump(ROOT/'assemblies/anchors.json',{m:{k:v for k,v in d.items() if k in ('board','start','exit','vortices','key','plates','fruit','arrows')} for m,d in layouts.items()}|{'first-bites':{'board':[13,9],'start':[2,8],'exit':[6,-1],'berries':[3,2],'pear':[9,2],'crabapple':[6,6]}})
# Native reconstruction, with independent previous empty target and immutable painted reference.
review=ROOT/'review'
frame=render(graphs['first-bites'],(1460,888)).convert('RGB')
frame.save(review/'first-bites.png')
source=Image.open(ROOT.parent/'first-bites-copper-maple-phase1-v2/first-bites-clean.png').convert('RGB')
target=Image.open(OLD/'review/static.png').convert('RGB')
a,b,c=[np.asarray(im) for im in (frame,source,target)]
mask=np.any(b!=c,axis=2); diff=np.any(a!=b,axis=2)
Image.blend(source,frame,.5).save(review/'overlay.png')
Image.fromarray(np.uint8(diff)*255).save(review/'difference.png')
Image.fromarray(np.abs(a.astype('int16')-b).astype('uint8')).save(review/'difference-rgb.png')
both=Image.new('RGB',(2920,888));both.paste(source,(0,0));both.paste(frame,(1460,0));both.save(review/'comparison.png')
report={}
for name,(x,y,X,Y) in {'whole':[0,0,1460,888],'hero':[265,0,1154,200],'west':[0,194,305,821],'east':[1160,192,1460,832],
                         'foreground':[0,821,1460,888],'board':[327,165,1133,723]}.items():
    eligible=~mask[y:Y,x:X];matches=~diff[y:Y,x:X]
    report[name]=dict(pixels=int(matches.size),excluded=int((~eligible).sum()),eligible=int(eligible.sum()),exact=int((matches&eligible).sum()),raw_exact=int(matches.sum()))
dump(review/'fidelity.json',report)
assert np.array_equal(a,c),report
