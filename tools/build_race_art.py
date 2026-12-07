"""Append original four-frame Orc warrior/shaman pixel-art cells, retaining all old cells."""
from pathlib import Path
from PIL import Image, ImageDraw
ROOT=Path(__file__).resolve().parents[1]
ATLAS=ROOT/'assets/world/visual/monsters.png'
INK='#26292b'
def orc(shaman,frame):
    im=Image.new('RGBA',(96,96));d=ImageDraw.Draw(im)
    bob=[0,1,0,-1][frame]
    def pol(points,fill):
        d.polygon([(x,y+bob) for x,y in points],fill,outline=INK,width=1)
    def rect(x1,y1,x2,y2,fill):
        d.rectangle((x1,y1+bob,x2,y2+bob),fill,outline=INK)
    def line(points,fill,width=1):
        d.line([(x,y+bob) for x,y in points],fill,width=width)
    skin='#779c4e' if not shaman else '#8f9d60'
    light='#b3c17b'; dark='#46573e'
    for x,dy in [(36,frame%2),(51,-frame%2)]:
        pol([(x,52),(x+9,52),(x+10,62+dy),(x+13,68+dy),(x-3,68+dy)],'#4b4039')
        line([(x,65+dy),(x+8,65+dy)],'#af9a70',2)
    if shaman:
        pol([(36,37),(54,37),(67,64),(58,69),(30,69),(25,64)],'#54425d')
        line([(45,40),(41,66)],'#c3a36b',2)
    else:
        pol([(31,38),(37,34),(56,34),(63,42),(57,57),(35,57)],'#59574b')
        for y in [42,48,54]:line([(37,y),(55,y)],'#a89d83',2)
    for side in [-1,1]:
        x=46+side*16
        pol([(x-5,38),(x+5,37),(x+7,49),(x+3,56),(x-5,53),(x-7,45)],skin)
        line([(x-3,41),(x+2,40)],light,2)
    # prominent ears, protruding brow, tusks and shaded jaw
    pol([(35,24),(30,18),(31,29),(37,34),(42,36),(55,36),(61,30),(65,20),(58,25),(56,16),(39,16)],skin)
    pol([(39,17),(47,15),(55,18),(58,24),(52,22),(42,22),(36,25)],light)
    rect(39,24,44,26,'#e7bd65');rect(50,24,55,26,'#e7bd65')
    rect(42,30,53,32,dark)
    pol([(40,33),(42,27),(44,33)],'#e9d6a3')
    pol([(51,33),(53,27),(55,33)],'#e9d6a3')
    if shaman:
        line([(68,66),(68,18)],'#3a2924',5);line([(67,65),(67,19)],'#b59569',2)
        pol([(68,11),(75,16),(72,24),(64,24),(61,17)],'#7cc3c1')
        line([(66,15),(70,14),(72,18)],'#e5f0bf',2)
        rect(45,45,49,49,'#c5ab76')
    else:
        line([(70,66),(72,31)],'#513c2c',5);line([(70,64),(72,32)],'#a88561',2)
        pol([(65,29),(77,23),(83,29),(80,40),(69,39)],'#b6c3b6')
        line([(78,27),(81,30),(78,38)],'#ece3d3',2)
        pol([(26,40),(34,38),(36,54),(29,59),(22,53),(21,45)],'#7f7560')
        rect(27,43,31,48,'#c6a272')
    return im

original=Image.open(ATLAS).convert('RGBA')
out=Image.new('RGBA',(768,96*38))
out.paste(original.crop((0,0,768,96*37)),(0,0))
for index in range(2):
    for frame in range(4):
        n=(73+index)*4+frame
        out.paste(orc(bool(index),frame),((n%8)*96,(n//8)*96))
out.save(ATLAS,optimize=True)
