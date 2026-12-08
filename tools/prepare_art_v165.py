"""Convert original concept-matched generated art into bounded runtime atlas pages.
Usage: prepare_art_v165.py props surfaces npcs creatures_a creatures_b creatures_c magic architecture
Each input is an original generated grid with the corresponding documented order.
"""
from pathlib import Path
from PIL import Image, ImageOps
import numpy as np, sys
from scipy.ndimage import label, binary_fill_holes

OUT=Path(__file__).resolve().parents[1]/'assets/world/art_v165'
OUT.mkdir(exist_ok=True)
def cells(path,cols,rows):
    im=Image.open(path).convert('RGBA')
    for y in range(rows):
        for x in range(cols):
            yield im.crop((round(im.width*x/cols),round(im.height*y/rows),round(im.width*(x+1)/cols),round(im.height*(y+1)/rows)))

def isolate(img,fx=False):
    a=np.array(img)
    if fx:
        # Preserve semitransparent glow, remove nearly invisible background.
        a[:,:,3]=np.where(a[:,:,3]>14,np.minimum(255,a[:,:,3].astype(np.float32)*1.15),0)
    else:
        mask=a[:,:,3]>=118
        labels,count=label(mask,np.ones((3,3),dtype=np.int8))
        if not count: raise ValueError('empty sprite')
        sizes=np.bincount(labels.ravel()); sizes[0]=0
        main=int(sizes.argmax())
        primary=labels==main
        # Remove fragments of adjacent sprites touching the outer edge.
        # Keep small meaningful details connected to the central silhouette.
        yy,xx=np.where(primary); x0,x1,y0,y1=xx.min(),xx.max(),yy.min(),yy.max()
        for j in range(1,count+1):
            if j==main or sizes[j]<max(10,sizes[main]*.008):continue
            uy,ux=np.where(labels==j)
            if ux.min()>=x0-5 and ux.max()<=x1+5 and uy.min()>=y0-5 and uy.max()<=y1+5:primary|=labels==j
        a[:,:,3]=np.where(primary,255,0)
    a[a[:,:,3]==0,:3]=0
    im=Image.fromarray(a)
    b=im.getbbox()
    if b is None:raise ValueError('empty atlas cell')
    return im.crop(b)

def atlas(path,cols,rows,pixels,name,fx=False):
    sheet=Image.new('RGBA',(cols*pixels,rows*pixels))
    for i,raw in enumerate(cells(path,cols,rows)):
        sprite=isolate(raw,fx)
        factor=min((pixels-8)/sprite.width,(pixels-8)/sprite.height)
        sprite=sprite.resize((max(1,round(sprite.width*factor)),max(1,round(sprite.height*factor))),Image.Resampling.LANCZOS)
        a=np.array(sprite)
        if not fx:
            a[:,:,3]=np.where(a[:,:,3]>=112,255,0)
            a[:,:,:3]=np.minimum(255,(a[:,:,:3].astype(np.uint16)//4)*4+2).astype(np.uint8)
        a[a[:,:,3]==0,:3]=0
        sprite=Image.fromarray(a)
        point=(i%cols*pixels+(pixels-sprite.width)//2,i//cols*pixels+(pixels-sprite.height)//2 if fx else i//cols*pixels+pixels-4-sprite.height)
        sheet.paste(sprite,point)
    sheet.save(OUT/name,optimize=True)
    print(name, sheet.size)

def surfaces(path):
    sheet=Image.new('RGB',(768,768))
    for i,raw in enumerate(cells(path,6,6)):
        raw=raw.convert('RGB').crop((3,3,raw.width-3,raw.height-3))
        im=raw.resize((64,64),Image.Resampling.LANCZOS)
        x,y=i%6*128,i//6*128
        sheet.paste(im,(x,y));sheet.paste(ImageOps.mirror(im),(x+64,y))
        sheet.paste(ImageOps.flip(im),(x,y+64));sheet.paste(ImageOps.flip(ImageOps.mirror(im)),(x+64,y+64))
    sheet.save(OUT/'surfaces.png',optimize=True)
    print('surfaces.png',sheet.size)
if __name__=='__main__':
    prop,terrain,npc,a,b,c,magic,architecture=sys.argv[1:9]
    atlas(prop,6,6,160,'props.png')
    surfaces(terrain)
    atlas(npc,6,6,112,'npcs.png')
    atlas(a,6,6,112,'creatures_a.png')
    atlas(b,6,7,112,'creatures_b.png')
    atlas(c,3,2,112,'creatures_c.png')
    atlas(magic,3,3,192,'magic.png',True)
    atlas(architecture,6,4,160,'architecture.png')
