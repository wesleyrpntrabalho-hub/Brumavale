"""Original Brumavale title illustration. Deterministic, native pixel art."""
from PIL import Image, ImageDraw
from pathlib import Path
import random, math
R=random.Random(1412)
W,H=480,270
im=Image.new("RGB",(W,H)); d=ImageDraw.Draw(im)
def mix(a,b,t):return tuple(round(x+(y-x)*t) for x,y in zip(a,b))
def poly(p,c):d.polygon(p,fill=c)
def line(p,c,w=1):d.line(p,fill=c,width=w)
def rect(b,c):d.rectangle(b,fill=c)
for y in range(H):
    d.line((0,y,W,y),mix((14,22,37),(87,105,108),min(1,y/200)))
# Moon halo with pixel-stepped, subtle radial layers
cx,cy=340,54
for r,c in [(58,(26,38,51)),(46,(36,49,62)),(37,(51,65,73)),(29,(77,91,93)),(23,(186,193,159)),(21,(228,219,171))]:
    d.ellipse((cx-r,cy-r,cx+r,cy+r),fill=c)
for x,y,r in [(330,43,6),(347,58,4),(338,63,3),(350,45,2),(322,57,2)]:
    d.ellipse((x-r,y-r,x+r,y+r),fill=(194,194,153))
for _ in range(80):
    x,y=R.randrange(W),R.randrange(108)
    if (x-cx)**2+(y-cy)**2>60**2:d.point((x,y),fill=R.choice([(87,99,112),(111,127,129),(154,157,137)]))
# Mist bands, distant mountain silhouettes
for k,(base,col) in enumerate([(133,(40,56,70)),(151,(37,50,59)),(171,(29,43,49))]):
    peaks=[(0,base)]
    for x in range(0,W+19,19):
        peaks.append((x,base-R.randrange(3,41)))
    poly(peaks+[(W,H),(0,H)],col)
    for a,b in zip(peaks,peaks[1:]):
        if a[1]<b[1]:poly([a,b,(b[0]+8,base+12)],mix(col,(100,113,110),.18))
# Valdren on the distant ridge, original ruined towers
stone=(39,49,53); shadow=(20,30,37); light=(85,99,98)
def tower(x,y,w,h,spire=True):
    rect((x,y,x+w,y+h),shadow)
    rect((x+2,y+2,x+w-4,y+h),stone)
    line([(x+2,y+2),(x+2,y+h)],light)
    for yy in range(y+5,y+h,7):
        line([(x+3,yy),(x+w-5,yy)],(47,58,61))
        if yy+3<y+h and w>=11:line([(x+7,yy),(x+7,yy+3)],shadow)
    for yy in range(y+10,y+h-3,17):
        poly([(x+w//2-2,yy+5),(x+w//2-2,yy),(x+w//2,yy-3),(x+w//2+2,yy),(x+w//2+2,yy+5)],(13,23,32))
    if spire:
        poly([(x-3,y+1),(x+w//2,y-23),(x+w+3,y+1)],(15,27,36))
        line([(x-3,y+1),(x+w//2,y-23)],(91,106,108))
        line([(x+w//2,y-30),(x+w//2,y-21)],(118,130,123))
    else:
        for xx in range(x,x+w,6):rect((xx,y-3,xx+3,y+2),shadow)
for args in [(281,112,21,49,False),(301,98,18,63,True),(323,87,30,75,False),(355,105,22,61,True),(377,122,25,42,False),(335,73,11,18,True)]:tower(*args)
rect((278,156,405,164),(22,37,40))
# Layered rolling forests with hand-shaped branches.
def pine(x,y,h,col,high):
    line([(x,y-h),(x,y)],col,2)
    for i in range(4):
        yy=y-h+int(h*(.24+i*.17));w=int(h*(.10+i*.075))
        poly([(x,yy-int(h*.24)),(x-w,yy+int(h*.16)),(x-3,yy+int(h*.09)),(x,yy+int(h*.17)),(x+w,yy+int(h*.15))],col)
        line([(x,yy-int(h*.24)),(x-w,yy+int(h*.16))],high)
for k,(base,col,hi) in enumerate([(176,(27,47,48),(46,65,63)),(199,(17,36,39),(34,58,54))]):
    for x in range(-10,W+15,8+k*5):pine(x+R.randrange(-6,7),base+R.randrange(-7,12),R.randrange(22,51+k*16),col,hi)
    poly([(0,base-2),(W,base-2),(W,H),(0,H)],col)
# Foreground hillside & winding road, warm trail toward the distant gate.
poly([(0,230),(45,204),(97,212),(153,190),(223,200),(287,181),(329,183),(390,194),(480,174),(480,270),(0,270)],(35,53,48))
poly([(241,270),(356,270),(317,236),(294,218),(309,205),(347,192),(345,189),(305,199),(277,216),(281,237)],(87,83,67))
poly([(245,270),(265,246),(281,237),(277,216),(305,199),(347,192),(345,189),(300,198),(269,215),(273,236),(228,270)],(48,58,48))
for _ in range(600):
    x,y=R.randrange(W),R.randrange(206,H)
    if 240<x<360 and (x-310)**2<(y-193)**2*1.2:
        c=R.choice([(105,98,77),(69,71,60),(125,112,87)])
        line([(x,y),(x+R.randrange(1,6),y)],c)
    else:
        c=R.choice([(45,67,52),(55,74,57),(27,48,44),(71,82,57)])
        line([(x,y),(x-1,y-2),(x-3,y-3)],c)
# A roadside wayshrine, lit lantern and gnarled foreground trees.
poly([(371,221),(369,204),(379,194),(389,204),(388,221)],(28,38,42))
poly([(373,219),(373,205),(379,198),(384,205),(384,219)],(104,111,97))
rect((377,207,381,215),(32,49,49));rect((368,220,390,223),(94,101,88))
for x,y in [(229,247),(353,208)]:
    line([(x,y),(x,y-24)],(23,35,35),3);line([(x,y-23),(x+6,y-23)],(97,102,79),2)
    rect((x+3,y-24,x+9,y-15),(49,41,34));rect((x+4,y-22,x+8,y-17),(240,170,91))
    rect((x+5,y-21,x+7,y-18),(255,231,148))
for x in [-9,25,456,481]:
    h=R.randrange(88,130);pine(x,275,h,(12,26,32),(32,53,50))
    line([(x,270),(x+R.randrange(-8,9),210),(x+3,155)],(16,27,31),5)
out=Path(__file__).resolve().parents[1]/"assets/ui"
im.save(out/"title_vale.png",optimize=True)
im.crop((250,0,412,270)).save(out/"title_vale_vertical.png",optimize=True)
