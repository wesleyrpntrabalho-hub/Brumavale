"""Offline, original relief-textured 32px terrain atlas for Brumavale.
Keeps the exact 24x8 atlas contract and the conservative 16px Android
sampling. All colors, shapes and patterns are generated from authored code.
"""
from pathlib import Path
import math
import random
from PIL import Image, ImageDraw, ImageColor

OUT = Path(__file__).resolve().parents[1] / "assets/world/visual/terrain.png"
# Order must match game/visuals.gd.
MATERIALS=[
 ("meadow","#52694e","#9aa57a","#354739"),("flowers","#526750","#a0aa77","#354b3c"),
 ("road","#807a68","#b5a78a","#4d473d"),("cave","#515b63","#87949e","#29343e"),
 ("flagstone","#666a70","#a3a6a3","#383e48"),("sand","#917d59","#d1b98a","#5d4e3a"),
 ("snow","#7f99a5","#c6d1d0","#496473"),("ash","#55474a","#a17b68","#302a33"),
 ("marsh","#425f50","#78947b","#293b35"),("water","#285160","#70a0a2","#173342"),
 ("cliff","#29323e","#647382","#141c28"),("rockface","#475765","#90a0a7","#293140"),
 ("walltop","#333841","#676b70","#1b232d"),("wallface","#4d5259","#8e9290","#252c36"),
 ("roof","#69484b","#b48771","#362833"),("facade","#96856c","#d7c29e","#554537"),
 ("door","#594539","#a88761","#2c2928"),("bridge","#75583f","#b5956c","#3a3129"),
 ("fence","#605744","#b6a27c","#2a3030"),("darkgrass","#3e5346","#80966f","#26392f"),
 ("coast","#646d64","#a1a99a","#3e4843"),("snowroad","#677b87","#aebfc4","#394e5a"),
 ("mossstone","#4d655a","#a0ad89","#293e39"),("lava","#6c3b36","#bd7751","#2f232d"),
]
def col(x): return ImageColor.getrgb(x) if isinstance(x,str) else x
def mix(a,b,t):
    a,b=col(a),col(b);t=max(0,min(1,t))
    return tuple(round(x+(y-x)*t) for x,y in zip(a,b))
def tone(b,hi,lo,v):
    return mix(b,hi if v>=0 else lo,abs(v))
def noise(r):
    # Quantized multi-scale mineral/earth texture. Wrap the coarse field for
    # mellow edges; fine clusters are readable at 16px and 32px alike.
    fields=[[[r.uniform(-1,1) for _ in range(k)] for _ in range(k)] for k in (4,8,16)]
    def sample(x,y):
        value=0
        for field,weight in zip(fields,(.62,.29,.09)):
            k=len(field); px=x*k/32; py=y*k/32
            a,b=int(px)%k,int(py)%k; u,v=px%1,py%1
            a1,b1=(a+1)%k,(b+1)%k
            value+=weight*((field[b][a]*(1-u)+field[b][a1]*u)*(1-v)+(field[b1][a]*(1-u)+field[b1][a1]*u)*v)
        return round(value*9)/9
    return sample
def stone(d,x,y,rx,ry,b,h,l,r):
    pts=[(x-rx,y),(x-rx+2,y-ry),(x+rx-2,y-ry-1),(x+rx,y-1),(x+rx-1,y+ry),(x-rx+2,y+ry+1)]
    d.polygon([(a+1,b+1) for a,b in pts],fill=mix(b,l,.72))
    d.polygon(pts,fill=b)
    d.line(pts[:3],fill=mix(b,h,.68),width=1)
    d.line(pts[3:],fill=mix(b,l,.66),width=1)
    if rx>3:
        d.line([(x-rx+2,y-ry+2),(x+rx-3,y-ry+1)],fill=mix(b,h,.32))
        for _ in range(3):
            d.point((x+r.randint(-rx+2,rx-2),y+r.randint(-ry+1,ry-1)), fill=mix(b,l,.23))
