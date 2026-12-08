"""Brumavale 1.53.0: original authored pixel art, fixed atlas contract.
Run with Python/Pillow. Rebuilds all 36 avatar poses, all 150 scenery tiles
and selected creature families, while keeping the other authored fauna.
No resampling filters, sprite-sheet dimensions or logical anchors change.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageColor
import math, random, json

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/world/visual'
INK='#23222c'
def rgb(c):return ImageColor.getrgb(c) if isinstance(c,str) else c
def mix(a,b,t):
    a,b=rgb(a),rgb(b);return tuple(round(x*(1-t)+y*t) for x,y in zip(a[:3],b[:3]))
def shade(c,f):return tuple(max(0,min(255,round(x*f))) for x in rgb(c)[:3])
def p(d,pts,c,edge=INK):
    d.polygon(pts,fill=c)
    if edge:d.line(pts+[pts[0]],fill=edge,width=1)
def l(d,pts,c,w=1):d.line(pts,fill=c,width=w)
def r(d,xy,c,edge=None):d.rectangle(xy,fill=c,outline=edge)
def e(d,xy,c,edge=None):d.ellipse(xy,fill=c,outline=edge)
def new(w=96,h=96):return Image.new('RGBA',(w,h))
def pack(path,frames,columns,w,h):
    out=new(columns*w,math.ceil(len(frames)/columns)*h)
    for i,im in enumerate(frames):out.paste(im,(i%columns*w,i//columns*h))
    out.save(path,optimize=True)
    return out
def anchor(im,w,h,foot=70):
    bbox=im.getbbox()
    if not bbox:raise ValueError("blank sprite")
    crop=im.crop(bbox);f=min(w/crop.width,h/crop.height,1.0)
    if f<1:crop=crop.resize((max(1,round(crop.width*f)),max(1,round(crop.height*f))),Image.Resampling.NEAREST)
    result=new();result.paste(crop,((96-crop.width)//2,foot-crop.height));return result

# The shader-free runtime interprets pure R/G/B as hair/skin/cloth masks.
# Keep face, hands and belt aligned with the existing racial overlays.
def avatar(cls,direction,phase):
    im=new(48,56);d=ImageDraw.Draw(im)
    h=lambda v:(v,0,0);s=lambda v:(0,v,0);t=lambda v:(0,0,v)
    back=direction==1;side=direction in (2,3);shift=(0,3,-3)[phase]
    # tapered calves, segmented boots and bent walking poses
    for sign in (-1,1):
        x=24+sign*5;y=48+shift*sign
        p(d,[(x-4,34),(x+4,35),(x+3,43),(x+4,y),(x+6,y+3),(x-5,y+3),(x-5,y)],'#4e4850')
        p(d,[(x-3,36),(x,36),(x+1,44),(x-2,y)],'#898073',None)
        l(d,[(x+3,37),(x+2,45),(x+4,y)],'#32313a',2)
        p(d,[(x-5,y-2),(x+3,y-2),(x+4,y),(x+6,y+2),(x+5,y+4),(x-5,y+4)],'#584337')
        l(d,[(x-3,y),(x+3,y),(x+4,y+1)],'#b18b60')
        l(d,[(x-4,y+3),(x+4,y+3)],'#312830')
    if cls in (1,2):
        p(d,[(16,19),(31,19),(36,30),(35,41),(39,47 if cls==2 else 42),(26,51 if cls==2 else 46),(11,45),(13,31)],t(83))
        p(d,[(17,23),(23,21),(18,41),(16,45),(13,43)],t(143),None)
        l(d,[(31,23),(31,36),(35,44),(29,47)],t(179))
        l(d,[(17,43),(26,48),(34,45)],'#a58c62')
    # Narrow 3D torso with separate shoulder girdle, waist and undercloth.
    p(d,[(18,18),(29,18),(34,24),(32,32),(30,38),(18,38),(14,31),(13,25)],t(146))
    p(d,[(18,20),(23,20),(24,31),(21,35),(17,34),(16,25)],t(221),None)
    p(d,[(25,21),(30,22),(32,27),(29,35),(25,37)],t(105),None)
    if cls==0:
        # Forged steel planes, dark rivets, asymmetric polished edges.
        p(d,[(17,21),(23,19),(30,21),(32,28),(28,34),(20,34),(16,28)],'#596970')
        p(d,[(18,22),(23,21),(24,27),(21,30),(17,27)],'#a6b6b1',None)
        p(d,[(24,21),(29,23),(30,27),(28,30),(25,27)],'#768c92',None)
        l(d,[(18,23),(23,21),(29,23)],'#d9ddd0')
        for yy in [29,32]:l(d,[(17,yy),(23,yy+2),(30,yy)],'#3a4851',2);l(d,[(19,yy),(23,yy+1),(27,yy)],'#adbbaf')
        for x in [11,30]:
            p(d,[(x,22),(x+3,19),(x+9,21),(x+10,25),(x+7,29),(x+1,27)],'#63747b')
            p(d,[(x+1,22),(x+3,20),(x+7,21),(x+5,24),(x+1,24)],'#bac5b7',None)
            l(d,[(x+1,26),(x+7,28)],'#3a4851',2);d.point((x+3,25),'#d7cba4')
    elif cls==1:
        l(d,[(16,22),(29,35)],'#46362d',4);l(d,[(17,22),(30,34)],'#ae9060',2)
        r(d,(21,26,23,28),'#d7b774',INK)
        p(d,[(17,30),(23,30),(24,35),(17,35)],'#785741')
        l(d,[(18,31),(23,31)],'#b89461')
    else:
        l(d,[(17,21),(19,29),(20,35),(24,37),(29,33),(30,21)],'#c1a36d',2)
        l(d,[(21,23),(24,27),(27,23)],'#534338');r(d,(23,26,25,29),'#d5e5db',INK)
        for y in [32,35]:l(d,[(20,y),(23,y+1),(27,y)],t(194))
    # Segmented sleeves, leather vambraces and individually shaded knuckles.
    for side_sign in (-1,1):
        x=24+side_sign*11-3;dy=side_sign*shift
        p(d,[(x,25),(x+5,24),(x+7,31+dy),(x+5,37+dy),(x+1,38+dy),(x-1,31+dy)],t(126))
        l(d,[(x+1,26),(x+2,31+dy)],t(213),2)
        p(d,[(x,32+dy),(x+6,32+dy),(x+5,37+dy),(x+1,38+dy)],'#76685b')
        l(d,[(x+1,33+dy),(x+5,33+dy)],'#b8ab8b')
        p(d,[(x+1,37+dy),(x+5,37+dy),(x+6,41+dy),(x+2,42+dy),(x,40+dy)],s(159))
        l(d,[(x+2,38+dy),(x+4,38+dy)],s(214))
    p(d,[(16,35),(24,36),(31,35),(32,39),(24,41),(15,39)],'#4d382e')
    l(d,[(17,36),(23,37),(29,36)],'#aa8555')
    r(d,(22,36,26,40),'#c6a66c',INK);r(d,(23,37,25,39),'#554237')
    # Human proportions, a visible neck, shaded jaw/cheeks, readable hair strands.
    p(d,[(20,17),(28,17),(29,22),(25,24),(19,21)],s(136))
    if back:
        p(d,[(17,5),(27,4),(33,8),(34,15),(30,20),(19,20),(14,16),(14,10)],h(150))
        p(d,[(18,6),(23,5),(26,8),(21,12),(18,17),(16,15),(16,10)],h(213),None)
        for x in [20,24,28]:l(d,[(x,7),(x-1,11),(x+1,18)],h(104),2)
        l(d,[(18,20),(29,20)],s(128),2)
    else:
        p(d,[(18,5),(27,5),(32,8),(34,13),(33,17),(29,21),(21,22),(16,19),(14,15),(14,10)],s(160))
        p(d,[(17,10),(21,7),(27,8),(30,11),(28,16),(25,19),(20,18),(17,15)],s(220),None)
        p(d,[(29,10),(32,12),(32,16),(28,20),(23,21),(23,19),(27,17)],s(116),None)
        if side:
            p(d,[(17,6),(27,5),(32,8),(30,11),(24,11),(22,17),(16,17),(14,13),(15,9)],h(145))
            l(d,[(17,8),(21,6),(27,7),(29,8)],h(220),2)
            l(d,[(20,8),(19,12),(20,15)],h(99),2)
            r(d,(30,12,32,13),INK);d.point((31,12),'#dcdabf')
            p(d,[(32,14),(35,16),(31,17)],s(184),None)
            l(d,[(28,19),(31,18)],s(100))
        else:
            p(d,[(16,8),(20,4),(28,5),(32,8),(33,12),(28,10),(24,12),(21,10),(17,14),(14,11)],h(157))
            l(d,[(17,9),(20,6),(24,6),(28,7)],h(229),2)
            l(d,[(28,8),(29,10),(31,11)],h(107))
            l(d,[(18,12),(21,11),(22,12)],h(104));l(d,[(26,12),(29,11),(30,12)],h(104))
            r(d,(19,13,22,14),INK);r(d,(27,13,30,14),INK)
            d.point((20,13),'#e5d7c0');d.point((28,13),'#e5d7c0')
            l(d,[(24,13),(25,16),(23,16)],s(112));d.point((23,15),s(241))
            l(d,[(20,18),(23,19),(27,18)],s(96));l(d,[(21,20),(27,20)],s(183))
    if cls==2:
        p(d,[(12,10),(15,5),(22,1),(28,2),(34,6),(36,12),(33,16),(31,10),(28,7),(20,7),(15,15)],t(116))
        l(d,[(14,10),(18,5),(23,3),(28,4),(32,8)],t(218),2)
        l(d,[(13,11),(16,13),(18,8)],'#bda16c')
    if direction==2:im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    return im

# Natural scenery. Pixel clusters are hand-directed planes, not blurred noise.
def scenery(row,n):
    rng=random.Random(153000+row*131+n*17);im=new();d=ImageDraw.Draw(im)
    if row not in (6,8,14):e(d,(19,66,77,78),(13,20,25,110))
    if row in (0,1):
        cx=48+rng.randint(-4,4);autumn=row==0 and n in (2,7)
        pal=['#20352e','#314b39','#496849','#658359','#849d67','#abba83'] if row==0 else ['#203238','#2d4847','#41605a','#597971','#73968a','#9ab3a2']
        if autumn:pal=['#38352c','#534936','#796342','#947b48','#bfa363','#d4bb7b']
        p(d,[(cx-10,73),(cx-6,61),(cx-5,39),(cx-3,21),(cx+5,22),(cx+7,58),(cx+13,73),(cx+4,71),(cx-1,78),(cx-5,72)],'#70503b')
        for dx in [-5,-2,2,5]:
            l(d,[(cx+dx,70),(cx+dx//2,55),(cx+dx//2+1,39),(cx+dx//2,26)],rng.choice(['#4d3a35','#916744','#bc9260']),2)
        for x,y in [(cx-20,40),(cx+23,35),(cx-11,23)]:
            l(d,[(cx,55),(cx+(x-cx)//2,43),(x,y)],'#4b3832',4)
            l(d,[(cx-1,53),(cx+(x-cx)//2-1,42),(x,y-1)],'#9a7450')
        if row==0:
            lobes=[(cx,19,16,12),(cx-17,26,16,12),(cx+17,25,18,14),(cx-25,40,14,12),(cx+23,42,17,12),(cx-7,43,20,14),(cx+9,49,17,11)]
            for x,y,w,h in lobes:e(d,(x-w,y-h,x+w,y+h),pal[0])
            for x,y,w,h in lobes:
                for _ in range(46):
                    a,b=rng.randint(-w+2,w-2),rng.randint(-h+2,h-2)
                    if (a/w)**2+(b/h)**2>0.91:continue
                    k=max(1,min(5,3+int(b<0)+int(a<0)-int(b>4)+rng.choice([-1,0,0,1])))
                    xx,yy=x+a,y+b; sz=rng.randint(2,5)
                    p(d,[(xx-3,yy+1),(xx-1,yy-2),(xx+sz,yy-2),(xx+sz+1,yy+1),(xx+1,yy+3)],pal[k],None)
                    l(d,[(xx-1,yy-2),(xx+sz,yy-2)],pal[min(5,k+1)])
        else:
            for y,w in [(11,8),(21,13),(32,19),(45,25),(54,28)]:
                pts=[(cx,y-12),(cx-w,y+6),(cx-w+9,y+5),(cx-w+6,y+11),(cx,y+8),(cx+w-3,y+12),(cx+w,y+7)]
                p(d,pts,pal[1])
                for dx in range(-w+4,w-2,4):
                    yy=y+abs(dx)//3+rng.randrange(-2,2);c=pal[4 if dx<0 else 2]
                    p(d,[(cx+dx,yy-6),(cx+dx-4,yy+3),(cx+dx+3,yy+1)],c,None)
                    l(d,[(cx+dx-2,yy-2),(cx+dx+1,yy-5)],pal[5 if dx<0 else 3])
        for dx in (-13,9,15):
            l(d,[(cx+dx,74),(cx+dx//2,69),(cx,65)],'#493d32',2)
            l(d,[(cx+dx,73),(cx+dx//2,68)],'#906d4a')
    elif row in (2,8,14):
        pal=['#304638','#456047','#68815b','#92a271','#b3b98c']
        if row==14:
            # Thin hanging vines with individual leaves.
            for k in range(5):
                x=25+k*11+rng.randrange(-3,3)
                path=[(x,20),(x-4,32),(x+2,47),(x-3,61),(x+2,73)]
                l(d,path,'#344638',3);l(d,path,pal[2])
                for y in range(22,73,5):
                    xx=x+rng.randrange(-5,6);side=rng.choice([-1,1])
                    p(d,[(xx,y),(xx+side*7,y-4),(xx+side*7,y+1),(xx+side*2,y+4)],pal[rng.randrange(1,5)],None)
        else:
            if row==2:
                for x,y,w,h in [(32,62,13,9),(48,55,17,14),(62,64,15,10)]:e(d,(x-w,y-h,x+w,y+h),pal[0])
            for _ in range(48 if row==2 else 25):
                x,y=rng.randrange(24,73),rng.randrange(50 if row==8 else 40,74)
                if row==2 and ((x-48)/27)**2+((y-60)/18)**2>1:continue
                c=rng.choice(pal[1:]);l(d,[(x,y+4),(x-2,y),(x-5,y-4)],pal[0],2)
                p(d,[(x-4,y-4),(x+1,y-3),(x+4,y),(x+1,y+2),(x-3,y)],c,None)
                if row==8 and rng.randrange(4)==0:
                    c=rng.choice(['#d1b271','#c99a9d','#e4d8bd','#83a6ae'])
                    p(d,[(x-2,y-5),(x+1,y-6),(x+3,y-3),(x,y-1),(x-3,y-2)],c, None);d.point((x,y-3),'#eadd9a')
    elif row in (3,5):
        base='#82908a' if row==3 else '#977c72'
        for x,y,w,h in [(36,71,19,16),(61,70,14,10),(25,73,8,7)]:
            w=max(7,w+rng.randrange(-3,4));h=max(7,h+rng.randrange(-2,3))
            pts=[(x-w,y),(x-w+3,y-h+5),(x-5,y-h),(x+w-5,y-h+4),(x+w,y-4),(x+w-4,y+3)]
            p(d,pts,shade(base,.52));p(d,[pts[1],pts[2],pts[3],(x+2,y-6),(x-w+4,y-5)],shade(base,1.16),None)
            l(d,[pts[2],(x-4,y-9),(x+2,y-6),pts[3]],shade(base,.78),2);l(d,[pts[1],pts[2]],shade(base,1.35))
            for _ in range(15):
                xx,yy=rng.randint(x-w+4,x+w-4),rng.randint(y-h+4,y-2)
                if im.getpixel((xx,yy))[3] and rng.randrange(4)!=0:
                    l(d,[(xx,yy),(xx+2,yy+1)],shade(base,rng.choice([.65,.88,1.2])))
            for k in range(4):r(d,(x-w+4+k*3,y-2,x-w+6+k*3,y), '#5d7152' if row==3 else '#9d7356')
    elif row==4:
        pal=['#263e4b','#426f7a','#79bfc1','#c6e8d9'] if n<5 else ['#46374f','#765892','#ae88c8','#ecd7ef']
        for x,h,w in [(33,25,6),(42,39,8),(57,32,7),(64,19,6),(48,17,6)]:
            h+=rng.randint(-4,4);y=72
            pts=[(x-w,y),(x-w,y-h+8),(x,y-h),(x+w,y-h+9),(x+w,y-2),(x,y+1)]
            p(d,pts,pal[0]);p(d,[pts[1],pts[2],(x,y-1),pts[0]],pal[2],None)
            p(d,[pts[2],pts[3],pts[4],(x,y-1)],pal[1],None)
            l(d,[(x,y-h),(x,y-4)],pal[3],2);l(d,[(x-w+2,y-11),(x-1,y-15)],pal[3])
            d.point((x-1,y-h+5),'#eae8db')
    elif row in (6,7):
        x=48
        p(d,[(x-4,72),(x-5,68),(x-2,65),(x-2,41),(x+3,41),(x+3,65),(x+7,68),(x+6,72)],'#4f4038' if row==6 else '#535763')
        l(d,[(x-1,43),(x-1,67),(x-4,69)],'#a99772')
        if row==6:
            p(d,[(40,46),(55,46),(53,52),(42,52)],'#68666b');l(d,[(42,47),(53,47)],'#b5b29d')
            top=27+(n%3)*2
            p(d,[(39,46),(38,39),(44,35),(43,top+5),(49,top),(53,top+8),(57,top+5),(58,41),(53,48)],'#b4563c')
            p(d,[(43,45),(43,39),(48,37),(51,top+5),(53,39),(55,43),(52,46)],'#e9a659',None)
            p(d,[(47,44),(49,34),(52,41),(51,46)],'#ffe8a2',None)
        else:
            p(d,[(36,25),(47,14),(59,25),(56,28),(39,28)],'#606773');l(d,[(38,25),(47,16),(55,24)],'#a5a89a')
            r(d,(39,27,56,45),'#36323b',INK);r(d,(42,30,53,42),'#d39b56')
            r(d,(44,31,51,41),'#ecd59a');l(d,[(47,29),(47,43)],'#68503b',2);l(d,[(41,35),(54,35)],'#5a493a')
            r(d,(43,30,45,32),'#fff0c1');r(d,(39,44,56,47),'#74766d',INK)
    elif row==9:
        for x,y,w,h in [(26,50,22,22),(49,39,22,33)]:
            p(d,[(x,y),(x+w,y),(x+w+1,y+h-2),(x+w-4,y+h),(x+3,y+h),(x-2,y+h-3)],'#73523c')
            for dx in range(1,w-1,4):
                c=rng.choice(['#97704b','#b18857','#8b6546','#79583d'])
                r(d,(x+dx,y+2,x+dx+2,y+h-1),c);l(d,[(x+dx+1,y+5),(x+dx+1,y+h-4)],shade(c,.78))
            e(d,(x-1,y-4,x+w+1,y+5),'#b09161',INK);e(d,(x+3,y-2,x+w-3,y+2),'#755c42')
            for yy in [y+6,y+h-7]:
                r(d,(x-1,yy,x+w+1,yy+3),'#515963',INK);l(d,[(x,yy),(x+w,yy)],'#a4a99d')
                for xx in [x+4,x+w-4]:d.point((xx,yy+1),'#d0c4a2')
    elif row==10:
        p(d,[(27,64),(67,64),(70,70),(63,74),(30,74),(25,69)],'#4b5158')
        p(d,[(34,18),(60,18),(62,63),(34,63)],'#6c7577')
        p(d,[(36,20),(42,20),(42,62),(36,63)],'#a4a89b',None)
        p(d,[(54,20),(60,20),(60,62),(54,63)],'#424c54',None)
        for yy in range(26,61,9):
            l(d,[(35,yy),(46,yy+1),(60,yy)],'#3d4750',2);l(d,[(35,yy+2),(46,yy+3),(53,yy+2)],'#98a294')
        p(d,[(30,14),(64,14),(67,20),(61,25),(34,24),(28,21)],'#788386')
        l(d,[(31,15),(62,15),(65,19)],'#b3b6a5')
        for yy in range(25,61,6):
            l(d,[(46,yy),(48,yy+2),(50,yy)],'#aaa18c')
        for _ in range(20):
            x,y=rng.randrange(30,65),rng.randrange(53,70);r(d,(x,y,x+2,y+1),rng.choice(['#405449','#617657','#81916b']))
    elif row==11:
        # Bone piles: actual cracked skulls, loose rib and femur silhouettes.
        for x,y,dx in [(31,69,13),(64,67,-13),(48,72,11)]:
            l(d,[(x,y),(x+dx,y-11)],'#857b65',6);l(d,[(x,y-1),(x+dx,y-12)],'#c6bba0',3)
            for xx,yy in [(x,y),(x+dx,y-11)]:e(d,(xx-3,yy-3,xx+3,yy+3),'#bfb79d',INK)
        p(d,[(34,46),(42,40),(54,40),(61,47),(60,58),(55,62),(53,70),(43,70),(41,61),(35,57)],'#c8c0aa')
        p(d,[(36,47),(43,42),(51,42),(52,48),(41,53),(36,51)],'#e3dbc2',None)
        for x in [39,51]:e(d,(x,51,x+7,58),'#45404a',INK)
        p(d,[(47,57),(44,62),(50,62)],'#564c4a',None)
        for x in [44,48,52]:l(d,[(x,66),(x,69)],'#6c655a')
        l(d,[(48,41),(46,46),(49,49)],'#8c8370')
    elif row==12:
        for x,y,w,h in [(32,72,11,18),(58,72,13,25),(49,74,8,12)]:
            stem='#b5b7a0';cap=['#598c80','#8e91b0','#c6a164'][n%3]
            p(d,[(x-3,y),(x-3,y-h+5),(x+3,y-h+5),(x+3,y)],stem);l(d,[(x-1,y-h+6),(x-1,y-1)],'#dde0bb')
            p(d,[(x-w,y-h+7),(x-w+3,y-h),(x-2,y-h-6),(x+5,y-h-6),(x+w,y-h+4),(x+w-2,y-h+9),(x-w+2,y-h+10)],shade(cap,.75))
            p(d,[(x-w+2,y-h+4),(x-2,y-h-5),(x+5,y-h-4),(x+w-2,y-h+4),(x+1,y-h+3)],cap,None)
            for dx in (-4,0,5):d.point((x+dx,y-h+rng.randrange(-4,3)),mix(cap,'#ebe2b9',.65))
    elif row==13:
        p(d,[(23,29),(73,29),(73,68),(69,74),(27,74),(23,68)],'#4b382f')
        l(d,[(25,30),(70,30),(70,71)],'#ab8151',2);r(d,(29,34,67,67),'#2e292c')
        for yy in (35,51):
            x=31
            while x<65:
                w=rng.randrange(3,7);h=rng.randrange(9,15);c=rng.choice(['#777d7b','#8b6953','#9c895d','#546b72','#97696e'])
                r(d,(x,yy+13-h,min(65,x+w-1),yy+13),c);l(d,[(x,yy+14-h),(x,yy+12)],mix(c,'#e3c79b',.4))
                l(d,[(x+1,yy+16-h),(min(65,x+w-1),yy+16-h)],'#bda374')
                x+=w+1
            r(d,(28,yy+14,68,yy+16),'#7c5e45',INK);l(d,[(30,yy+14),(65,yy+14)],'#b99261')
    return im

# Shared semantic palettes of steel/cloth, but different silhouettes by species.
def creature_colors(spec,name):
    base=rgb(spec.get('tint') or {'warden':'#8b699b','sentinel':'#8b9fa0','mushling':'#b97575','rat':'#927a63'}.get(name,'#96a49d'))
    return base, mix(base,'#252735',.61),mix(base,'#353642',.27),mix(base,'#dfdec2',.42),mix(base,'#f7e2a2',.70)
def humanoid(name,spec,idx,f,kind):
    base,deep,mid,hi,glow=creature_colors(spec,name);im=new();d=ImageDraw.Draw(im)
    rng=random.Random(1539+idx);step=[0,1,5,-4][f];boss=spec.get('boss',False) or name in ('warden','eclipse_lord','conclave_oracle','orc_champion','undead_lich')
    orc=name.startswith('orc');gob=name.startswith('goblin');troll=name.startswith('troll');demon=name.startswith('demon')
    mage=kind=='mage';bone=kind=='skeleton';civil=orc or troll or gob or demon or name=='pirate' or name=='raider'
    flesh=base if orc or troll or gob or demon else rgb('#a68771')
    metal=mix(base,'#a5afaa',.35)
    steel_dark=mix(metal,'#262935',.65)
    # Foot spacing and profile, individually articulated greaves.
    for side in [-1,1]:
        x=48+side*(9 if not troll else 13);y=69+side*step
        color='#494049' if civil or mage else steel_dark
        p(d,[(x-6,48),(x+6,47),(x+5,57),(x+4,y-4),(x+8,y-1),(x+8,y+3),(x-7,y+3),(x-7,y)],color)
        p(d,[(x-4,49),(x+1,49),(x+1,57),(x-3,y-5)],mid if not civil else '#8c7155',None)
        l(d,[(x-4,59),(x+3,58),(x+4,y-3)],hi if not civil else '#9c8161')
        l(d,[(x-5,y),(x+5,y)],'#a39a81')
    if mage or boss:
        p(d,[(34,28),(61,28),(67,41),(69,57),(78,72),(61,75),(49,71),(35,76),(20,70),(28,53)],deep)
        for x in [30,37,57,64]:
            p(d,[(x,39),(x+3,42),(x+5,60),(x+3,72),(x-2,69)],mid,None)
            l(d,[(x,42),(x+2,59),(x+1,69)],hi if boss else base)
        l(d,[(25,70),(35,73),(49,69),(61,73),(75,70)],'#b9a274')
    # Waist and anatomical chest planes, not a rectangular helmet-on-box.
    p(d,[(37,29),(58,29),(65,35),(62,48),(56,56),(39,56),(33,47),(31,35)],mid)
    if bone:
        l(d,[(47,32),(48,50)],'#d9c9ad',4)
        for y in range(35,50,4):
            l(d,[(35,y),(40,y+3),(48,y+4),(58,y+1),(61,y-1)],'#352e37',4)
            l(d,[(35,y),(40,y+2),(48,y+3),(58,y+1),(61,y-1)],hi,2)
    elif not mage:
        p(d,[(36,31),(46,29),(59,31),(62,39),(56,48),(49,52),(41,49),(35,41)],metal if not civil else deep)
        p(d,[(37,32),(45,31),(46,39),(40,42),(36,38)],hi if not civil else mix(flesh,'#d1b78b',.25),None)
        p(d,[(48,32),(57,33),(61,38),(54,42),(48,40)],base,None)
        l(d,[(38,32),(46,30),(57,33)],hi,2)
        for y in [43,48]:
            l(d,[(36,y),(43,y+3),(49,y+4),(58,y)],steel_dark,3)
            l(d,[(38,y),(47,y+3),(56,y)],hi)
    else:
        p(d,[(36,30),(48,27),(59,31),(57,48),(49,55),(39,49)],base)
        for x in [40,55]:l(d,[(x,32),(x-1,43),(48,51)],hi,2)
        p(d,[(44,34),(48,30),(52,34),(48,41)],glow,deep)
    p(d,[(35,51),(48,53),(61,51),(63,57),(48,59),(34,57)],'#554133')
    l(d,[(36,52),(46,54),(59,52)],'#b08d60');r(d,(45,53,51,58),'#c2a670',INK);r(d,(47,54,49,57),'#4f3b32')
    # Arms with elbow, glove and asymmetry. Weapon-side shoulder unarmored for casters.
    for side in (-1,1):
        x=48+side*(16 if not troll else 20)
        y=34+(1 if side<0 else 0)+side*step//2
        p(d,[(x-7,y),(x+6,y-1),(x+9,y+7),(x+6,y+16),(x+4,y+22),(x-4,y+23),(x-7,y+15),(x-9,y+6)],flesh if civil else mid)
        p(d,[(x-6,y+2),(x+2,y+1),(x+5,y+7),(x+1,y+11),(x-6,y+8)],mix(flesh,hi,.4) if civil else metal,None)
        l(d,[(x-6,y+3),(x+1,y+1)],hi,2)
        if not mage:
            p(d,[(x-6,y+13),(x+5,y+11),(x+5,y+19),(x-4,y+21)],steel_dark if not civil else '#6d523d')
            l(d,[(x-5,y+13),(x+4,y+12)],hi)
        p(d,[(x-4,y+19),(x+4,y+18),(x+5,y+23),(x+1,y+26),(x-4,y+25)],flesh if civil else deep)
        l(d,[(x-2,y+20),(x+2,y+19)],hi)
    # Distinct head materials: skull, hood, living skin, or forged visor.
    if bone or name=='undead_lich':
        p(d,[(38,12),(46,8),(55,11),(60,19),(58,28),(53,32),(51,36),(43,36),(40,31),(35,24)],'#c0b6a2')
        p(d,[(39,13),(46,10),(52,12),(51,18),(42,20),(37,17)],'#e4dcc6',None)
        for x in [39,50]:e(d,(x,20,x+8,26),'#302b36');r(d,(x+3,22,x+4,23),glow)
        p(d,[(48,25),(45,29),(50,29)],'#544d50',None)
        for x in [42,46,50,54]:l(d,[(x,31),(x,35)],'#625b54')
    elif civil:
        p(d,[(39,13),(54,12),(59,17),(60,24),(64,27),(57,32),(51,36),(42,35),(36,30),(33,24),(37,19)],flesh)
        p(d,[(38,16),(46,13),(54,16),(54,21),(48,20),(43,24),(36,23)],mix(flesh,'#e1c8a0',.37),None)
        p(d,[(57,20),(60,26),(54,32),(47,35),(43,31),(49,29)],shade(flesh,.65),None)
        for x in [40,51]:l(d,[(x-1,22),(x+4,21)],deep,2);r(d,(x,23,x+3,24),glow,INK)
        l(d,[(47,24),(49,28),(45,28)],shade(flesh,.62));l(d,[(42,31),(52,31)],INK,2)
        if orc or gob or troll:
            for side in [-1,1]:
                p(d,[(48+side*9,18),(48+side*(20 if gob else 16),14),(48+side*15,26),(48+side*9,28)],flesh)
                if not gob:p(d,[(48+side*5,32),(48+side*8,25),(48+side*9,32)],'#ded2ae')
        if demon:
            for side in [-1,1]:p(d,[(48+side*7,16),(48+side*17,4),(48+side*15,17),(48+side*10,21)],'#ad9986')
        if name in ('raider','pirate'):
            p(d,[(33,18),(39,11),(55,11),(62,17),(55,20),(40,18)],'#473b43')
            l(d,[(39,12),(55,12)],'#ae8b63')
    elif mage:
        p(d,[(35,27),(33,20),(38,9),(48,5),(59,10),(64,20),(61,29),(54,34),(40,33)],deep)
        p(d,[(37,23),(41,14),(48,11),(55,15),(59,23),(55,30),(42,30)],'#302d39')
        l(d,[(35,24),(39,12),(48,7),(58,13),(62,23)],hi,2)
        for x in [42,52]:r(d,(x,22,x+4,23),glow)
        l(d,[(40,28),(48,31),(57,28)],mid)
    else:
        p(d,[(36,24),(37,15),(44,9),(54,10),(60,15),(63,25),(58,34),(40,34)],steel_dark)
        p(d,[(38,17),(44,11),(53,12),(58,16),(54,20),(43,19)],metal,None)
        l(d,[(39,17),(44,12),(53,13),(57,16)],hi,2)
        p(d,[(39,21),(48,19),(59,22),(58,27),(49,25),(39,27)],'#282933')
        l(d,[(40,23),(45,22),(49,23),(57,23)],glow)
        p(d,[(43,27),(49,29),(55,27),(57,31),(49,35),(41,31)],metal)
        l(d,[(49,26),(49,32)],hi,2)
        if boss:
            for side in [-1,1]:p(d,[(48+side*9,16),(48+side*18,5),(48+side*16,15),(48+side*11,24)],hi)
    # Actual weapon silhouettes and profession-specific equipment.
    if mage:
        x=76;l(d,[(x,69),(x-2,21)],'#30272a',7);l(d,[(x,69),(x-2,21)],'#8f6748',4);l(d,[(x-1,66),(x-3,23)],'#c0a277')
        if 'alchemist' in name:
            e(d,(64,42,77,56),'#41624c',INK);e(d,(66,45,75,53),'#89b280');r(d,(69,39,73,43),'#c5b484',INK)
        else:
            p(d,[(x-9,18),(x-5,9),(x+2,5),(x+9,15),(x+5,23),(x-3,25)],deep)
            p(d,[(x-6,16),(x+1,8),(x+6,16),(x+2,21),(x-4,21)],glow)
            l(d,[(x-4,15),(x+1,10),(x+3,15)],'#f4edd4')
    elif 'archer' in name or 'hunter' in name:
        l(d,[(70,27),(79,35),(83,46),(80,58),(71,67)],INK,6)
        l(d,[(70,27),(79,35),(83,46),(80,58),(71,67)],'#a88a58',3)
        l(d,[(70,27),(71,67)],'#e1d5b3');l(d,[(67,45),(85,45)],'#c1b99d')
    elif orc or troll:
        l(d,[(73,70),(76,30)],'#342b2b',7);l(d,[(73,70),(76,30)],'#9c7652',4)
        p(d,[(67,29),(68,22),(80,20),(87,26),(84,39),(73,35)],metal)
        l(d,[(79,22),(85,27),(83,37)],'#d8d9c6',2)
    else:
        l(d,[(71,70),(76,48)],'#725238',5)
        p(d,[(73,49),(77,22),(83,13),(84,26),(79,51)],metal)
        l(d,[(80,18),(79,43),(77,49)],'#e0ded1',2);l(d,[(70,48),(85,52)],'#ad8b58',4)
        if not bone:
            p(d,[(22,40),(31,36),(36,44),(34,59),(28,64),(20,57)],steel_dark)
            p(d,[(23,41),(29,38),(31,46),(29,58),(24,56)],metal,None)
            l(d,[(22,41),(29,37),(34,43)],hi,2);r(d,(26,45,29,49),'#c4aa72',INK)
    if name=='undead_lich':p(d,[(36,13),(34,4),(43,9),(48,1),(52,8),(61,3),(59,14)],'#c0a66d')
    if name=='conclave_oracle':
        e(d,(38,34,58,54),None,'#e7c990');e(d,(43,39,53,49),glow,deep)
    w,h=(79,73) if boss else (66,58)
    if gob:w,h=51,45
    if troll:w,h=76,67
    return anchor(im,w,h)

def golem(name,spec,idx,f):
    base,deep,mid,hi,glow=creature_colors(spec,name);im=new();d=ImageDraw.Draw(im);rng=random.Random(5300+idx)
    boss=spec.get('boss',False) or name in ('colossus','saffron_sentinel')
    wood=name=='treant';ice='ice' in name or 'glacial' in name or 'winter' in name;lava='magma' in name or 'ember' in name
    core='#f2c05e' if lava or name=='saffron_sentinel' else ('#bff2f3' if ice else '#a6e4ca')
    if not (wood or ice or lava):core=mix(base,'#e1e4cf',.7)
    def rock(x,y,w,h,seed):
        q=random.Random(seed)
        pts=[(x-w,y),(x-w+2,y-h+4),(x-w//3,y-h),(x+w-3,y-h+3),(x+w,y-2),(x+w-5,y+3),(x-w+2,y+3)]
        p(d,pts,mid)
        p(d,[pts[1],pts[2],pts[3],(x+2,y-h//2),(x-w+3,y-5)],hi,None)
        p(d,[(x+2,y-h//2),pts[3],pts[4],pts[5],(x+2,y+1)],deep,None)
        l(d,[pts[1],pts[2],pts[3]],mix(hi,'#e4e3cd',.32),2)
        l(d,[(x-w+5,y-h//2),(x-1,y-h//2+2),(x+2,y-2)],deep,2)
        for _ in range(6):
            xx,yy=q.randint(x-w+3,x+w-3),q.randint(y-h+5,y-3)
            if im.getpixel((xx,yy))[3]:l(d,[(xx,yy),(xx+1,yy-1)],q.choice([base,deep,hi]))
        if lava: l(d,[(x-w+4,y-h+5),(x,y-h//2),(x-2,y),(x+3,y+1)],'#e48245',2)
        if wood:
            for dx in [-4,1,5]:l(d,[(x+dx,y-h+4),(x+dx-1,y-2)],deep,2)
        if ice:l(d,[(x-w+4,y-3),(x+1,y-4),(x+w-1,y-8)],core)
    for side in (-1,1):
        x=48+side*13;dy=side*[0,1,4,-3][f]
        rock(x,72+dy,11,16,idx+side);rock(x,57+dy,9,14,idx+side+11)
    rock(48,58,24,24,idx+130)
    rock(48,39,19,20,idx+91)
    for side in (-1,1):
        x=48+side*25
        rock(x,43,13,18,idx+side+50)
        rock(x+side*4,57+(f%2),11,14,idx+side+25)
        rock(x+side*6,65+(f%2),10,10,idx+side+5)
        if wood or ice:
            p(d,[(x-6,34),(x-3,19),(x+3,12),(x+7,36)],base)
            l(d,[(x+2,16),(x+2,32)],hi,2)
    rock(48,35,13,18,idx+71)
    p(d,[(39,25),(46,23),(55,25),(57,29),(39,29)],deep)
    l(d,[(41,26),(46,25),(50,26),(55,26)],core,2)
    p(d,[(40,44),(47,39),(55,43),(54,51),(47,55),(40,50)],deep)
    p(d,[(43,44),(48,41),(52,45),(52,49),(47,52),(43,49)],core,None)
    l(d,[(44,45),(48,42),(50,45)],'#e4e6cf',2)
    if wood:
        for x,y in [(30,30),(61,28),(21,49),(71,45)]:
            p(d,[(x-6,y+4),(x-8,y-6),(x,y-3),(x+7,y-13),(x+6,y+6)],'#678056');l(d,[(x,y),(x+6,y-9)],'#a5aa79')
    if boss:
        for side in [-1,1]:p(d,[(48+side*8,22),(48+side*17,5),(48+side*14,24)],hi)
    return anchor(im,85 if boss else 68,73 if boss else 62)

def dragon(name,spec,idx,f):
    base,deep,mid,hi,glow=creature_colors(spec,name);im=new();d=ImageDraw.Draw(im);rng=random.Random(53000+idx)
    hydra=name=='marsh_hydra';sea=name=='leviathan';young=name=='dragon_young';wing_shift=[0,-5,5,-3][f]
    def limb(pts,color,w):
        l(d,pts,INK,w+3);l(d,pts,color,w);l(d,[(x-1,y-1) for x,y in pts],hi,2)
    # Sweeping tail, folded haunches and large ribbed membranous wings.
    limb([(52,58),(38,65),(25,70),(12,66),(9,57),(18,51)],mid,10 if not young else 7)
    for x,y in [(14,64),(25,69),(36,65),(47,60)]:
        p(d,[(x-4,y-3),(x-1,y-10),(x+4,y-4),(x+2,y+1)],hi)
    if not hydra:
        for side in [-1,1]:
            root=(48+side*7,48)
            wing=[root,(48+side*18,29+wing_shift),(48+side*39,11+wing_shift),(48+side*34,35),(48+side*42,48),(48+side*25,42),(48+side*26,57)]
            p(d,wing,deep)
            for a,b in [(1,2),(2,3),(3,5),(5,6)]:
                p(d,[root,wing[a],wing[b]],mix(mid,base,.22 if side<0 else .05),None)
            for i in [2,3,5,6]:l(d,[root,wing[i]],base,2)
            l(d,[wing[0],wing[1],wing[2]],hi,2)
            if sea:l(d,[wing[2],wing[3],wing[4],wing[5]],'#a8d8c6')
    p(d,[(32,50),(42,40),(58,40),(68,49),(66,60),(57,68),(40,69),(32,60)],mid)
    p(d,[(34,50),(43,42),(56,42),(63,47),(55,53),(43,55)],base,None)
    for y in range(46,63,5):
        for x in range(37+(y%2)*2,62,6):
            p(d,[(x-2,y),(x+1,y-2),(x+4,y),(x+1,y+3)],base,None);l(d,[(x-2,y),(x+1,y-2),(x+3,y)],hi)
    for side in [-1,1]:
        x=48+side*14;y=67+side*(f%2)
        p(d,[(x-7,y-14),(x+5,y-12),(x+6,y-3),(x+10,y+3),(x-7,y+3)],deep)
        p(d,[(x-5,y-12),(x+2,y-12),(x+4,y-5),(x-2,y)],base,None)
        for k in (0,4,8):p(d,[(x-5+k,y),(x-2+k,y),(x-1+k,y+5),(x-4+k,y+3)],'#cdc4a8')
    heads=[(40,25),(61,21),(73,39)] if hydra else [(65,29)]
    for x,y in heads:
        limb([(53,53),(x-7,y+16),(x-5,y+5),(x,y)],base,12)
        for j in range(3):
            yy=y+10+j*4;l(d,[(x-11-j,yy),(x-4-j,yy+2)],hi,2)
        p(d,[(x-11,y-5),(x-7,y-14),(x-2,y-7),(x+6,y-12),(x+9,y-3),(x+16,y+1),(x+15,y+8),(x+5,y+12),(x-8,y+7)],base)
        p(d,[(x-7,y-6),(x-3,y-9),(x+5,y-6),(x+8,y-2),(x-1,y+1)],hi,None)
        p(d,[(x+1,y+4),(x+13,y+3),(x+15,y+7),(x+6,y+10),(x-1,y+8)],hi,None)
        l(d,[(x-1,y+7),(x+13,y+7)],deep,2)
        r(d,(x+2,y-1,x+5,y+1),INK);d.point((x+3,y-1),glow)
        for xx in [x+4,x+10]:p(d,[(xx,y+7),(xx+2,y+7),(xx+1,y+11)],'#eee0b7',None)
        p(d,[(x-10,y-5),(x-15,y-16),(x-5,y-9)],hi)
    return anchor(im,56 if young else 85,49 if young else 73)

def quadruped(name,spec,idx,f):
    base,deep,mid,hi,glow=creature_colors(spec,name);im=new();d=ImageDraw.Draw(im);rng=random.Random(1552+idx)
    stag=name=='aurora_stag';boar=name=='wild_boar';rat=name=='rat';fox=name=='glacial_fox';lizard=name in ('ember_lizard','dune_lizard')
    xh=68;yh=39 if stag else (48 if boar or rat else 40);ybody=48 if stag else 53;step=[0,2,-4,4][f]
    # Tapered legs with hocks and paws; rear legs first.
    for i,x in enumerate([31,44,57,66]):
        y=69+(step if i%2 else -step)
        if stag:
            pts=[(x-3,ybody-1),(x+3,ybody),(x+1,y-9),(x+4,y-4),(x+3,y),(x-2,y),(x-3,y-6)]
        else:pts=[(x-5,ybody+2),(x+5,ybody+2),(x+6,y-8),(x+4,y-3),(x+8,y),(x+7,y+2),(x-5,y+3),(x-4,y-3),(x-6,y-8)]
        p(d,pts,deep if i in (1,3) else mid)
        l(d,[(x-2,ybody+4),(x+1,y-8),(x-1,y-3)],base,2)
    if rat or lizard:
        l(d,[(32,61),(20,67),(10,64),(6,55),(12,49)],INK,5);l(d,[(32,61),(20,67),(10,64),(6,55),(12,49)],mid,3)
    else:
        p(d,[(32,ybody),(19,ybody-5),(13,ybody-16),(6,ybody-11),(14,ybody+4),(30,ybody+8)],mid)
        l(d,[(12,ybody-12),(19,ybody-5),(28,ybody)],hi,2)
        if fox:p(d,[(6,ybody-11),(13,ybody-14),(16,ybody-5),(12,ybody+1)],'#d7e0d7',None)
    body=[(24,ybody-2),(31,ybody-13),(44,ybody-15),(56,ybody-11),(67,ybody-8),(67,ybody+5),(52,ybody+13),(34,ybody+11),(26,ybody+6)]
    p(d,body,mid)
    p(d,[(26,ybody-5),(33,ybody-12),(45,ybody-14),(56,ybody-10),(60,ybody-5),(47,ybody-6),(37,ybody-3)],base,None)
    p(d,[(31,ybody+3),(42,ybody+3),(51,ybody+7),(62,ybody+1),(58,ybody+9),(49,ybody+12),(34,ybody+9)],deep,None)
    for _ in range(36):
        x,y=rng.randrange(30,62),rng.randrange(ybody-11,ybody+8)
        if not im.getpixel((x,y))[3]:continue
        l(d,[(x,y),(x+2,y+1)],rng.choice([base,mid,hi]))
    if boar:
        for x in range(29,59,5):p(d,[(x-3,ybody-10),(x,ybody-19),(x+3,ybody-12)],deep)
    if lizard:
        for x in range(29,60,6):p(d,[(x-3,ybody-12),(x,ybody-20),(x+3,ybody-11)],hi)
    if stag:
        p(d,[(57,ybody),(57,yh-8),(64,yh-13),(69,yh-6),(65,ybody+9)],base)
        l(d,[(59,yh-7),(59,ybody),(62,ybody+5)],hi,2)
    p(d,[(xh-12,yh+8),(xh-9,yh-5),(xh-5,yh-10),(xh,yh-6),(xh+5,yh-12),(xh+7,yh-3),(xh+13,yh+5),(xh+12,yh+11),(xh+2,yh+14),(xh-9,yh+12)],base)
    p(d,[(xh-4,yh+1),(xh+4,yh-2),(xh+5,yh+4),(xh+13,yh+5),(xh+12,yh+9),(xh+2,yh+11)],hi,None)
    p(d,[(xh+2,yh+8),(xh+12,yh+8),(xh+11,yh+12),(xh+2,yh+13)],deep,None)
    r(d,(xh+1,yh-1,xh+4,yh+1),INK);d.point((xh+2,yh-1),glow);r(d,(xh+11,yh+5,xh+14,yh+8),INK)
    if rat:e(d,(xh-11,yh-12,xh-1,yh),base,INK);e(d,(xh-9,yh-10,xh-4,yh-4),hi)
    if boar:p(d,[(xh+4,yh+10),(xh+7,yh+11),(xh+9,yh+3),(xh+9,yh+12),(xh+5,yh+15)],'#e5d3ab')
    if stag:
        for side in [-1,1]:
            x=xh+side*4;l(d,[(x,yh-8),(x+side*6,yh-21),(x+side*8,yh-29)],INK,5);l(d,[(x,yh-8),(x+side*6,yh-21),(x+side*8,yh-29)],hi,3)
            l(d,[(x+side*6,yh-21),(x-side*2,yh-27)],hi,2)
    return anchor(im,48 if rat else (75 if stag else 67),39 if rat else (68 if stag else 55))

SPECS=json.JSONDecoder().raw_decode((ROOT/'game/content.gd').read_text().split('const ENEMY_TYPES = ',1)[1])[0]
# Every new image is authored in the existing atlas, with species indices unchanged.
def main():
    pack(OUT/'heroes.png',[avatar(c,d,f) for c in range(3) for d in range(4) for f in range(3)],12,48,56)
    pack(OUT/'scenery.png',[scenery(row,n) for row in range(15) for n in range(10)],10,96,96)
    atlas=Image.open(OUT/'monsters.png').convert('RGBA')
    redesigned=[]
    for idx,(name,spec) in enumerate(SPECS.items()):
        kind=spec.get('art','')
        if name in ['sentinel','colossus','treant'] or kind=='golem':fn=lambda f:golem(name,spec,idx,f)
        elif kind=='dragon' or name in ['dragon_young','dragon_drake']:fn=lambda f:dragon(name,spec,idx,f)
        elif name in ['warden','runeguard','eclipse_guard','eclipse_lord','revenant'] or kind in ['humanoid','mage','skeleton']:
            if name in ['echo_sprite','archive_wisp','shade','chained_wraith']:continue
            typ='skeleton' if name in ('revenant','wandering_skeleton','bone_sentinel') else ('mage' if kind=='mage' or name=='eclipse_lord' else 'knight')
            fn=lambda f:humanoid(name,spec,idx,f,typ)
        elif name in ['rat','wolf','frost_wolf','void_beast','wild_boar','glacial_fox','aurora_stag','ember_lizard','dune_lizard']:fn=lambda f:quadruped(name,spec,idx,f)
        else:continue
        redesigned.append(name)
        for f in range(4):
            n=idx*4+f;atlas.paste(fn(f),(n%8*96,n//8*96))
    atlas.save(OUT/'monsters.png',optimize=True)
    print(f"36 avatar poses, 150 scenery cells, {len(redesigned)} species / {4*len(redesigned)} poses redrawn")
    print(", ".join(redesigned))

if __name__=='__main__':main()
