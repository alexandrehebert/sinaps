"""Generate a native atlas, assembly studies and exhaustive visibility checks."""
from build import *
font=lambda n:ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial.ttf',n)
rects={'first-bites':[1460,888,0,0],'rooted-red-maple':[340,290,160,240],
       'copper-maple':[340,290,160,240],'honey-maple':[340,290,160,240],
       'key-shrine':[340,240,170,165],'river-interface':[410,265,252,72],
       'ravine-landing':[320,260,100,52],'portal-inlet':[260,260,130,130],
       'portal-outlet':[260,260,130,130],'sanctuary-gate':[310,180,155,137],
       'pressure-plate':[135,100,65,62],
       'threefold-gate':[1080,750,60,30],'the-key':[950,600,145,125],
       'vortex-riff':[2400,550,70,80]}
for k,gr in graphs.items():
    if k in rects:continue
    bounds=[]
    for _,_,a,x,y,_ in flatten(gr):
        p=manifest[a];w,h=p['size'];x-=p['pivot'][0];y-=p['pivot'][1];bounds.append((x,y,x+w,y+h))
    if bounds:
        a,b=min(r[0] for r in bounds),min(r[1] for r in bounds)
        X,Y=max(r[2] for r in bounds),max(r[3] for r in bounds)
        rects[k]=[X-a+24,Y-b+24,12-a,12-b]
html=(ROOT/'inspector.html.in').read_text()
for token,data in [('PARTS',manifest),('SCENES',graphs),('RECTS',rects)]:html=html.replace('__'+token+'__',json.dumps(data,separators=(',',':')))
(ROOT/'atlas.html').write_text(html)

def board(name, groups):
    w,h=390,315
    out=Image.new('RGB',(w*3,h*((len(groups)+2)//3)),'#272125');draw=ImageDraw.Draw(out)
    for i,(title,sub,recipe,ox,oy,opened,phase) in enumerate(groups):
        x,y=(i%3)*w,(i//3)*h
        draw.rectangle((x+3,y+4,x+w-4,y+h-5),fill='#3a2d2e')
        art=render(recipe,(w-12,h-67),(ox,oy),opened=opened,phase=phase)
        out.paste(art,(x+6,y+7),art)
        draw.text((x+14,y+h-56),title,font=font(20),fill='#ffe6c1')
        draw.text((x+14,y+h-28),sub,font=font(14),fill='#d7bfa7')
    out.save(review/name)
combined=node('sanctuary',children=[inst('sanctuary-gate'),inst('pressure-plate',-80,26),inst('pressure-plate',0,45),inst('pressure-plate',80,26)])
board('assemblies.png',[
 ('Copper maple','First Bites trunk and a red crown',graphs['copper-maple'],170,226,False,0),
 ('Honey maple','Same canopy socket · a different crown',graphs['honey-maple'],170,226,False,0),
 ('Key shrine','Paving, monument, lock and key',node('key',children=[inst('key-shrine'),s('key',75,35)]),180,175,False,0),
 ('River landing','Six bank modules and a separate current',graphs['shore-cross-section'],80,26,False,0),
 ('Ravine shelf','Cut rock, far ledge, moss stone and carving',graphs['cliff-cross-section'],80,26,False,0),
 ('Portal approach','Protected inlet surface and shelf carving',node('vortex',children=[inst('portal-inlet'),s('carving-east',132,18,2)]),157,122,False,2),
 ('Threefold sanctuary','Three independently owned pressure plates',combined,185,156,False,0),
 ('Plate circuit held','Same seats · triggers depressed · gate open',combined,185,156,True,0),
 ('Locked gate opened','Passage exposed with its paving still planted',graphs['key-shrine'],182,171,True,0)])
# Every foreground component gets an individual hide test. Render from complete soil;
# check whether removal changes any pixels outside that node's descendants' footprints.
allrows=list(flatten(graphs['first-bites']));ledger=[]
for _,path,key,x,y,state in allrows:
    if key=='first-bites-soil':continue
    children=[r for r in allrows if r[1]==path or r[1].startswith(path+'/')]
    def box(r):
        p=manifest[r[2]];sx=r[3]-p['pivot'][0];sy=r[4]-p['pivot'][1];return sx,sy,sx+p['size'][0],sy+p['size'][1]
    boxes=[box(r) for r in children]; l=max(0,min(v[0] for v in boxes));t=max(0,min(v[1] for v in boxes))
    right=min(1460,max(v[2] for v in boxes));bottom=min(888,max(v[3] for v in boxes))
    roi=(l,t,right,bottom)
    crop=render(graphs['first-bites'],(right-l,bottom-t),(-l,-t),hide=path)
    assert crop.getchannel('A').getextrema()==(255,255)
    change=np.any(np.asarray(crop.convert('RGB'))!=np.asarray(frame.crop(roi)),axis=2)
    union=Image.new('L',crop.size)
    for r in children:
        a,b,_,_=box(r);mask=imgs[r[2]].getchannel('A');union.paste(255,(a-l,b-t,a-l+mask.width,b-t+mask.height),mask)
    assert not (change & (np.asarray(union)==0)).any()
    ledger.append(dict(part=key,subtree=len(children),changed=int(change.sum()),opaque=True,extent=roi))
dump(review/'lift-tests.json',ledger)
# Side-by-side diagnostic crops, with exact positions retained and no magnification.
def pathfor(k):return next(r[1] for r in allrows if r[2]==k)
cases=[('Crown', 'red-west-low',(54,99,241,237)),('Door and ring','left-door',(640,28,819,166)),
       ('Fern','west-fan',(0,0,0,0)),('Altar cap','berry-cap',(458,259,638,397))]
out=Image.new('RGB',(640,4*168),'#2a2326');dr=ImageDraw.Draw(out)
for i,(title,k,roi) in enumerate(cases):
    if not roi[2]:
        r=next(r for r in allrows if r[2]==k);l,t,R,B=box(r);x=(l+R)//2;y=(t+B)//2;roi=(x-89,y-69,x+90,y+69)
    l,t,R,B=roi
    for j,img in enumerate([frame.crop(roi),render(graphs['first-bites'],(R-l,B-t),(-l,-t),hide=pathfor(k)),base.crop(roi)]):
        out.paste(img,(j*213+4,i*168+24))
    dr.text((5,i*168+3),title,font=font(15),fill='white');dr.text((217,i*168+3),'Hidden',font=font(15),fill='white');dr.text((430,i*168+3),'Soil only',font=font(15),fill='white')
out.save(review/'lift-examples.png')
# Report native contact continuity across every compatible river/cliff pair.
joins={}
for kind in ('shore','cliff'):
 for side in ('west','east'):
    keys=[f'{kind}-{side}-{v}-section' for v in ('spur','inlet','elbow')]
    for u in keys:
     for v in keys:
        top=render(graphs[u],(80,62));bottom=render(graphs[v],(80,62))
        eq=np.array_equal(np.asarray(top)[-1],np.asarray(bottom)[0])
        assert eq,(u,v)
        joins[u+' / '+v]=eq
dump(review/'joins.json',joins)
