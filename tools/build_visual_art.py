"""Original BRUMAVALE pixel art, 2x internal resolution. Run with Python + Pillow.
All geometry, palettes, dithering and poses are authored here, not from other games.
"""
from PIL import Image, ImageDraw, ImageColor
from pathlib import Path
import random, math, json

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/world/visual'; OUT.mkdir(exist_ok=True)
C=json.JSONDecoder().raw_decode((ROOT/'game/content.gd').read_text().split('const ENEMY_TYPES = ',1)[1])[0]
def rgb(c): return ImageColor.getrgb(c) if isinstance(c,str) else c
def shade(c,v):
    c=rgb(c);return tuple(max(0,min(255,round(x*v))) for x in c[:3])
def mix(a,b,v):
    a,b=rgb(a),rgb(b);return tuple(round(x*(1-v)+y*v) for x,y in zip(a,b))
def pol(d,pts,c,edge=None):
    d.polygon(pts,fill=rgb(c))
    if edge: d.line(pts+[pts[0]],fill=rgb(edge),width=1)
def box(d,xy,c,edge=None):d.rectangle(xy,fill=rgb(c),outline=rgb(edge) if edge else None)
def line(d,pts,c,w=1):d.line(pts,fill=rgb(c),width=w)
def dot(d,xy,c):d.point(xy,fill=rgb(c))
def ellipse(d,xy,c,edge=None):d.ellipse(xy,fill=rgb(c),outline=rgb(edge) if edge else None)
def rgba(w,h):return Image.new('RGBA',(w,h))
def pack(name,frames,columns,w,h):
    a=rgba(columns*w,math.ceil(len(frames)/columns)*h)
    for n,f in enumerate(frames):a.paste(f,((n%columns)*w,(n//columns)*h))
    a.save(OUT/name,optimize=True)
    return a
# rows are an explicit contract with game/visuals.gd.
FLOORS=[
 ('meadow','#50694e','#81946b','#384c3c'),('wildflowers','#50664e','#8b9b6a','#344b3d'),
 ('road','#847c67','#b1a48b','#554d42'),('cave','#515b63','#7d8891','#333d49'),
 ('flagstone','#666a70','#93989a','#424853'),('sand','#8e7958','#b9a079','#62523e'),
 ('snow','#7d939d','#a7b5b8','#506877'),('ash','#55484b','#80625b','#382f37'),
 ('marsh','#3f5b50','#58776a','#293d39'),('water','#244b5b','#3e7380','#142e40'),
 ('cliff','#273342','#526170','#131c28'),('rockface','#47596a','#8396a0','#283544'),
 ('walltop','#292e38','#444d53','#1a202a'),('wallface','#4c5158','#818079','#252a31'),
 ('roof','#64464a','#b98065','#372c37'),('facade','#97876d','#dac6a1','#594638'),
 ('door','#514139','#95714c','#28272a'),('bridge','#6c5743','#a58b63','#42352f'),
 ('fence','#5c5545','#a18a5e','#2b3030'),('grass_dark','#3d5348','#657b58','#283b35'),
 ('coastal','#646d64','#8c9180','#404d49'),('snowroad','#677a85','#96a6ac','#3a515b'),
 ('mossstone','#4b6257','#78917a','#2d4039'),('lava','#6a383d','#a96143','#34232d')]
def tile(row,n):
    name,base,hi,lo=FLOORS[row];r=random.Random(800+row*71+n*5)
    im=Image.new('RGBA',(32,32),rgb(base)+(255,));d=ImageDraw.Draw(im)
    # gently clustered noise, rather than blurry interpolation
    for _ in range(39):
        x,y=r.randrange(32),r.randrange(32)
        color=mix(base,hi if r.randrange(2) else lo,r.choice([.12,.22,.36,.52]))
        box(d,(x,y,min(31,x+r.choice([0,0,1,2])),min(31,y+r.choice([0,0,1]))),color)
    if name in ('meadow','wildflowers','marsh','grass_dark'):
        for _ in range(7):
            x,y=r.randrange(1,30),r.randrange(4,31)
            line(d,[(x,y),(x-1,y-3),(x-2,y-4)],mix(base,hi,.67));line(d,[(x,y),(x+1,y-2)],mix(base,lo,.4))
            if name=='wildflowers' and r.randrange(3)==0:dot(d,(x-1,y-4),r.choice(['#d3b575','#c98ca2','#e1d9bc']))
        for _ in range(3):
            x,y=r.randrange(2,29),r.randrange(3,29)
            line(d,[(x-1,y),(x+1,y)],lo);dot(d,(x,y-1),hi)
    elif name in ('road','flagstone','snowroad','mossstone','walltop','wallface'):
        # uneven, staggered slate blocks with chipped upper edges and recessed mortar
        for yy in range(-1,32,8):
            for xx in range(-7 if (yy//8)%2 else 0,32,12):
                x=xx; y=yy
                delta=r.choice([-.10,-.04,.02,.07,.13]);c=mix(base,hi if delta>0 else lo,abs(delta)*3)
                pol(d,[(x+1,y+1),(x+10,y+1),(x+11,y+3),(x+11,y+6),(x+9,y+7),(x+1,y+7),(x,y+5)],c)
                line(d,[(x+1,y+1),(x+9,y+1),(x+11,y+3)],mix(c,hi,.48))
                line(d,[(x+10,y+7),(x+1,y+7),(x,y+5)],mix(c,lo,.8))
                for j in range(3):
                    dot(d,(x+r.randrange(2,10),y+r.randrange(2,6)),mix(c,hi,.32))
        if name in ('road','flagstone','mossstone') and n in (1,4,7):
            x,y=r.randrange(5,23),r.randrange(5,25)
            pts=[(x,y),(x+3,y+1),(x+2,y+4),(x+7,y+6),(x+9,y+9)]
            line(d,pts,lo,1);line(d,[(a,b+1) for a,b in pts],mix(base,hi,.35),1)
            for _ in range(5):
                xx=x+r.randrange(-3,7);yy=y+r.randrange(-4,5)
                if 0<=xx<32 and 0<=yy<32:dot(d,(xx,yy),mix(base,'#879878',.5))
        if name=='wallface':
            box(d,(0,0,31,2),hi);box(d,(0,27,31,31),lo)
            line(d,[(0,26),(31,26)],mix(base,lo,.55),2)
    elif name in ('cave','cliff','rockface','ash','lava'):
        for _ in range(9):
            x,y=r.randrange(31),r.randrange(31);w=r.randrange(5,14);h=r.randrange(3,8)
            c=mix(base, hi if r.randrange(2) else lo,r.uniform(.18,.52))
            pts=[(x-w//2,y),(x-w//3,y-h//2),(x+w//3,y-h//2),(x+w//2,y),(x+w//3,y+h//2),(x-w//3,y+h//2)]
            pol(d,pts,c)
            line(d,pts[:3],mix(c,hi,.44));line(d,pts[3:],mix(c,lo,.8))
        if name in ('cliff','rockface'):
            for x in range(-6,32,8):
                pts=[(x,0),(x+4,8),(x+2,18),(x+6,25),(x+4,31)]
                line(d,pts,lo,2);line(d,[(a+2,b) for a,b in pts],mix(base,hi,.60))
            if name=='rockface':
                box(d,(0,0,31,3),mix(base,hi,.65))
                box(d,(0,29,31,31),lo)
        if name=='lava':
            for _ in range(3):
                x,y=r.randrange(28),r.randrange(29)
                line(d,[(x,y),(x+2,y+1),(x+4,y+1)],'#d19b59')
    elif name in ('sand','snow','coastal'):
        for _ in range(16):
            x,y=r.randrange(32),r.randrange(32)
            line(d,[(x,y),(min(31,x+r.randrange(2,5)),y)],mix(base,hi,r.uniform(.2,.5)))
        for _ in range(3):
            x,y=r.randrange(3,29),r.randrange(3,27)
            pol(d,[(x-2,y+1),(x-1,y-2),(x+2,y-1),(x+3,y+1),(x+1,y+2)],mix(base,lo,.75))
            line(d,[(x-1,y-2),(x+2,y-1)],hi)
    elif name=='water':
        for _ in range(13):
            x,y=r.randrange(32),r.randrange(32);w=r.randrange(4,13)
            line(d,[(x,y),(min(31,x+w),y)],mix(base,hi,r.uniform(.25,.70)))
            if r.randrange(3)==0:line(d,[(x,y+1),(min(31,x+w//2),y+1)],lo)
    elif name=='roof':
        for y in range(0,32,8):
            for x in range(-6 if y%16 else 0,32,12):
                c=mix(base,hi,r.uniform(.15,.6));pol(d,[(x+1,y),(x+10,y),(x+11,y+2),(x+11,y+6),(x+1,y+7),(x,y+5)],c)
                line(d,[(x+1,y),(x+10,y)],mix(c,hi,.6));line(d,[(x,y+7),(x+11,y+7)],lo)
                line(d,[(x+1,y+2),(x+1,y+5)],mix(c,hi,.3))
    elif name in ('facade','door'):
        box(d,(0,0,31,4),'#403d3b');box(d,(0,5,31,7),hi);box(d,(0,28,31,31),lo)
        if name=='facade':
            for xx in [2,27]:line(d,[(xx,7),(xx,27)],'#513c35',3)
            line(d,[(3,8),(12,13)],'#5e493c',2);line(d,[(28,8),(20,13)],'#5e493c',2)
            line(d,[(3,26),(11,21)],'#5e493c',2);line(d,[(28,26),(21,21)],'#5e493c',2)
        for x in [0,30]:box(d,(x,6,x+1,28),'#45433e')
        if name=='door':
            pol(d,[(6,31),(6,12),(12,7),(20,7),(25,12),(25,31)],'#2e292d',hi)
            for x in range(8,25,4):line(d,[(x,13),(x,31)],'#655042',2)
            box(d,(20,19,22,21),'#d0ad6b')
        else:
            pol(d,[(10,23),(10,14),(13,10),(19,10),(22,14),(22,23)],'#3d3337',lo)
            box(d,(12,14,20,21),'#b68a5a');line(d,[(12,17),(20,17)],'#51453a',2);line(d,[(16,13),(16,22)],'#51453a',2)
            dot(d,(13,15),'#f2d395');line(d,[(9,24),(23,24)],hi,2)
    elif name=='bridge':
        for x in range(0,32,8):
            box(d,(x,0,x+6,31),mix(base,hi,r.uniform(.1,.5)))
            line(d,[(x,0),(x,31)],lo);line(d,[(x+1,0),(x+1,31)],hi)
            for y in [4,25]:dot(d,(x+4,y),'#343839')
        for y in [1,29]:line(d,[(0,y),(31,y)],lo,2)
    elif name=='fence':
        box(d,(0,0,31,31),'#4a5b42')
        for x in [1,15,29]:
            box(d,(x,4,x+3,28),lo);box(d,(x,4,x+1,24),hi)
        for y in [10,22]:box(d,(0,y,31,y+3),base);line(d,[(0,y),(31,y)],hi)
    return im
terrain=pack('terrain.png',[tile(row,n) for row in range(len(FLOORS)) for n in range(8)],8,32,32)

# Scenery: hand-authored crag silhouettes, layered leaf clusters and trunks.
def prop(row,n):
    r=random.Random(1200+row*101+n*9);im=rgba(96,96);d=ImageDraw.Draw(im)
    # foot at 48,70; ground-contact shadow, never a flat rectangular sticker
    if row!=6:ellipse(d,(20,66,77,79),(12,19,25,115))
    if row in (0,1):
        # Branches and bark are drawn independently of the canopy.
        cx=48+r.randrange(-4,5)
        pol(d,[(cx-9,74),(cx-6,40),(cx-4,18),(cx+4,17),(cx+6,42),(cx+11,73),(cx+2,70),(cx-3,78)],'#765a43','#282933')
        for dx in [-6,-3,0,3,6]:line(d,[(cx+dx,70),(cx+dx//2,40),(cx+dx//2,22)],r.choice(['#9e7a50','#4f433a','#5d4939']),2)
        for dx,dy in [(-18,-14),(17,-20),(-28,-28),(23,-30)]:
            line(d,[(cx,50),(cx+dx//2,43),(cx+dx,48+dy)],'#503c34',4)
        palette=['#172e30','#28423a','#365449','#4e6c50','#728762','#9ba574'] if row==0 else ['#1c3037','#2b4645','#365950','#52746a','#809588','#b6bca1']
        if n in (2,7) and row==0:palette=['#293431','#414b37','#625d3e','#8c8050','#b3a267','#d4bd80']
        # silhouette underpaint with irregular lobes, then small planes of leaf clusters.
        if row==0:
            clusters=[(cx,18,20),(cx-20,29,18),(cx+21,28,20),(cx-9,41,23),(cx+12,46,17)]
        else:
            clusters=[(cx,11,7),(cx,24,13),(cx,37,19),(cx,51,24)]
        for x,y,w in clusters:
            if row==1:
                pol(d,[(x,y-w),(x-w-7,y+w//2),(x-w//2,y+w//2-2),(x-6,y+w//2+4),(x+4,y+w//2),(x+w+7,y+w//2)],palette[0])
            else:ellipse(d,(x-w,y-w//2,x+w,y+w//2+7),palette[0])
        for x,y,w in clusters:
            for dy in range(-w//2,w//2+1,4):
                width=max(3,int(w*(1-abs(dy)/(w+2))))
                if row==1:width=int(w*(dy+w//2+1)/(w+1))+4
                for dx in range(-width,width,5):
                    xx=x+dx+r.randrange(-2,3);yy=y+dy+r.randrange(-2,3)
                    idx=max(1,min(5,3+(1 if yy<y else -1)+(1 if xx<x else 0)+r.randrange(-1,2)))
                    c=palette[idx];w2=r.randrange(3,8)
                    pol(d,[(xx-3,yy),(xx-1,yy-3),(xx+w2-2,yy-2),(xx+w2,yy+1),(xx+2,yy+3)],c)
                    line(d,[(xx-1,yy-3),(xx+w2-2,yy-2)],palette[min(5,idx+1)])
                    if r.randrange(3)==0:dot(d,(xx+1,yy+1),palette[max(0,idx-2)])
        for dx in [-13,8,14]:
            line(d,[(cx+dx,74),(cx+dx//2,70),(cx,65)],'#453f32',2)
    elif row==2:
        palette=['#23362f','#355341','#547452','#7e9162','#afab75']
        for x,y,w in [(33,62,11),(48,57,15),(61,65,13)]:
            ellipse(d,(x-w,y-w//2,x+w,y+w//2),palette[0]);ellipse(d,(x-w+2,y-w//2+1,x+w-2,y+w//2-2),palette[1])
            for _ in range(30):
                xx=x+r.randint(-w+3,w-3);yy=y+r.randint(-w//2+2,w//2-2)
                pol(d,[(xx-2,yy),(xx,yy-2),(xx+3,yy),(xx,yy+2)],r.choice(palette[1:4]))
                if n%3==0 and r.randrange(7)==0:dot(d,(xx,yy-2),'#d5a6a0')
    elif row in (3,5):
        base='#7c8584' if row==3 else '#8d7773'
        for dx,dy,w,h in [(-8,1,22,16),(15,2,12,10),(-19,4,9,7)]:
            x,y=48+dx,70+dy
            pts=[(x-w,y),(x-w+3,y-h+5),(x-5,y-h),(x+w-4,y-h+4),(x+w,y-3),(x+w-4,y+2)]
            pol(d,pts,shade(base,.65),'#202d34')
            pol(d,[pts[1],pts[2],pts[3],(x+3,y-6),(x-w+4,y-4)],shade(base,1.14))
            line(d,[pts[2],(x-4,y-8),(x+3,y-6),pts[3]],shade(base,.83))
            for _ in range(10):
                xx=x+r.randint(-w+4,max(-w+4,w-5));yy=y+r.randint(-h//2,0)
                dot(d,(xx,yy),shade(base,r.choice([.5,.8,1.3])))
    elif row==4:
        colors=['#26434b','#427986','#70c3c5','#b4e1d8']
        if n>=5:colors=['#3a354b','#765b99','#c69adb','#e5d2f4']
        for dx,h,w in [(-14,21,6),(-6,31,7),(7,42,8),(16,24,6),(0,19,5)]:
            x=48+dx;y=72
            pts=[(x-w,y),(x-w,y-h+7),(x,y-h),(x+w,y-h+9),(x+w,y),(x,y+2)]
            pol(d,pts,colors[0],'#1b2935')
            pol(d,[pts[1],pts[2],(x+1,y-2),pts[0]],colors[2])
            pol(d,[pts[2],pts[3],pts[4],(x+1,y-2)],colors[1])
            line(d,[(x,y-h),(x+1,y-4)],colors[3],2);dot(d,(x-2,y-h+5),'#eae7df')
        for x,y in [(35,60),(62,57),(47,46)]:dot(d,(x,y),colors[3])
    elif row==6:
        # No opaque glow in the sprite; Godot lights supply the illumination.
        box(d,(45,43,50,74),'#4e3931','#211e26');box(d,(46,46,47,69),'#a67d4d')
        box(d,(41,42,54,48),'#7f7764','#302f37')
        y=30+(n%3);pol(d,[(39,44),(40,34),(46,40),(49,y),(53,38),(57,34),(56,46),(49,49)],'#b8543e','#5f3033')
        pol(d,[(44,44),(45,37),(49,42),(51,32),(53,42),(50,47)],'#efae5d')
        pol(d,[(47,44),(50,37),(51,44),(49,47)],'#fff0b3')
    return im
def detail(row,n):
    r=random.Random(2930+row*101+n*7);im=rgba(96,96);d=ImageDraw.Draw(im)
    cx=48;foot=70
    if row==7: # street lantern, wrought-iron outline and gold panes
        ellipse(d,(39,66,57,74),(15,20,28,100))
        box(d,(45,30,49,70),'#42414a','#211d29');line(d,[(46,34),(46,68)],'#888a79',2)
        box(d,(40,65,54,70),'#626565','#282b32')
        pol(d,[(38,22),(47,13),(57,22)],'#41464d','#242632')
        box(d,(39,22,56,42),'#2b2c35','#1c2128');box(d,(42,25,53,38),'#c58a4d')
        box(d,(44,26,51,37),'#ecd293');line(d,[(47,25),(47,39)],'#6e4f3d',2)
        dot(d,(45,29),'#fff2b8');box(d,(40,40,55,44),'#72716a','#302d36')
    elif row==8: # wild tufts, blossoms, woodland leaf litter
        for j in range(26):
            x=r.randrange(25,73);y=r.randrange(49,74)
            c=r.choice(['#435d44','#6a8458','#9aa577','#babc8b','#304937'])
            line(d,[(x,y+3),(x+r.randint(-3,3),y-3)],c)
            if j%4==0:
                xx=x;yy=y-4
                col=r.choice(['#d6bb70','#c08e9c','#d9d6ad','#7ca2b1'])
                box(d,(xx-1,yy,xx+1,yy+1),col);dot(d,(xx,yy),'#f0d6a5')
    elif row==9: # stacked barrels and supply crates
        ellipse(d,(25,64,75,76),(17,21,28,110))
        for x,y,ww,hh in [(30,49,19,19),(49,38,20,28)]:
            box(d,(x,y,x+ww,y+hh),'#765a45','#342c31');box(d,(x+2,y+2,x+ww-2,y+hh-1),'#93734f')
            for xx in range(x+4,x+ww,5):line(d,[(xx,y+2),(xx,y+hh-2)],'#5a4739')
            for yy in [y+5,y+hh-6]:box(d,(x,yy,x+ww,yy+2),'#626b68','#35383c')
            ellipse(d,(x,y-4,x+ww,y+4),'#9b805c','#423b36');line(d,[(x+4,y),(x+ww-4,y)],'#6b503d')
    elif row==10: # ancient stone column, carved edges and moss
        ellipse(d,(29,65,67,77),(15,20,28,105))
        box(d,(30,61,67,71),'#4a5359','#202831')
        box(d,(35,17,61,64),'#646b6b','#293139')
        box(d,(37,20,42,62),'#858c83');box(d,(54,20,60,62),'#4b555b')
        for y in range(24,60,10):line(d,[(35,y),(61,y)],'#3b444b',2)
        box(d,(30,13,66,22),'#6d7a7a','#263239');line(d,[(31,13),(65,13)],'#a9b1a2',2)
        for x,y in [(33,59),(39,56),(47,63),(58,54),(58,32)]:
            for j in range(8):dot(d,(x+r.randrange(-2,8),y+r.randrange(-4,7)),r.choice(['#4b674e','#779071','#2f4c41']))
        if n%2==0:
            pol(d,[(35,19),(42,11),(54,13),(62,21)],'#657373','#29343b')
    elif row==11: # bones, skulls and broken tomb fragments
        for x,y in [(35,62),(50,68),(63,59)]:
            line(d,[(x-5,y+3),(x+5,y-4)],'#ada491',3)
            ellipse(d,(x-7,y+1,x-4,y+5),'#d2c7a6','#625e59');ellipse(d,(x+3,y-6,x+7,y-2),'#d2c7a6','#625e59')
        ellipse(d,(42,43,60,57),'#b4ad9b','#48434b');box(d,(47,54,55,62),'#b4ad9b','#49434a')
        box(d,(45,50,49,53),'#343038');box(d,(53,50,57,53),'#343038');dot(d,(51,55),'#4b4444')
    elif row==12: # luminous fungi, distinctive cyan and amber
        colors=['#70b8ad','#b8c6e2','#d5b66f']
        for x,y,w,h in [(35,64,9,13),(49,61,13,20),(62,65,8,12)]:
            line(d,[(x,y),(x,y-h)],'#9ca49b',3)
            c=colors[n%3];pol(d,[(x-w,y-h),(x-w+2,y-h-6),(x,y-h-10),(x+w-2,y-h-5),(x+w,y-h)],shade(c,.70),'#2b3b48')
            line(d,[(x-w+3,y-h-5),(x,y-h-8),(x+w-3,y-h-5)],c,2);dot(d,(x-2,y-h-5),'#dbead8')
    elif row==13: # library carved bookcase
        box(d,(23,21,74,71),'#57463d','#24252d');box(d,(26,24,71,67),'#302e36')
        for y in (40,59):
            for x in range(29,67,5):
                top=y-r.randrange(11,19)
                c=r.choice(['#a47b57','#946c79','#687b83','#798564','#a39a69'])
                box(d,(x,top,x+3,y-1),c);line(d,[(x,top+2),(x+3,top+2)],'#c0a777')
            box(d,(26,y,71,y+3),'#8c6d4b','#4e4039')
        line(d,[(24,22),(72,22)],'#ad8b60',2)
    elif row==14: # moss vines against cold masonry
        for x in (29,39,56,63):
            y=19+r.randrange(10);points=[(x,y)]
            while y<70:
                x=max(18,min(77,x+r.randint(-4,4)));y+=r.randint(4,7);points.append((x,y))
            line(d,points,'#304c43',3)
            for a,b in points[1:]:
                pol(d,[(a,b),(a-7,b-3),(a-4,b+4),(a,b+3)],'#557a5f')
                pol(d,[(a,b),(a+7,b-2),(a+4,b+5),(a,b+3)],'#759379')
    return im
scenery=pack('scenery.png',[(prop(row,n) if row<7 else detail(row,n)) for row in range(15) for n in range(10)],10,96,96)

# Three body archetypes, four directions and three walk poses. Palette channels
# keep player hair/skin/tunic customization (pure red, green, blue ramps).
def avatar(cls,direction,phase):
    im=rgba(48,56);d=ImageDraw.Draw(im);outline='#252331';leather='#694d40';steel='#7e9197'
    def h(v):return (v,0,0)
    def sk(v):return (0,v,0)
    def t(v):return (0,0,v)
    front=direction==0;back=direction==1;side=direction in (2,3);a=phase%3-1
    cx=24; shift=1 if phase else 0
    # boots/legs with alternating stride and dark rim
    for dx,k in [(-6,1),(5,-1)]:
        y=47+(a*k*2 if phase else 0);pol(d,[(cx+dx-4,35),(cx+dx+4,35),(cx+dx+3,y),(cx+dx+5,y+4),(cx+dx-5,y+4)],'#3e433f',outline)
        line(d,[(cx+dx-2,37),(cx+dx-2,y-1)],'#70746c',2);box(d,(cx+dx-4,y,cx+dx+4,y+3),'#433332');line(d,[(cx+dx-4,y+1),(cx+dx+3,y+1)],'#785842')
    # fabric cape behind body, distinguish scout and mystic
    if cls>0:
        pol(d,[(15,20),(32,20),(39,45 if cls==2 else 40),(28,49),(16,46),(10,42)],t(91),outline)
        line(d,[(16,23),(14,43),(21,47)],t(131),2);line(d,[(30,23),(34,43)],t(115),2)
    # torso
    pol(d,[(16,18+shift),(30,18+shift),(35,25),(31,40),(17,40),(12,27)],t(165),outline)
    pol(d,[(16,20),(23,19),(23,36),(17,36),(14,25)],t(211))
    pol(d,[(24,20),(31,21),(33,26),(29,36),(24,38)],t(120))
    # armor plating and buckles
    if cls==0:
        for x,y in [(10,20),(29,20)]:
            pol(d,[(x,y+2),(x+3,y),(x+9,y+1),(x+11,y+6),(x+8,y+10),(x+1,y+7)],steel,outline)
            line(d,[(x+2,y+2),(x+8,y+2),(x+10,y+5)],'#c2c6b3',2);line(d,[(x+2,y+7),(x+8,y+8)],'#45565d',2)
        for y in [23,27,31]:
            line(d,[(19,y),(24,y+1),(28,y)],'#92a4a1',2)
    elif cls==1:
        line(d,[(16,20),(29,35)],'#b4a478',3);line(d,[(17,20),(30,35)],'#674a38')
        box(d,(16,26,19,29),'#aba07b')
    else:
        line(d,[(19,20),(19,35),(25,39),(28,35),(28,20)],'#c6b479',2);dot(d,(24,27),'#d0dbd0')
    box(d,(15,35,32,39),leather,outline);box(d,(22,35,26,39),'#c3a46a');box(d,(23,36,25,38),'#3b3532')
    # Arms, sleeves and gauntlets.
    for x in [9,31]:
        y=22+shift;pol(d,[(x,y),(x+6,y),(x+7,y+13),(x+4,y+16),(x,y+13),(x-1,y+4)],t(134),outline)
        line(d,[(x+1,y+2),(x+1,y+10)],t(205),2);box(d,(x,y+10,x+6,y+13),'#626e6e',outline)
        box(d,(x+1,y+14,x+5,y+17),sk(163),outline)
    # head contour
    if side:
        pol(d,[(17,5),(30,5),(34,10),(35,16),(31,19),(19,19),(14,15),(14,9)],sk(156),outline)
        pol(d,[(16,5),(30,5),(33,8),(30,12),(25,11),(24,16),(17,17),(14,13),(14,7)],h(169),outline)
        line(d,[(16,7),(22,5),(29,6)],h(229),2)
        dot(d,(31,13),'#252331');dot(d,(32,13),'#e1d9bd');line(d,[(28,16),(32,16)],sk(100))
    elif back:
        pol(d,[(16,5),(30,5),(34,9),(33,17),(29,20),(18,20),(14,16),(14,9)],h(158),outline)
        for x in [18,21,25,28]:line(d,[(x,7),(x+1,15),(x+1,18)],h(221 if x<24 else 106),2)
        line(d,[(18,20),(29,20)],sk(124),2)
    else:
        pol(d,[(17,5),(30,5),(34,10),(33,17),(29,21),(19,21),(14,16),(14,10)],sk(183),outline)
        pol(d,[(17,6),(29,6),(32,9),(30,12),(26,10),(22,12),(19,10),(16,15),(14,12),(14,8)],h(157),outline)
        line(d,[(17,7),(21,5),(29,6)],h(229),2)
        box(d,(19,13,21,14),'#29252d');box(d,(27,13,29,14),'#29252d');dot(d,(20,13),'#f9e2bc');dot(d,(28,13),'#f9e2bc')
        line(d,[(24,13),(25,16),(23,16)],sk(123));line(d,[(21,18),(27,18)],sk(97))
    if cls==2:
        # restrained hood rim instead of a generic wizard silhouette
        pol(d,[(12,9),(17,3),(23,1),(30,4),(36,10),(35,15),(32,13),(29,7),(19,7),(15,14)],t(115),outline)
        line(d,[(15,9),(19,4),(24,3),(30,6),(33,11)],t(214),2)
    if direction==2:im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    return im
heroes=pack('heroes.png',[avatar(c,d,p) for c in range(3) for d in range(4) for p in range(3)],12,48,56)

# Creature portraits are based on original species; shape varies by family,
# then individual palettes, anatomy, horns, armor, eye color, surface markings.
families={
 'mushling':'mushroom','rat':'rat','sentinel':'golem','warden':'knight','wolf':'wolf','thorn':'plant','treant':'treant',
 'revenant':'skeleton','runeguard':'knight','colossus':'golem','shade':'ghost','eclipse_guard':'knight','eclipse_lord':'mage',
 'bog':'toad','spider':'spider','marsh_hydra':'hydra','scorpion':'scorpion','raider':'knight','sand_wyrm':'serpent',
 'crystal_crawler':'crab','deep_knight':'knight','magma_colossus':'golem','sea_serpent':'serpent','pirate':'knight',
 'leviathan':'dragon','frost_wolf':'wolf','ice_golem':'golem','frost_drake':'dragon','void_reaver':'knight','eclipse_mage':'mage',
 'night_dragon':'dragon','abyss_guard':'knight','void_beast':'wolf','beast_king':'dragon','winter_titan':'golem',
 'echo_sprite':'ghost','echo_guard':'golem','echo_keeper':'mage','ember_lizard':'lizard','ember_golem':'golem','ember_empress':'dragon',
 'amber_beetle':'beetle','root_lurker':'plant','root_keeper':'serpent','archive_wisp':'ghost','star_sentry':'golem','tide_crawler':'crab',
 'bone_sentinel':'skeleton','sepulcher_lord':'mage','glacial_spider':'spider','glacial_colossus':'golem','relic_guard':'knight','veil_serpent':'serpent'
}
palette={'mushling':'#c57873','rat':'#a18371','sentinel':'#8eaaa8','warden':'#936eaf','wolf':'#82988e','thorn':'#769d62',
 'treant':'#78975b','revenant':'#cfbea0','runeguard':'#9da8c9','colossus':'#b6a58a','shade':'#9486b5','eclipse_guard':'#a9a1c9','eclipse_lord':'#a67db7'}
def creature(id,spec,index,frame):
    fam=families[id];boss=spec.get('boss',id in ['warden','treant','colossus','eclipse_lord'])
    r=random.Random(1700+index*13);base=palette.get(id,spec.get('tint','#9aacaa'));dark=shade(base,.32);mid=shade(base,.66);light=shade(base,1.06);glow=mix(base,'#fff4cb',.57);edge='#20222e'
    im=rgba(96,96);d=ImageDraw.Draw(im);cy=69+(1 if frame%2 else 0);cx=48
    # Draw canonical creature into a slightly smaller coordinate system, then
    # crop/re-anchor at the same feet; bosses occupy more visual space.
    def shape(pts,col,outline=edge):pol(d,pts,col,outline)
    def limb(pts,col,width):line(d,pts,edge,width+3);line(d,pts,col,width);line(d,[(x-1,y-1) for x,y in pts],light,1)
    def eye(x,y):box(d,(x-2,y-1,x+2,y+2),edge);box(d,(x-1,y,x+1,y+1),glow)
    if fam=='mushroom':
        shape([(38,72),(36,52),(43,45),(54,45),(61,56),(58,72)],'#bea88c')
        box(d,(43,58,45,67),'#6c6152');box(d,(52,57,54,67),'#6c6152')
        shape([(22,48),(27,36),(38,25),(52,23),(65,29),(75,40),(76,50),(64,55),(40,54)],base)
        shape([(28,43),(37,31),(50,28),(64,34),(69,42),(54,41),(42,45)],light,None)
        for x,y in [(42,33),(59,37),(32,43),(66,48),(49,46)]:ellipse(d,(x-3,y-2,x+3,y+2),glow,dark)
        line(d,[(29,50),(41,53),(63,53),(72,49)],dark,2);eye(44,60);eye(53,60)
    elif fam in ('rat','wolf','toad','lizard','plant'):
        tail=[(34,67),(21,68),(12,61),(15,51)] if fam in ('rat','lizard') else [(31,53),(18,44),(12,43),(19,53)]
        limb(tail,mid,4 if fam=='rat' else 7)
        for x,y in [(29,65),(42,65),(59,64),(69,63)]:
            step=(frame%2)*3 if x%2 else -(frame%2)*2
            shape([(x-5,y-9),(x+5,y-8),(x+3,y+step+7),(x+8,y+step+10),(x-5,y+step+9)],dark)
            line(d,[(x-2,y-6),(x-1,y+step+5)],mid,2)
        body=[(24,53),(30,42),(46,38),(60,43),(70,51),(65,66),(42,70),(26,64)]
        shape(body,mid);shape([(28,50),(37,43),(48,42),(59,46),(63,52),(44,49)],base,None)
        if fam=='toad':
            shape([(45,65),(41,47),(49,32),(66,32),(77,47),(76,66),(60,72)],base);eye(54,39);eye(69,39)
            line(d,[(51,59),(72,58)],dark,3)
        else:
            shape([(56,44),(61,34),(67,40),(73,32),(76,43),(84,49),(83,58),(69,61),(58,53)],base)
            shape([(69,51),(80,49),(85,54),(83,59),(71,61)],light)
            box(d,(82,53,85,55),edge);eye(70,46)
            if fam=='wolf':pol(d,[(61,43),(63,36),(67,41)],dark);pol(d,[(73,40),(74,35),(76,43)],dark)
            if fam=='rat':ellipse(d,(57,33,68,45),mid,edge);ellipse(d,(61,36,67,43),light)
            if fam=='lizard': 
                for x in range(31,61,6):pol(d,[(x-3,42),(x,34),(x+4,43)],light,edge)
            if fam=='plant':
                for x,y in [(31,40),(42,36),(54,39),(65,34)]:
                    pol(d,[(x-5,y+7),(x-2,y-12),(x+8,y-4),(x+5,y+4)],base,edge);line(d,[(x-2,y-8),(x+2,y+2)],glow)
        for _ in range(25):
            x,y=r.randrange(29,62),r.randrange(45,65)
            line(d,[(x,y),(x+2,y+1)],r.choice([dark,base,light]))
    elif fam in ('spider','scorpion','crab','beetle'):
        for side in [-1,1]:
            for j in range(4 if fam=='spider' else 3):
                pos=40+j*8;leg=[(48+side*9,pos),(48+side*(18+j%2*4),pos-9),(48+side*(28+j%2*3),pos+4+(frame%2)*2)]
                limb(leg,mid,4 if fam=='spider' else 6)
        shape([(32,35),(40,26),(56,26),(65,37),(65,53),(56,64),(36,62),(30,48)],mid)
        shape([(34,36),(41,29),(55,29),(60,38),(54,49),(39,49)],base,None)
        for x in range(38,60,6):line(d,[(x,36),(x-2,47)],light,2)
        shape([(36,54),(42,48),(55,49),(62,58),(59,68),(38,68),(33,62)],base)
        for x in [40,46,52,58]:eye(x,58+(x%3))
        if fam=='scorpion':
            limb([(48,30),(49,19),(59,12),(69,17),(65,28)],base,8);shape([(61,23),(71,23),(65,34)],glow)
        if fam in ('scorpion','crab'):
            for side in [-1,1]:
                x=48+side*24;shape([(x,54),(x+side*11,57),(x+side*12,69),(x+side*5,75),(x-3*side,70),(x+2*side,64),(x-5*side,60)],base)
        if fam=='beetle':
            line(d,[(48,27),(48,53)],edge,3);line(d,[(46,29),(46,51)],glow,1)
        if 'crystal' in id or 'glacial' in id:
            for x,y in [(38,36),(49,27),(59,39)]:shape([(x-4,y+7),(x-2,y-6),(x+2,y-9),(x+5,y+7)],light);line(d,[(x+2,y-8),(x+2,y+6)],glow)
    elif fam in ('serpent','dragon','hydra'):
        # Rounded, segmented body and individually defined ridge scales.
        pts=[(19,63),(24,71),(39,72),(49,65),(46,53),(34,49),(24,54),(27,63),(42,64),(58,53),(64,37)]
        limb(pts,mid,11 if fam=='serpent' else 13)
        for x,y in pts[1:-1]:line(d,[(x-5,y-4),(x-1,y-6),(x+2,y-3)],base,2)
        if fam in ('dragon','hydra'):
            for side in [-1,1]:
                if side==-1:
                    wing=[(53,49),(40,30),(7,16),(22,40),(18,48),(35,45),(30,58)]
                else:wing=[(57,48),(73,27),(89,15),(83,40),(90,45),(73,43),(76,56)]
                shape(wing,dark);shape([wing[0],wing[1],wing[2],wing[3],wing[5]],mid,None)
                for i in [2,3,5]:line(d,[wing[0],wing[i]],base,2)
            for x,y in [(42,62),(62,59)]:shape([(x-5,y-10),(x+4,y-8),(x+6,y+4),(x+12,y+8),(x-4,y+8)],mid)
        heads=[(65,35)] if fam!='hydra' else [(48,32),(67,26),(79,40)]
        for hidx,(x,y) in enumerate(heads):
            if hidx>0 or fam=='hydra':limb([(52,58),(x-4,y+13),(x,y)],base,8)
            shape([(x-12,y-4),(x-7,y-13),(x-2,y-6),(x+6,y-14),(x+8,y-5),(x+13,y+1),(x+16,y+8),(x+5,y+13),(x-9,y+8)],base)
            shape([(x+2,y+3),(x+13,y+3),(x+15,y+8),(x+6,y+12),(x-1,y+8)],light,None)
            line(d,[(x+1,y+8),(x+12,y+8)],dark,2);eye(x+2,y)
            for tx in [x+5,x+10]:pol(d,[(tx,y+8),(tx+2,y+8),(tx+1,y+11)],'#e8dfc2')
        for x,y in [(35,70),(44,67),(47,57),(38,50),(30,50)]:pol(d,[(x-3,y),(x,y-6),(x+3,y)],light)
    elif fam=='ghost':
        shape([(27,68),(31,51),(26,40),(31,28),(40,20),(53,18),(63,26),(69,40),(64,55),(73,66),(60,63),(56,76),(46,66),(36,77),(35,67)],dark)
        shape([(33,53),(31,39),(38,23),(52,21),(61,29),(64,42),(55,58),(61,65),(47,61),(41,70)],mid,None)
        shape([(37,32),(44,27),(53,29),(57,39),(52,46),(42,45)],light)
        eye(43,38);eye(52,38);line(d,[(44,43),(50,43)],edge,2)
        for i in range(6):dot(d,(r.randrange(17,78),r.randrange(37,76)),glow)
    else:
        # Humanoid bodies: heavy stone golems, wooden guardians, skeletons,
        # swordsmen and cloaked spellcasters have unique material details.
        wood=fam=='treant';mage=fam=='mage';bones=fam=='skeleton';stone=fam=='golem'
        for side in [-1,1]:
            x=cx+side*12;y=70+(frame%2*2*side)
            shape([(x-8,y-19),(x+8,y-19),(x+8,y-2),(x+11,y+6),(x-10,y+7)],dark if not bones else mid)
            shape([(x-6,y-18),(x-1,y-18),(x,y-2),(x-6,y+1)],mid,None)
            line(d,[(x-7,y+2),(x+7,y+2)],light,2)
        if mage or fam=='knight':
            shape([(34,37),(61,36),(76,70),(63,77),(35,76),(20,70)],dark)
            line(d,[(35,43),(28,68),(36,73)],mid,3);line(d,[(61,43),(66,71)],mid,3)
        shape([(31,33),(41,30),(57,30),(67,37),(61,61),(35,61)],base)
        if stone:
            for x,y,ww,hh in [(32,34,13,14),(48,32,14,12),(35,49,12,9),(50,47,12,12)]:
                shape([(x,y),(x+ww-3,y),(x+ww,y+4),(x+ww-2,y+hh),(x+1,y+hh),(x-2,y+3)],mid)
                line(d,[(x,y),(x+ww-3,y),(x+ww,y+4)],light,2)
            shape([(41,42),(48,37),(55,42),(52,50),(44,50)],glow,dark)
        elif bones:
            box(d,(45,32,50,58),light,edge)
            for y in range(36,56,5):
                line(d,[(35,y),(39,y+3),(47,y+2),(57,y),(61,y-2)],edge,4)
                line(d,[(35,y),(39,y+3),(47,y+2),(57,y),(61,y-2)],light,2)
        elif wood:
            for x in range(33,62,5):line(d,[(x,34),(x+3,49),(x-2,61)],mid,3);line(d,[(x+1,35),(x+1,44)],light)
        else:
            for y in [38,44,50]:
                line(d,[(36,y),(47,y+4),(60,y)],dark,3);line(d,[(36,y-1),(47,y+2),(60,y-1)],light)
            shape([(44,37),(49,34),(54,37),(49,42)],glow)
        for side in [-1,1]:
            x=cx+side*23;y=38
            shape([(x-9,y-5),(x+6,y-6),(x+10,y+5),(x+8,y+17),(x+3,y+23),(x-7,y+22),(x-10,y+11)],mid)
            shape([(x-7,y-3),(x+4,y-4),(x+8,y+2),(x+1,y+7),(x-8,y+5)],base)
            line(d,[(x-7,y-3),(x+4,y-4)],light,2);box(d,(x-5,y+16,x+5,y+19),light)
        if mage:
            shape([(34,30),(35,16),(47,7),(62,17),(64,31),(53,38),(41,37)],mid)
            shape([(39,24),(44,20),(53,20),(59,25),(56,34),(42,34)],edge);eye(44,27);eye(53,27)
            line(d,[(35,22),(41,13),(48,9),(58,18)],light,2)
            limb([(75,67),(75,23)],'#796047',4);shape([(69,17),(75,9),(82,17),(79,24),(72,24)],glow)
        else:
            shape([(33,26),(37,13),(58,13),(64,24),(60,36),(37,36)],mid)
            shape([(37,14),(57,14),(61,21),(56,24),(38,22)],light,None)
            box(d,(37,24,60,31),dark,edge);eye(42,26);eye(54,26);line(d,[(40,34),(57,34)],light)
            if bones:box(d,(41,31,55,38),light,edge);[line(d,[(x,33),(x,37)],dark) for x in [45,49,53]]
            if boss or wood:
                for side in [-1,1]:
                    x=cx+side*11;shape([(x-6,16),(x+side*4,6),(x+side*10,4),(x+side*8,22)],light)
            if wood:
                for x,y in [(29,31),(63,27),(26,43),(73,41)]:
                    shape([(x-5,y+7),(x,y-5),(x+6,y+5),(x,y+11)],base);line(d,[(x,y-4),(x,y+9)],glow)
            elif fam=='knight' or bones:
                limb([(76,67),(83,37)],'#b8c5c3',5);line(d,[(75,52),(86,55)],'#d0b17f',4)
        # chips and individual patina
        for j in range(18):
            x,y=r.randrange(35,60),r.randrange(38,58);dot(d,(x,y),r.choice([light,mid,dark]))
    # controlled pixel scaling: no filtered edges or cropping of the feet
    bounds=im.getbbox()
    cropped=im.crop(bounds)
    maxw,maxh=(83,73) if boss else (63,55)
    if fam in ('rat','mushroom','beetle'):maxw,maxh=46,42
    factor=min(maxw/cropped.width,maxh/cropped.height)
    cropped=cropped.resize((max(1,round(cropped.width*factor)),max(1,round(cropped.height*factor))),Image.Resampling.NEAREST)
    output=rgba(96,96);output.paste(cropped,((96-cropped.width)//2,70-cropped.height))
    return output
monsters=pack('monsters.png',[creature(k,v,j,f) for j,(k,v) in enumerate(C.items()) for f in range(4)],8,96,96)
# The art lookup is generated from canonical enemy IDs. Stable IDs not row order.

# Inventory icon atlas. Crisp silhouettes: every weapon family and tool is
# recognizable without reading the label. Used also for equipped world weapons.
ICON_KEYS=['sword','bow','staff','dagger','axe','spear','crossbow','greatsword','shield','armor','head','legs','boots','ring','accessory','health','mana','torch','rope','shovel','key','ore','herb','wood','fish','material','quest','rune_fire','rune_ice','rune_lightning','rune_poison','rune_light','rune_shadow','rune_ward','antidote']
def icon(id):
    im=rgba(48,48);d=ImageDraw.Draw(im);gold='#bc9b61';lo='#30313a';steel='#9bafb3';hi='#e0e0c8';wood='#8d6245';dark='#523e36'
    def blade(a,b,w=5):
        line(d,[a,b],lo,w+3);line(d,[a,b],steel,w);line(d,[(a[0]-1,a[1]-1),(b[0]-1,b[1]-1)],hi,1)
    if id in ['sword','dagger','greatsword','spear']:
        a,b=(11,37),(36,9)
        if id=='dagger':b=(29,17)
        elif id=='greatsword':a,b=(9,40),(39,7)
        elif id=='spear':a,b=(8,40),(40,8)
        line(d,[a,(22,25)],dark,5);blade((19,29) if id!='spear' else (33,15),b,7 if id=='greatsword' else 5)
        line(d,[(13,24),(26,37)],lo,5);line(d,[(13,24),(26,37)],gold,3);ellipse(d,(7,35,14,42),gold,lo)
    elif id in ('bow','crossbow'):
        pts=[(12,7),(27,10),(36,21),(36,30),(26,39),(12,41)]
        line(d,pts,lo,7);line(d,pts,wood,4);line(d,[(12,7),(12,41)],hi)
        line(d,[(12,24),(40,24)],steel,2);pol(d,[(40,24),(34,21),(34,27)],hi)
        if id=='crossbow':line(d,[(13,38),(32,10)],dark,7);line(d,[(15,36),(34,11)],wood,3)
    elif id=='staff':
        line(d,[(10,41),(31,12)],lo,7);line(d,[(10,41),(31,12)],wood,4);line(d,[(11,39),(32,11)],gold)
        shape=[(25,13),(28,5),(37,4),(42,12),(36,21),(28,21)];pol(d,shape,'#527a94',lo);line(d,shape[:4],'#baf0eb',2);pol(d,[(31,8),(37,7),(38,13),(33,17)],'#97d9d7')
    elif id=='axe':
        line(d,[(11,40),(33,10)],lo,7);line(d,[(11,40),(33,10)],wood,4)
        pol(d,[(25,8),(35,7),(42,14),(36,24),(24,22),(20,15)],steel,lo);line(d,[(25,8),(35,7),(42,14)],hi,2)
    elif id=='shield':
        pol(d,[(9,7),(39,7),(40,23),(34,33),(24,43),(14,33),(8,23)],steel,lo)
        pol(d,[(13,11),(35,11),(35,24),(24,38),(13,24)],'#596f75',gold);line(d,[(24,12),(24,36)],gold,3);line(d,[(14,21),(34,21)],gold,3)
    elif id=='armor':
        pol(d,[(14,6),(20,10),(28,10),(34,6),(43,15),(35,25),(32,43),(16,43),(13,25),(5,15)],steel,lo)
        for y in range(16,39,6):line(d,[(15,y),(24,y+3),(33,y)],'#4c626a',3);line(d,[(16,y-1),(24,y+1),(32,y-1)],hi)
    elif id=='head':
        pol(d,[(9,20),(12,8),(24,4),(36,8),(40,22),(36,37),(29,42),(29,25),(19,25),(19,42),(11,34)],steel,lo)
        line(d,[(13,10),(24,6),(35,10)],hi,3);box(d,(15,21,34,24),lo);line(d,[(24,7),(24,19)],gold,2)
    elif id=='legs':
        pol(d,[(12,5),(36,5),(36,24),(33,43),(25,43),(24,22),(23,43),(14,43),(12,23)],steel,lo)
        for x in [14,26]:line(d,[(x,10),(x,37)],hi,2);line(d,[(x,25),(x+7,25)],gold,2)
    elif id=='boots':
        for x in [7,25]:
            pol(d,[(x,6),(x+12,6),(x+11,30),(x+17,36),(x+17,42),(x,42)],wood,lo)
            line(d,[(x+2,10),(x+10,10)],gold,3);line(d,[(x+1,40),(x+16,40)],steel,2)
    elif id in ['ring','accessory']:
        ellipse(d,(11,15,37,43),gold,lo);ellipse(d,(16,20,32,38),(0,0,0,0),lo)
        pol(d,[(16,13),(24,5),(32,13),(24,22)],'#81c4bc',lo);line(d,[(24,5),(16,13),(24,22)],hi,2)
    elif id in ['health','mana']:
        color='#bd566a' if id=='health' else '#5b93bd'
        box(d,(19,5,29,13),wood,lo);box(d,(17,12,31,16),steel,lo)
        pol(d,[(18,16),(30,16),(31,22),(39,31),(36,42),(12,42),(9,31),(17,22)],'#56727a',lo)
        pol(d,[(13,30),(18,24),(30,24),(35,30),(33,39),(15,39)],color);line(d,[(14,29),(18,23),(18,17)],hi,2);dot(d,(16,32),'#f5e2c7')
    elif id.startswith('rune_'):
        element=id.removeprefix('rune_')
        hues={'fire':'#f39a65','ice':'#a4deec','lightning':'#f2d176','poison':'#91cd7d','light':'#f6e7b1','shadow':'#c8a0f1','ward':'#88c9b3'}
        color=hues[element]
        pol(d,[(7,16),(13,7),(29,5),(40,14),(43,28),(36,40),(19,44),(8,34)],'#5a6670','#252b37')
        pol(d,[(12,16),(16,10),(29,8),(36,14),(39,28),(32,38),(19,40),(12,32)],'#353c4a','#82919a')
        line(d,[(12,16),(16,10),(29,8)],'#9eb4b6',2)
        if element=='fire':
            pol(d,[(21,34),(15,26),(20,16),(23,24),(30,12),(33,26),(28,34)],color)
            pol(d,[(23,32),(22,25),(27,20),(29,29)],'#ffe5a5')
        elif element=='ice':
            for a in [0,math.pi/3,2*math.pi/3]:
                dx,dy=math.cos(a)*11,math.sin(a)*11;line(d,[(24-dx,24-dy),(24+dx,24+dy)],color,3)
            for a in range(6):
                theta=a*math.pi/3; x=24+math.cos(theta)*8;y=24+math.sin(theta)*8
                dot(d,(round(x),round(y)),'#e1f4f7')
        elif element=='lightning':
            pol(d,[(27,11),(14,27),(23,27),(20,39),(35,20),(25,20)],color)
        elif element=='poison':
            for x,y in [(17,17),(31,20),(22,31)]:ellipse(d,(x-5,y-5,x+5,y+5),color,'#334c40');dot(d,(x-2,y-2),'#daefaf')
        elif element=='light':
            ellipse(d,(19,19,29,29),color)
            for a in range(8):
                theta=a*math.pi/4;line(d,[(24+math.cos(theta)*8,24+math.sin(theta)*8),(24+math.cos(theta)*13,24+math.sin(theta)*13)],color,2)
        elif element=='shadow':
            ellipse(d,(13,13,36,36),color);ellipse(d,(20,10,38,30),'#353c4a')
            dot(d,(20,17),'#e7d0f9')
        else:
            pol(d,[(15,13),(33,13),(33,26),(24,37),(15,26)],color,'#344b4e');pol(d,[(19,17),(29,17),(29,25),(24,31),(19,25)],'#4e7f7b')
    elif id=='antidote':
        box(d,(19,5,29,13),wood,lo);box(d,(17,12,31,16),steel,lo)
        pol(d,[(18,16),(30,16),(31,22),(39,31),(36,42),(12,42),(9,31),(17,22)],'#56727a',lo)
        pol(d,[(13,30),(18,24),(30,24),(35,30),(33,39),(15,39)],'#7ab073')
        line(d,[(14,29),(18,23),(18,17)],hi,2);line(d,[(19,30),(29,30)],'#e4eac6',2);line(d,[(24,25),(24,35)],'#e4eac6',2)
    elif id=='torch':
        line(d,[(13,42),(25,18)],lo,9);line(d,[(13,42),(25,18)],wood,6);line(d,[(14,40),(24,19)],gold,2)
        pol(d,[(16,21),(18,9),(24,12),(29,3),(33,11),(37,17),(31,27),(20,28)],'#d58146',lo);pol(d,[(21,22),(24,14),(29,11),(32,21),(27,25)],'#fff1ae')
    elif id=='rope':
        for xy in [(7,13,39,37),(10,8,36,30),(11,18,40,41)]:
            d.ellipse(xy,outline=lo,width=6);d.ellipse(xy,outline=gold,width=3)
        line(d,[(33,20),(42,13),(40,7)],wood,5)
    elif id=='shovel':
        line(d,[(10,9),(31,30)],lo,7);line(d,[(10,9),(31,30)],wood,4)
        pol(d,[(28,24),(38,24),(44,34),(36,43),(24,35),(24,29)],steel,lo);line(d,[(28,25),(38,26),(42,34)],hi,2)
    elif id=='key':
        ellipse(d,(7,6,25,24),gold,lo);ellipse(d,(12,11,20,19),(0,0,0,0),lo);line(d,[(22,21),(39,38)],lo,7);line(d,[(22,21),(39,38)],gold,4);line(d,[(32,31),(37,27)],gold,4);line(d,[(37,36),(42,32)],gold,4)
    elif id=='ore':
        for x,y in [(10,26),(23,12),(32,27)]:pol(d,[(x-5,y+7),(x-4,y-4),(x+3,y-8),(x+9,y-1),(x+7,y+8)],steel,lo);line(d,[(x-4,y-4),(x+3,y-8),(x+7,y-1)],hi,2)
    elif id=='herb':
        for x,y in [(12,14),(22,6),(34,15)]:
            line(d,[(24,42),(x,y)],'#507e56',3);pol(d,[(x,y+10),(x-7,y+3),(x,y-6),(x+8,y+3)],'#8eb171',lo)
    elif id=='wood':
        for x,y in [(13,26),(22,17),(32,29)]:
            pol(d,[(x-7,y-10),(x+6,y-10),(x+9,y+10),(x-5,y+10)],wood,lo);line(d,[(x-3,y-8),(x,y+7)],gold,2);ellipse(d,(x-5,y+4,x+9,y+13),gold,lo)
    elif id=='fish':
        pol(d,[(8,24),(15,12),(32,14),(38,24),(32,34),(15,36)],steel,lo);pol(d,[(34,24),(43,12),(43,36)],'#63868c',lo);box(d,(12,22,15,25),lo)
    else:
        pol(d,[(10,10),(34,7),(40,21),(30,39),(10,38),(6,24)],'#877862',lo);line(d,[(12,13),(31,12),(36,20)],gold,3);line(d,[(14,25),(29,25)],hi,2)
    return im
icons=pack('items.png',[icon(k) for k in ICON_KEYS],9,48,48)
if __name__=='__main__':
    print('Created original art:',len(FLOORS)*8,'terrain tiles,',len(C),'creatures,',len(ICON_KEYS),'item icons and 36 avatar frames.')
