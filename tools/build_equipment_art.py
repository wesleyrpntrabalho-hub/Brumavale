"""Original individual 24px pixel-art icons, doubled without filtering.
Rebuild: godot --headless --script tools/export_gear_catalog.gd
         python tools/build_equipment_art.py <printed JSON path>
"""
import sys,json,random,hashlib,math
from pathlib import Path
from PIL import Image,ImageDraw,ImageColor
ROOT=Path(__file__).resolve().parents[1]
INK='#25222d'
themes={
 'bosque':('#738d59','#bcd18b'),'valdren':('#8b9fb1','#d2e3dc'),
 'eclipse':('#66537e','#c2a2ee'),'aurora':('#7498ad','#f2db8e'),
 'forja':('#92715b','#ffad65'),'marés':('#4d9197','#8be0d3'),
 'vazio':('#4e405f','#bd83ed'),'bruma':('#69929a','#d9fff3'),
 'caverns':('#5e8598','#a2e9fb'),'forest':('#807353','#b6d778'),
 'marsh':('#496e75','#8bcfba'),'ruins':('#8c8774','#f2e7af'),
 'desert':('#a98a52','#f6d46f'),'ice':('#648dab','#d5f6ff'),
 'coast':('#478d98','#79efdc'),'volcano':('#6d4d4a','#ff874e'),
 'void':('#594175','#dba2ff')}
