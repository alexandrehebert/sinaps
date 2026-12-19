"""Export editable scenes and draw native previews from the same art-local graph."""
from layout import D,P,G,art,prefab,marker
from PIL import Image, ImageDraw, ImageFont
import json,math
A={k:Image.open(D/'sprites'/(k+'.png')).convert('RGBA') for k in P}
def rows(nodes,x=0,y=0,z=0,sign=1,path=''):
    for i,n in enumerate(nodes):
        u=x+round(2*n['at'][0])*sign;v=y+round(2*n['at'][1]);zz=z+n['z'];sg=sign*(-1 if n.get('flip') else 1)
        name=next((n[t] for t in ['sprite','prefab','socket'] if t in n),'Contact')
        full=path+'/'+name+'_'+str(i)
        if 'prefab' in n:yield from rows(G[name],u,v,zz,sg,full)
        elif 'children' in n:yield from rows(n['children'],u,v,zz,sg,full)
        else:yield zz,n,u,v,sg,full
def render(nodes,size,origin=(0,0),omit='',matte=None):
    out=Image.new('RGBA',size,matte)
    for z,n,x,y,sg,path in sorted(rows(nodes,*origin),key=lambda r:r[0]):
        if omit and omit in path:continue
        if 'contact' in n:
            rx,ry=[i*2 for i in n['contact']]
            tmp=Image.new('RGBA',(rx*2+1,ry*2+1));ImageDraw.Draw(tmp).ellipse((0,0,rx*2,ry*2),fill=(39,18,17,n.get('alpha',85)));out.alpha_composite(tmp,(x-rx,y-ry));continue
        k=n['sprite'];im=A[k];px,py=P[k]['pivot']
        if sg<0:im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT);px=im.width-px
        if n.get('turn'):im=im.rotate(-90*n['turn'],expand=True)
        out.alpha_composite(im,(x-px,y-py))
    return out
def scene(key,nodes):
    headers={};body=[]
    def dep(typ,name):
        if name not in headers:headers[name]=(typ,len(headers)+1)
        return 'ExtResource("'+str(headers[name][1])+'")'
    def emit(ns,parent):
        for i,n in enumerate(ns):
            kind=next((s for s in ('socket','prefab','sprite') if s in n),'contact')
            name=str(n[kind]) if kind!='contact' else 'contact'
            name=name+'_'+str(i)
            line='[node name="'+name+'" parent="'+parent+'"'
            if kind=='prefab':line+=' instance='+dep('PackedScene','prefabs/'+n[kind]+'.tscn')
            else:line+=' type="'+{'socket':'Marker2D','sprite':'Sprite2D','contact':'Polygon2D'}[kind]+'"'
            body.extend([line+']','position = Vector2(%s, %s)'%tuple(round(2*v) for v in n['at']),f'z_index = {n["z"]}'])
            if n.get('flip'):body.append('scale = Vector2(-1, 1)')
            if kind=='sprite':
                k=n[kind];p=P[k];body.extend(['texture = '+dep('Texture2D','sprites/'+k+'.png'),'centered = false','offset = Vector2(%d, %d)'%tuple(-v for v in p['pivot']),'metadata/motion_owner = '+json.dumps(p['owner'])])
            elif kind=='contact':
                rx,ry=n['contact'];coords=[]
                for j in range(24):
                    theta=2*math.pi*j/24;coords.extend([round(2*rx*math.cos(theta)),round(2*ry*math.sin(theta))])
                body.extend(['polygon = PackedVector2Array('+', '.join(map(str,coords))+')',f'''color = Color(0.153, 0.071, 0.067, {n.get('alpha',85)/255:.5f})'''])
            body.append('')
            if 'children' in n:emit(n['children'],name if parent=='.' else parent+'/'+name)
    emit(nodes,'.')
    script='display.gd' if key=='first-bites' else 'gate.gd' if key=='maple-door' else 'plate.gd' if key=='sanctuary-seat' else 'wind.gd' if key in ('first-bites','rooted-hero-maple','red-fork-maple','copper-column','leaning-ember') else ''
    root_properties=['texture_filter = 1']
    if script:root_properties.append('script = '+dep('Script',script))
    src=['[gd_scene format=3]','']+[f'[ext_resource type="{typ}" path="res://{path}" id="{i}"]' for path,(typ,i) in headers.items()]
    (D/'prefabs'/(key+'.tscn')).write_text('\n'.join(src+['',f'[node name="{key}" type="Node2D"]',*root_properties,'']+body))
for k,ns in G.items():scene(k,ns)
render(G['first-bites'],(1460,888)).save(D/'review/first-bites.png')