def slate(im,d,b,h,l,r,name,n,field):
    # Mixed-width snapped masonry; staggered courses with chipped ledges.
    course=8 if name in ("road","snowroad","mossstone") else 10
    for y in range(-5,33,course):
        x=-r.randint(4,12) if (y//course+n)%2==0 else -3
        while x<32:
            w=r.choice([8,10,12,14]);height=course-2
            c=tone(b,h,l,r.uniform(-.27,.30))
            pts=[(x+1,y+1),(x+w-3,y+1),(x+w-1,y+3),(x+w-1,y+height-1),(x+w-3,y+height),(x+2,y+height),(x,y+height-2),(x,y+3)]
            d.polygon(pts,fill=c)
            d.line(pts[:3],fill=mix(c,h,.65))
            d.line(pts[3:7],fill=mix(c,l,.72))
            for yy in range(max(0,y+3),min(32,y+height-1)):
                for xx in range(max(0,x+2),min(32,x+w-2)):
                    v=field(xx,yy)*.20
                    d.point((xx,yy),fill=tone(c,h,l,v))
            if n%3==1 and w>=10:d.line([(x+5,y+2),(x+4,y+4),(x+7,y+5)],fill=mix(c,l,.46))
            if name=="mossstone" or (name=="road" and r.random()<.22):
                for j in range(3):
                    a=x+r.randint(2,max(2,w-3));q=y+height-1
                    d.rectangle((a,q,a+1,q+1),fill=mix(c,"#617759",.72))
            x+=w+1
def tile(row,n):
    name,b,h,l=MATERIALS[row];r=random.Random(151000+row*187+n*17)
    im=Image.new("RGBA",(32,32));d=ImageDraw.Draw(im);f=noise(r)
    for y in range(32):
        for x in range(32):
            c=tone(b,h,l,f(x,y)*.55)
            d.point((x,y),fill=c+(255,))
    if name in ("meadow","flowers","marsh","darkgrass"):
        for i in range(25):
            x,y=r.randrange(2,30),r.randrange(3,30)
            if i<18:
                c=tone(b,h,l,r.uniform(.15,.48))
                d.line([(x-2,y),(x+2,y)],fill=mix(b,l,.40))
                d.line([(x,y),(x-1,y-3),(x-2,y-4)],fill=c)
                d.line([(x,y),(x+1,y-2),(x+2,y-3)],fill=mix(c,h,.28))
                if name=="flowers" and i%4==0:d.rectangle((x-3,y-5,x-2,y-4),fill=r.choice(["#d9b57a","#be8b9d","#d2cdb1"]))
            else:
                stone(d,x,y,2,1,tone(b,h,l,.20),h,l,r)
        if name=="marsh":
            for x,y in [(7,7),(22,24)]:
                d.polygon([(x-5,y),(x-2,y-3),(x+4,y-2),(x+6,y+2),(x,y+4)],fill=mix(b,"#233f3c",.7))
                d.line([(x-3,y-1),(x+2,y-1)],fill="#64857a")
    elif name in ("road","flagstone","snowroad","mossstone","walltop","wallface"):
        im.paste(col(l),(0,0,32,32));slate(im,d,b,h,l,r,name,n,f)
        if name=="wallface":d.line([(0,0),(31,0)],fill=col(h),width=2);d.rectangle((0,29,31,31),fill=col(l))
    elif name in ("cave","cliff","rockface","ash","lava","coast"):
        for i in range(12):
            x,y=r.randrange(-2,34),r.randrange(-2,34)
            stone(d,x,y,r.randrange(3,8),r.randrange(2,5),tone(b,h,l,r.uniform(-.28,.36)),h,l,r)
        if name in ("cliff","rockface"):
            for x in range(-4,35,7):
                path=[(x,0),(x+3,6),(x-1,13),(x+4,20),(x+1,31)]
                d.line(path,fill=mix(b,l,.70),width=2)
                d.line([(a+2,q) for a,q in path],fill=mix(b,h,.38),width=1)
        if name=="lava":
            for x in (5,20):
                p=[(x,0),(x+4,7),(x-1,15),(x+5,24),(x+3,31)]
                d.line(p,fill="#42262c",width=3);d.line(p,fill="#bf7048",width=1)
    elif name in ("sand","snow","water"):
        for y in range(1,32,4):
            phase=r.random()*6.28
            for x in range(32):
                yy=y+round(math.sin(x/5+phase)*1.2)
                if 0<=yy<32 and (x+n*3+y)%13<8:
                    d.point((x,yy),fill=mix(b,h,.32 if name=="water" else .22))
                    if yy+1<32:d.point((x,yy+1),fill=mix(b,l,.27))
        if name!="water":
            for _ in range(3):stone(d,r.randrange(4,28),r.randrange(4,28),3,2,tone(b,h,l,-.18),h,l,r)
    elif name in ("roof","facade","door","bridge","fence"):
        if name=="roof":
            for y in range(-4,32,8):
                for x in range(-6 if y%16 else 0,32,10):
                    c=tone(b,h,l,r.uniform(-.24,.24))
                    d.polygon([(x,y),(x+8,y),(x+9,y+5),(x+7,y+7),(x+1,y+7)],fill=c)
                    d.line([(x,y),(x+8,y)],fill=mix(c,h,.48),width=1)
                    d.line([(x+1,y+7),(x+7,y+7),(x+9,y+5)],fill=mix(c,l,.8))
                    d.line([(x+3,y+2),(x+4,y+5)],fill=mix(c,h,.28))
        elif name=="facade":
            slate(im,d,b,h,l,r,"wallface",n,f)
            for x in [1,29]:d.rectangle((x,2,x+2,31),fill=mix(b,l,.75));d.line([(x,2),(x,29)],fill=mix(b,h,.35))
            d.rectangle((0,28,31,31),fill=mix(b,l,.65))
            d.rectangle((10,9,21,22),fill="#332d2c",outline="#574438")
            d.rectangle((12,11,19,19),fill="#bc9364")
            d.line([(15,11),(15,20)],fill="#5b4b3e",width=2);d.line([(12,15),(19,15)],fill="#5b4b3e")
        else:
            for x in range(0,32,8):
                c=tone(b,h,l,r.uniform(-.17,.27))
                d.rectangle((x,0,x+7,31),fill=c)
                d.line([(x,0),(x,31)],fill=col(l));d.line([(x+1,0),(x+1,31)],fill=mix(c,h,.52))
                for j in range(3):
                    xx=x+r.randrange(2,7); yy=r.randrange(0,22)
                    d.line([(xx,yy),(xx+1,yy+4),(xx,yy+9)],fill=mix(c,l,.31))
                for y in [3,27]:d.point((x+4,y),fill="#28292b")
            if name=="door":
                d.rectangle((0,0,31,3),fill=col(l));d.rectangle((0,0,2,31),fill=col(l));d.rectangle((29,0,31,31),fill=col(l))
                d.rectangle((21,16,24,19),fill="#b59b66",outline="#302b26")
            if name=="fence":
                for y in (8,21):d.rectangle((0,y,31,y+4),fill=col(b));d.line([(0,y),(31,y)],fill=col(h))
    return im.convert("RGBA")
atlas=Image.new("RGBA",(256,32*len(MATERIALS)))
for row in range(len(MATERIALS)):
    for n in range(8):atlas.paste(tile(row,n),(n*32,row*32))
atlas.save(OUT,optimize=True)
print(f"{OUT.name}: {atlas.size}, {OUT.stat().st_size} bytes")
