"""Pixels for the Forest transition and mechanism vocabulary, on a two-pixel grid."""
from PIL import Image, ImageDraw

def panel(name, size, polygons, out):
    im = Image.new("RGBA",size)
    d = ImageDraw.Draw(im)
    for color, points in polygons:
        d.polygon(points,fill=color)
    im.resize((size[0]*2,size[1]*2),Image.Resampling.NEAREST).save(out/(name+'.png'))

def author(out):
    rock,shade,lit,clay,edge='#79452e','#452c2a','#d98243','#ae5830','#f19b4d'
    for kind,profiles in {
        'shore':[[10,13,18,14,9,10],[10,7,4,8,14,10],[10,10,13,17,13,10]],
        'cliff':[[10,9,14,18,12,10],[10,17,15,9,6,10],[10,6,11,15,9,10]]
    }.items():
        for label,profile in zip(['spur','inlet','elbow'],profiles):
            ys=[0,5,12,19,25,30]
            def line(offset):return [(x+offset,y) for x,y in zip(profile,ys)]
            def strip(a,b):return line(a)+line(b)[::-1]
            if kind=='shore':
                bands=[('#71412b',0,5),('#ad6236',2,5),('#bb9155',5,6),('#42564a',7,10),('#678d7d',10,11)]
            else:
                bands=[(shade,0,16),(rock,0,12),('#985132',2,7),(lit,0,3),(edge,0,1)]
            planes=[(c,strip(a,b)) for c,a,b in bands]
            if kind=='cliff':
                planes.extend([(shade,[(profile[1]+6,5),(profile[2]+10,12),(profile[2]+13,14),(profile[2]+7,13)]),
                               ('#634033',[(profile[3]+4,19),(profile[4]+8,25),(profile[4]+10,26),(profile[4]+5,24)])])
            else:
                planes.append(('#edb573',[(profile[2]+3,12),(profile[2]+6,12),(profile[2]+6,14),(profile[2]+4,14)]))
            for side in ['west','east']:
                shapes=planes if side=='west' else [(c,[(39-x,y) for x,y in pts]) for c,pts in planes]
                panel(f'{kind}-{side}-{label}',(40,31),shapes,out)
    panel('river-water',(31,31),[('#365953',[(0,0),(30,0),(30,30),(0,30)])],out)
    panel('ravine-depth',(31,31),[('#32252c',[(0,0),(30,0),(30,30),(0,30)])],out)
    panel('water-thread',(28,9),[('#53877b',[(1,5),(8,3),(17,3),(21,1),(26,1),(23,3),(18,4),(10,4),(5,6)]),
                                  ('#86b1a0',[(6,4),(10,3),(15,3),(12,4)])],out)
    panel('far-ledge',(29,12),[(shade,[(0,3),(9,0),(22,2),(28,4),(21,6),(17,10),(10,7),(5,7)]),
                               (rock,[(0,3),(9,0),(22,2),(28,4),(21,4),(17,5),(9,4)]),
                               (clay,[(3,3),(10,1),(15,2),(10,3)])],out)
    for name,pc in [('plate-rest','#ba864b'),('plate-down','#75ad78')]:
        panel(name,(23,12),[(shade,[(1,4),(7,1),(16,1),(21,4),(21,8),(16,10),(6,10),(1,7)]),
                            (pc,[(2,4),(8,1),(16,1),(20,4),(16,7),(8,8),(2,6)]),
                            ('#594332',[(8,4),(11,2),(15,4),(12,6)]),
                            (pc,[(11,4),(12,3),(13,4),(12,5)])],out)
    panel('plate-socket',(31,19),[(shade,[(1,7),(7,2),(20,0),(29,4),(30,10),(25,15),(9,17),(1,13)]),
      (rock,[(1,7),(7,2),(20,0),(29,4),(30,8),(24,12),(9,14),(1,10)]),
      (lit,[(1,7),(7,2),(19,0),(24,2),(10,4),(5,8)]),
      ('#583f32',[(5,7),(11,3),(21,3),(26,6),(25,9),(18,12),(9,11)])],out)
    panel('votive-pillar',(18,34),[(shade,[(1,32),(2,27),(5,24),(5,7),(3,5),(8,0),(14,2),(16,6),(13,8),(13,24),(16,27),(17,31),(10,33)]),
      (rock,[(2,29),(6,23),(6,7),(12,6),(12,24),(16,29),(11,32)]),
      (lit,[(3,5),(8,0),(13,2),(11,5),(7,7)]),(clay,[(6,8),(8,7),(8,24),(5,28),(4,28)]),
      (edge,[(8,11),(10,9),(11,11),(9,13)])],out)
    panel('carved-step',(39,13),[(shade,[(0,6),(7,2),(29,0),(38,4),(37,9),(31,12),(5,12),(0,10)]),
      (clay,[(0,6),(7,2),(29,0),(38,4),(32,7),(6,9)]),(lit,[(1,6),(8,2),(29,0),(23,2),(8,4)]),
      (rock,[(6,9),(32,7),(37,5),(37,9),(30,11),(5,12)])],out)
