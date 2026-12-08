"""Prepare original generated art atlases for runtime.
Usage: python tools/prepare_art_v162.py props.png hero.png armor.png terrain.png enemies.png
Sources: original Brumavale assets generated for 1.61–1.62; see asset README.
"""
from pathlib import Path
from PIL import Image,ImageOps,ImageDraw
import numpy as np, sys
from scipy.ndimage import label
ROOT=Path(__file__).resolve().parents[1]; OUT=ROOT/'assets/world/art_v162'
OUT.mkdir(exist_ok=True)
def cells(path,cols,rows):
    im=Image.open(path).convert('RGBA'); w,h=im.size
    for y in range(rows):
        for x in range(cols):
            yield im.crop((round(w*x/cols),round(h*y/rows),round(w*(x+1)/cols),round(h*(y+1)/rows)))
def isolate(im):
    # AI-generated alpha has faint shadows; the runtime uses opaque pixel clusters.
    a=np.array(im); a[:,:,3]=np.where(a[:,:,3]>=115,255,0)
    # Discard stray neighboring-sprite fragments and detached shadows.
    labels,count=label(a[:,:,3]>0,structure=np.ones((3,3),dtype=np.int8))
    if count:
        sizes=np.bincount(labels.ravel());sizes[0]=0
        main=int(np.argmax(sizes))
        a[:,:,3]=np.where(labels==main,255,0)
    a[a[:,:,3]==0,:3]=0
    im=Image.fromarray(a)
    b=im.getbbox()
    if b is None: raise ValueError('empty generated frame')
    return im.crop(b)
def pix(im,size):
    im=im.resize(size,Image.Resampling.LANCZOS)
    a=np.array(im); a[:,:,3]=np.where(a[:,:,3]>=128,255,0)
    # Preserve hand-painted structure while giving visible crisp pixel clusters.
    a[:,:,:3]=(np.minimum(255,(a[:,:,:3].astype(np.int16)//4)*4+2)).astype(np.uint8)
    a[a[:,:,3]==0,:3]=0
    return Image.fromarray(a)
def atlas(path,cols,rows,cell,stem,target,foot=None):
    sheet=Image.new('RGBA',(cols*cell,rows*cell))
    for i,raw in enumerate(cells(path,cols,rows)):
        im=isolate(raw)
        w,h=im.size; scale=min(target[0]/w,target[1]/h)
        im=pix(im,(max(1,round(w*scale)),max(1,round(h*scale))))
        point=(i%cols*cell+(cell-im.width)//2,i//cols*cell+(cell-im.height)//2 if foot is None else i//cols*cell+foot-im.height)
        sheet.paste(im,point)
    sheet.save(OUT/stem,optimize=True)
    return sheet
props,hero,armor,terrain,enemies=sys.argv[1:6]
atlas(props,4,4,160,'scenery.png',(152,152),156)
# Twelve adult traveler poses with a stable 64×88 frame.
w,h=64,88; body=Image.new('RGBA',(w*3,h*4)); mask=Image.new('RGBA',body.size)
for i,raw in enumerate(cells(hero,3,4)):
    im=isolate(raw); scale=78/im.height
    im=pix(im,(round(im.width*scale),78))
    x=(w-im.width)//2; y=84-im.height
    body.paste(im,(i%3*w+x,i//3*h+y))
    a=np.array(im); col=np.zeros(a.shape,dtype=np.uint8)
    R,G,B=[a[:,:,k].astype(float) for k in range(3)]
    yy=np.indices(R.shape)[0]
    opaque=a[:,:,3]>0
    red=(R>G*1.13)&(G>B*1.04)
    teal=(G>R*1.045)&(B>R*.90)&(G>=B*.93)
    # Color-independent skin, hair and textile masks. Eyes, belts, boots stay intact.
    hair=red&(yy<19)&((R<140)|(yy<7))
    skin=red&(~hair)&(R>88)&((yy<25)|((yy>28)&(yy<50)&(G>R*.48)))
    tunic=teal&(yy>13)&(yy<59)&(~skin)
    col[:,:,0]=np.where(hair&opaque,255,0)
    col[:,:,1]=np.where(skin&opaque,255,0)
    col[:,:,2]=np.where(tunic&opaque,255,0)
    col[:,:,3]=np.where(opaque,255,0)
    mask.paste(Image.fromarray(col),(i%3*w+x,i//3*h+y))
body.save(OUT/'traveler.png',optimize=True);mask.save(OUT/'traveler_mask.png',optimize=True)
# Four armor materials × four directions; torso dimensions fit the generated body.
gear=Image.new('RGBA',(4*64,4*64))
for i,raw in enumerate(cells(armor,4,4)):
    im=isolate(raw)
    # fit collar, waist and hip to anatomical frame; side profiles are narrower
    ww=(42 if i%4<2 else 29)+(3 if i//4==2 else 0)
    hh=45 if i//4!=3 else 49
    im=pix(im,(ww,hh))
    gear.paste(im,(i%4*64+(64-ww)//2,i//4*64+5))
gear.save(OUT/'armor.png',optimize=True)
# Materials use 128px swatches; mirrored 64px quadrants remove discontinuities.
materials=Image.new('RGB',(4*128,4*128))
for i,raw in enumerate(cells(terrain,4,4)):
    raw=raw.convert('RGB'); raw=raw.crop((3,3,raw.width-3,raw.height-3))
    sample=raw.resize((64,64),Image.Resampling.LANCZOS)
    m=Image.new('RGB',(128,128))
    m.paste(sample,(0,0));m.paste(ImageOps.mirror(sample),(64,0));m.paste(ImageOps.flip(sample),(0,64));m.paste(ImageOps.flip(ImageOps.mirror(sample)),(64,64))
    materials.paste(m,(i%4*128,i//4*128))
materials.save(OUT/'materials.png',optimize=True)
atlas(enemies,4,6,112,'mine_creatures.png',(104,104),108)
print('Prepared',[(p.name,Image.open(p).size,p.stat().st_size) for p in OUT.glob('*.png')])
