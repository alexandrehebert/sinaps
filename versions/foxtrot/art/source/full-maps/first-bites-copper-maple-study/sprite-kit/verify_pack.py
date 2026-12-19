"""Check alpha and registration, build a native-size comparison and package the PNGs."""
from io import BytesIO
from zipfile import ZipFile, ZIP_DEFLATED
import json
from PIL import Image, ImageChops, ImageDraw
from build import ART, HERE

parts = json.loads((HERE/'manifest.json').read_text())
assert len(parts) == len({entry['file'] for entry in parts}) == 94
with ZipFile(HERE/'copper-maple-sprites.zip','w',ZIP_DEFLATED) as pack:
    for entry in parts:
        name = entry['file']
        with Image.open(HERE/name) as sprite:
            assert list(sprite.size) == entry['size'] and sprite.getbbox()
            if not name.startswith('terrain/'):
                assert set(value for count,value in sprite.getchannel('A').getcolors()) == {0,255}, name
            if name.startswith('forage/'):
                assert sprite.size == (96,96)
        pack.write(HERE/name,name)
    pack.write(HERE/'manifest.json','manifest.json')
    pack.write(HERE/'gallery.png','gallery.png')

with ZipFile(HERE/'charlie-registered.zip') as packed:
    for name in packed.namelist():
        original = Image.open(ART/name).convert('RGBA')
        color_pass = Image.open(BytesIO(packed.read(name)))
        assert original.size == color_pass.size, name
        assert not ImageChops.difference(original.getchannel('A'),color_pass.getchannel('A')).getbbox(),name
    print(len(packed.namelist()), 'Charlie textures match original dimensions and alpha')
    names = ['heads/right-skin.png','heads/right-down-early-skin.png','heads/down-skin.png',
             'heads/bite/right-open.png','body/source-back-paint.png']
    panel = Image.new('RGB',(900,206),'#30272b')
    draw = ImageDraw.Draw(panel)
    for row,label in enumerate(['Current registered paint','Copper Maple registered paint']):
        draw.text((10,row*103+4),label,fill='#f5debc')
        x = 12
        for name in names:
            im = (Image.open(ART/name) if not row else Image.open(BytesIO(packed.read(name)))).convert('RGBA')
            im = im.crop(im.getbbox())
            panel.paste(im,(x,row*103+57-im.height//2),im)
            x += im.width+14
    panel.save(HERE/'registered-comparison.png')
print('94 PNGs checked, including 42 forage cels')
