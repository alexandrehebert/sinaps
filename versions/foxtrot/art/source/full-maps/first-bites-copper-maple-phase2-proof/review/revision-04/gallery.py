"""Write an offline gallery of the source textures and their Godot assemblies."""
from html import escape
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

root = Path(__file__).resolve().parent
data = json.loads((root/'kit.json').read_text())
review = root/'review'
demonstrated = {'red-west-low','east-gold-low','southwest-wedge','west-fan','fallen-maple','bank-upright'}
placements = {entry['part']:entry for entry in data['placements']}
parts = data['parts']
html = ['''<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>First Bites · component review 04</title>
<style>*{box-sizing:border-box}body{font:17px system-ui;background:#272024;color:#f6e4cc;max-width:1500px;padding:24px;margin:auto}a{color:#ffba76}img{max-width:100%;image-rendering:pixelated}section{display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:12px}article{background:#332b30;padding:12px}article img{display:block;object-fit:scale-down;width:100%;height:145px;background:repeating-conic-gradient(#403940 0% 25%,#484048 0% 50%) 0 0/16px 16px}small{display:block;margin:5px 0;overflow-wrap:anywhere}#overlay{position:relative;max-width:1460px}#overlay img{display:block;width:100%}#overlay img+img{position:absolute;inset:0;opacity:.5}input{width:240px}figure{margin:1em 0}p{max-width:82ch}</style>
<h1>First Bites · component review 04</h1><p>Match the supplied painting, then inspect what stays together when a crown moves. The painted side banks and gate maple are assemblies. Open any thumbnail for its native transparent texture.</p>
<p><a href="review/comparison.png">Same-scale comparison</a> · <a href="review/registered.png">Registered gameplay</a> · <a href="review/difference-binary.png">Changed pixels</a> · <a href="review/difference-rgb.png">RGB difference</a> · <a href="review/coverage.json">Counts</a></p>
<div id="overlay"><img src="../../../first-bites-copper-maple-phase1-v2/first-bites-clean.png" alt="Approved painting"><img id="game" src="review/landscape.png" alt="Game capture"></div>
<label>Painting → game <input type="range" min="0" max="100" value="50" oninput="game.style.opacity=this.value/100"></label>
<h2>Socket swap in Godot</h2><a href="review/specimens.png"><img src="review/specimens.png" alt="Two socket-mounted tree assemblies"></a>
<p>Both stands use bank-upright, southwest-wedge, west-fan and fallen-maple. On the left red-west-low mounts to the canopy socket. On the right east-gold-low uses that same socket. The fern mounts to plant-west on each rock. The light and outer contour of each crown are authored independently.</p>
<p><a href="review/wood.png">Crown removal</a> · <a href="review/lift.png">Local lift</a> · <a href="review/ground.png">Base terrain alone</a> · <a href="review/empty-altar.png">Empty altar</a> · <a href="review/open-gate.png">Open gate</a> · <a href="review/portrait-fitted.png">Portrait fit · 0.434×</a></p>''']
families = sorted({p['family'] for p in parts.values()})
html.append(' '.join(f'<a href="#{f}">{f}</a>' for f in families))
for family in families:
    html.append(f'<h2 id="{family}">{family}</h2><section>')
    for key,p in parts.items():
        if p['family'] != family: continue
        item=placements[key]
        scope='Socket test' if key in demonstrated else ('Fitted to this painting' if p['scope']=='fitted component' or family in ('shade','contact') else 'Placeable · alternate use unverified')
        size=' × '.join(map(str,p['size']))
        info=f"{size} px · pivot {p['pivot']} · order {item['order']} · {p['motion']}"
        sockets=' · '.join(f'{s} {xy}' for s,xy in p['sockets'].items())
        html.append(f'<article><a href="kit/{key}.png"><img src="kit/{key}.png" loading="lazy" alt="{key}">{key}</a><small>{scope}</small><small>{info}</small><small>Mounted on {item["parent"]} / {item.get("socket","world origin")}</small><small>{escape(sockets)}</small></article>')
    html.append('</section>')
(root/'gallery.html').write_text('\n'.join(html))
font=ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial.ttf',17)
keys=['red-west-low','east-gold-low','bank-upright','west-reaching-bough','west-fork-root','southwest-wedge','west-fan','berry-tuft-left','fallen-maple','berry-cap','berry-slab','maple-keystone','left-door','west-ring','clay-fleck-pair']
card_w=max(244,max(parts[k]['size'][0] for k in keys)+14)
card_h=max(138,max(parts[k]['size'][1] for k in keys)+60)
out=Image.new('RGB',(card_w*5,card_h*3),'#322a2e')
draw=ImageDraw.Draw(out)
for i,key in enumerate(keys):
    im=Image.open(root/'kit'/f'{key}.png').convert('RGBA')
    x=(i%5)*card_w;y=(i//5)*card_h
    out.paste(im,(x+(card_w-im.width)//2,y+(card_h-46-im.height)//2),im)
    draw.text((x+8,y+card_h-44),key,font=font,fill='#ffedd3')
    draw.text((x+8,y+card_h-23),f'{im.width} × {im.height} px',font=font,fill='#d1bbaa')
out.save(review/'parts-gallery.png')
