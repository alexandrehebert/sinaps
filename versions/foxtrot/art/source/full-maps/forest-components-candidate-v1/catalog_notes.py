"""Produce evidence tables from the actual packed-scene inputs."""
from build import *
scene_names=[p.stem for p in V1.glob('*.tscn')]
lines=['# Forest source and destination audit','',
'The active kit has five map scenes. The authoring manifest describes 19 source pieces. Some crown attachments are baked into production PNGs and some supplied PNGs are mirrored draws. A mirrored draw counts as the same silhouette family. The table reports texture references in the five kit scenes. Floors and channels can also be bound by the parent gameplay scene.','',
'| Active PNG | Native px | Scenery-scene references | Candidate decision |','|---|---:|---|---|']
for p in sorted(V1.glob('*.png')):
    im=Image.open(p)
    consumers=[v.stem for v in V1.glob('*.tscn') if p.name+'"' in v.read_text()]
    decision='Directly referenced in the source manifest' if any((ROOT/v['source']).resolve()==p for v in manifest.values()) else 'Preserve as production art'
    if p.stem.endswith(('-channel','-gate')):decision='Map-fitted source evidence. Use editable child modules in the candidate.'
    lines.append(f"| {p.name} | {im.width} × {im.height} | {', '.join(consumers) or 'Parent material or alternate/reference'} | {decision} |")
lines+=['','## Revision 03','','The previous audit documents all 14 candidate images, including resolution, placement, draw and motion ownership. First Bites uses the revision 04 separation of those sources. This candidate reads the independent textures by reference. Its map-specific soil is built only from the 124 px clay atlas. The five broad revision 03 composites have no runtime reference in these scenes.','',
'[Individual revision 03 asset audit](../first-bites-copper-maple-phase2-proof/review/revision-04/audit.md) · [Active kit manifest](../forest-kit-v1/kit.json) · [Production scene directory](../../../../game/sluice/art/biomes/forest-kit-v1) · [Candidate asset provenance and bounds](manifest.json)']
(ROOT/'audit.md').write_text('\n'.join(lines)+'\n')
def tree(n,depth=0):
    desc=n['name']
    if n.get('prefab'):desc+=' → '+n['prefab']+'.tscn'
    if n.get('socket'):desc+=' [socket]'
    if n.get('asset'):desc+=f" [Sprite2D · {n['asset']} · z {n['z']}]"
    yield '  '*depth+desc
    for ch in n['children']:yield from tree(ch,depth+1)
ls=['# Editable assembly hierarchy','','Each arrow instances the listed PackedScene. Coordinates and source pivots are serialized in the scene and manifest.','']
for k in ['first-bites','hero-maple','berry-offering','rooted-red-maple','key-shrine','river-interface','shore-cross-section','cliff-cross-section','sanctuary-gate','pressure-plate']:
    ls+=['## '+k,'','```text',*tree(graphs[k]),'```','']
(ROOT/'hierarchy.md').write_text('\n'.join(ls))
