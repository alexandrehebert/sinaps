"""Verify the actual Godot capture and package the user-facing review plates."""
from build import *
im=Image.open(review/'godot-first-bites.png').convert('RGB')
assert im.size==frame.size and np.array_equal(np.asarray(im),a)
assert not read(review/'browser.json')['errors']
delta=np.any(np.asarray(source)!=np.asarray(im),axis=2)
ledger={}
for name,(l,t,r,b) in {'berries':(430,214,640,382),'pear':(800,208,1004,393),'crabapple':(600,430,856,657),'Charlie':(285,550,535,753)}.items():
    ledger[name]=int(delta[t:b,l:r].sum())
assert sum(ledger.values())==int(delta.sum())==35097
dump(review/'native-verification.json',dict(game_vs_scene_model_exact=int((~np.any(np.asarray(im)!=a,axis=2)).sum()),exclusions=ledger,regional_matches=report))
both.paste(im,(1460,0));both.save(review/'comparison.png')
Image.blend(source,im,.5).save(review/'overlay.png')
names=['red-west-low','east-gold-low','west-fork-root','west-fan','v1-fan-fern','fallen-maple','moss-round','berry-cap','maple-keystone',
       'shore-west-spur','shore-west-inlet','water-thread','cliff-west-elbow','far-ledge','carving-east','plate-socket','plate-rest','plate-down',
       'votive-pillar','key','lock']
w,h=240,210
sheet=Image.new('RGB',(w*3,h*((len(names)+2)//3)),'#382e30')
d=ImageDraw.Draw(sheet);font=ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial.ttf',16)
for i,k in enumerate(names):
    p=manifest[k];sprite=imgs[k];assert sprite.width<=w and sprite.height<=h-50
    x=i%3*w;y=i//3*h
    xx=x+(w-sprite.width)//2;yy=y+(h-50-sprite.height)//2
    sheet.paste(sprite,(xx,yy),sprite)
    d.text((x+8,y+h-48),k,font=font,fill='#fff2d9')
    d.text((x+8,y+h-26),f'{sprite.width} × {sprite.height}   pivot {p["pivot"]}',font=font,fill='#d4b995')
sheet.save(review/'native-selections.png')