element={'ice':'#b4f4ff','fire':'#ff8d55','lightning':'#f6db7c','heal':'#b4efae','light':'#ffedb5','shadow':'#c99cf7','poison':'#a7e067','earth':'#acb77b'}
def rgb(c):return ImageColor.getrgb(c) if isinstance(c,str) else tuple(c)
def mix(a,b,t):return tuple(round(x*(1-t)+y*t) for x,y in zip(rgb(a),rgb(b)))
def render(id,item):
    rng=random.Random(int.from_bytes(hashlib.sha256(id.encode()).digest()[:8],"big"))
    im=Image.new("RGBA",(24,24));d=ImageDraw.Draw(im)
    name=item["name"].lower()
    base,gem=themes.get(item.get("spoils"),next((v for k,v in themes.items() if k in name),('#8d9ca0','#c7aa76')))
    thematic=item.get("spoils") or next((k for k in themes if k in name),None)
    if thematic is None:
        materials=['#8d9ca0','#81919a','#947756','#77768b','#6d8883','#9d875b','#8c789d']
        base=mix(base,materials[int(item.get('level',0)//4+rng.randrange(3))%len(materials)],.64)
    if item.get("regional_tint"):base=mix(base,item["regional_tint"],.64)
    elif item.get("set") in ["frost","eclipse","warden"]:
        base=mix(base,{"frost":"#80c4d9","eclipse":"#8f6ca8","warden":"#b9a370"}[item["set"]],.68)
    gem=element.get(item.get("element"),gem)
    rare=item.get("rarity","") in ["Lendário","Mítico"]
    light=mix(base,"#fff2d0",.52); shade=mix(base,INK,.46); dark=mix(base,INK,.75)
    wood=mix("#76523e",base,.23)
    mode=rng.randrange(5)
    def poly(pts,fill,edge=INK):
        d.polygon(pts,fill=fill)
        if edge:d.line(pts+[pts[0]],fill=edge,width=1)
    def line(pts,c,w=1):d.line(pts,fill=c,width=w)
    def rect(b,c,edge=None):d.rectangle(b,fill=c,outline=edge)
    def jewel(x,y,r=2):
        poly([(x,y-r),(x+r,y),(x,y+r),(x-r,y)],gem)
        d.point((x-1,y-1),fill="#fff5cf")
    def shaft(x=12,top=5,bottom=21):
        line([(x,top),(x,bottom)],INK,4)
        line([(x,top),(x,bottom)],wood,2)
        line([(x-1,top+1),(x-1,bottom-2)],light)
        for y in range(top+3,bottom,4):line([(x-1,y),(x+1,y+1)],dark)
    slot=item['slot'];branch=item.get('branch','')
    if slot=='weapon':
        if branch in ['sword','greatsword','dagger']:
            width=5 if branch=='greatsword' else (2 if branch=='dagger' else 3)
            top=2 if branch!='dagger' else 7
            if rare and thematic in ['vazio','void','eclipse','bruma','marés','coast','desert']:
                w=width
                if thematic in ['vazio','void','eclipse']:
                    poly([(13,top),(16,top+3),(14+w,7),(12+w,9),(15+w,11),(14,15),(10,16),(8,11),(10,8),(9,5)],base)
                    line([(13,top+1),(12,6),(14,9),(11,13),(12,15)],gem)
                elif thematic in ['marés','coast','bruma']:
                    poly([(8,top),(11,top+5),(12,top+7),(14,top+5),(17,top),(18,7),(15,14),(13,16),(10,16),(7,12),(7,7)],base)
                    line([(8,top+1),(9,9),(11,14)],light,2);line([(16,top+2),(16,9),(13,14)],gem)
                else:
                    poly([(18,top),(19,6),(16,10),(14,15),(10,16),(7,13),(12,7),(14,3)],base)
                    line([(17,top+1),(17,6),(13,11),(10,14)],gem,2)
            elif mode==0 or rare:
                poly([(12,top),(12+width,top+4),(12+width-1,13),(14,16),(10,16),(12-width+1,13),(12-width,top+4)],base)
                poly([(12,top+1),(12-width+1,top+5),(11,15),(12,14)],light,None)
                line([(13,top+4),(13,13)],shade)
            elif mode==1:
                poly([(16,top),(17,top+3),(13+width,10),(13,16),(9,16),(10,10)],base)
                line([(15,top+3),(12,12),(11,15)],light)
            else:
                poly([(12,top),(12+width,top+3),(12+width,15),(12-width,15),(12-width,top+3)],base)
                line([(11,top+4),(11,14)],light,2)
                line([(13,top+4),(13,14)],shade)
            shaft(12,17,21);poly([(5+mode,15),(9,16),(15,16),(19-mode,15),(17,19),(7,19)],wood)
            line([(8,17),(16,17)],gem if rare else light)
            jewel(12,21,1)
            if rare:jewel(12,9,1)
        elif branch=='axe':
            shaft(12,4,22)
            poly([(11,5),(7,3+mode%2),(3,5),(1,10+mode%2),(5,14),(9,12),(12,10)],base)
            line([(3,6),(2,10),(5,13)],light,2)
            poly([(13,5),(17,4),(20,7),(20 if rare else 17,12),(15,11),(13,9)],shade)
            line([(17,5),(19,7),(19,11)],light)
            jewel(12,8,2 if rare else 1)
        elif branch=='spear':
            shaft(12,6,22)
            poly([(12,1),(15+mode%3,7),(13,12),(12,10),(11,12),(9-mode%2,7)],base)
            line([(12,2),(11,7),(12,10)],light)
            if rare:poly([(6,4),(7,9),(10,12),(10,7)],gem)
            jewel(12,12,1)
        elif branch=='staff':
            shaft(12,7,22)
            if mode==0:
                poly([(12,1),(17,4),(16,8),(12,11),(8,8),(7,4)],base);jewel(12,6,3)
            elif mode==1:
                poly([(6,2),(9,4),(9,8),(12,9),(15,8),(15,4),(18,2),(19,8),(16,11),(8,11),(5,8)],base);jewel(12,5,3)
            elif mode==2:
                poly([(12,1),(16,3),(19,8),(13,12),(6,9),(5,5)],base);jewel(12,6,3)
            elif mode==3:
                poly([(12,1),(15,4),(14,8),(18,11),(12,13),(6,11),(10,8),(9,4)],base);jewel(12,5,3)
            else:
                poly([(12,2),(18,6),(16,10),(12,12),(8,10),(6,6)],base);jewel(12,7,2)
            if rare:
                d.point((4,5),fill=gem);d.point((20,4),fill=gem);d.point((17,1),fill=light)
        elif branch=='bow':
            pts=[(7+mode%2,2),(13,4),(17,8),(18,12),(16,17),(12,20),(7+mode%2,22)]
            line(pts,INK,4);line(pts,wood,2);line([(7+mode%2,2),(7+mode%2,22)],light)
            line([(17,8),(18,12),(16,17)],base,3);line([(17,9),(18,12),(16,16)],gem)
            jewel(17,12,2 if rare else 1)
            if rare:
                poly([(10,4),(15,2),(17,7),(13,6)],base);poly([(10,20),(15,22),(17,17),(13,18)],base)
        elif branch=='crossbow':
            shaft(12,4,22)
            poly([(3,5),(7,3),(12,7),(17,3),(21,5),(19,11),(12,9),(5,11)],base)
            line([(3,5),(7,4),(12,8),(17,4),(21,5)],light)
            line([(4,6),(12,13),(20,6)],gem)
            poly([(12,1),(14,6),(12,5),(10,6)],light)
            jewel(12,13,2 if rare else 1)
    elif slot=='armor':
        poly([(5,4),(9,2),(12,5),(15,2),(19,4),(22,10),(18,12),(17,21),(7,21),(6,12),(2,10)],base)
        poly([(5,5),(9,4),(11,8),(10,15),(7,18),(6,10)],light,None)
        poly([(13,7),(17,5),(18,11),(16,19),(13,20)],shade,None)
        for y in range(12,20,2+mode%2):line([(8,y),(12,y+1),(16,y)],dark)
        jewel(12,9,2 if rare else 1)
        if rare:line([(4,7),(7,5),(9,7)],gem,2);line([(15,7),(17,5),(20,7)],gem,2)
    elif slot=='shield':
        if mode==0:pts=[(5,4),(19,4),(22,9),(18,18),(12,22),(6,18),(2,9)]
        elif mode==1:pts=[(12,2),(20,6),(21,15),(12,22),(3,15),(4,6)]
        elif mode==2:pts=[(5,3),(19,3),(19,16),(12,22),(5,16)]
        else:pts=[(12,2),(20,5),(22,12),(18,19),(12,22),(6,19),(2,12),(4,5)]
        poly(pts,dark);poly([(12,4),(18,7),(18,14),(12,19),(6,14),(6,7)],base)
        line([(5,7),(5,13),(9,17)],light,2)
        if mode%2:line([(12,6),(12,17)],gem,2);line([(8,11),(16,11)],gem)
        else:jewel(12,12,4)
    elif slot=='head':
        poly([(5,5),(9,2),(15,2),(19,5),(21,12),(18,20),(13,21),(12,17),(11,21),(6,20),(3,12)],base)
        poly([(7,6),(11,4),(12,9),(6,12)],light,None)
        rect((6,12,18,15),INK)
        line([(7,11),(17,11)],light)
        if mode%2:poly([(10,3),(12,0),(14,3),(13,12),(11,12)],gem)
        else:jewel(12,8,2)
    elif slot in ['legs','boots']:
        for x in [7,15]:
            if slot=='legs':
                poly([(x-4,3),(x+4,3),(x+3,13),(x+2,21),(x-3,21),(x-4,13)],base)
                line([(x-2,5),(x-2,12),(x-1,19)],light,2)
                rect((x-3,12,x+2,14),shade);jewel(x,12,1)
            else:
                poly([(x-3,4),(x+3,4),(x+3,15),(x+5,18),(x+4,21),(x-4,21),(x-4,17)],base)
                line([(x-2,6),(x-2,17),(x+3,19)],light,2);rect((x-3,10,x+2,11),gem)
    else:
        d.ellipse((4,6,20,21),fill=dark,outline=INK,width=1)
        d.ellipse((6,8,18,19),fill=None,outline=light,width=2)
        d.ellipse((8,10,16,17),fill=(0,0,0,0))
        jewel(12,6,3+mode%2)
        if slot=='accessory':
            line([(4,7),(8,3),(16,3),(20,7)],base,2)
            jewel(12,16,2)
    # Distinct attestation engravings, visible at full icon size and not dependent on color.
    if rare and slot=='weapon':
        for i in range(3):
            x=10+(i+mode)%5;y=15+(i%2)
            if im.getpixel((x,y))[3]:d.point((x,y),fill=gem)
    pixels=[(x,y) for y in range(3,21) for x in range(3,21) if im.getpixel((x,y))[3] and im.getpixel((x,y))[:3]!=rgb(INK)]
    # Each smith's mark follows the actual art (no transparent corner watermarks).
    marks={len(pixels)//4,len(pixels)//2,3*len(pixels)//4}
    for idx in marks:
        if pixels:
            x,y=pixels[(idx+rng.randrange(-3,4))%len(pixels)]
            d.point((x,y),fill=mix(gem,light,.34))
    return im.resize((48,48),Image.Resampling.NEAREST)
catalog=json.load(open(sys.argv[1],encoding='utf-8'));ids=sorted(catalog)
out=Image.new('RGBA',(48*16,48*math.ceil(len(ids)/16)))
seen=set()
for i,id in enumerate(ids):
    sprite=render(id,catalog[id])
    sig=sprite.tobytes()
    assert sig not in seen, f"Repeated equipment drawing: {id}"
    seen.add(sig)
    out.paste(sprite,(i%16*48,i//16*48))
out.save(ROOT/'assets/world/visual/equipment.png',optimize=True)
lines=['extends RefCounted','## Generated by tools/build_equipment_art.py. Original item-specific sprite coordinates.','const INDEX = {']+[f'\t"{id}":{i},' for i,id in enumerate(ids)]+['}','const COLS=16','']
(ROOT/'game/equipment_atlas.gd').write_text('\n'.join(lines),encoding='utf-8')
print(f'{len(ids)} distinct equipment sprites, {out.size}')
