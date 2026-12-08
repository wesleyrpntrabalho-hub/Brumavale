"""Import 6x6 / 6x12 production sprite sheets into six-row, 112px atlas pages.
Usage: prepare_pose_pages.py c1=/path/file.png ... n3=/path/file.png.
The row/column boundaries are found by minimizing opaque pixel cuts.
"""
from pathlib import Path
from PIL import Image
import numpy as np
from scipy.ndimage import gaussian_filter1d,label
import sys
OUT=Path(__file__).resolve().parents[1]/"assets/world/art_v166"
def boundaries(projection,n):
    # Dynamic programming, near-even intervals but tolerant of hand-drawn margins.
    size=len(projection);step=size/n;p=gaussian_filter1d(projection.astype(float),1)
    scale=max(1,np.percentile(p,85));p/=scale
    dp={0:(0,[])}
    for k in range(1,n):
        start=max(1,round(k*step-step*.48));end=min(size-1,round(k*step+step*.48))
        nxt={}
        for x in range(start,end+1):
            choices=[(score+float(p[x])*2+((x-prev-step)/step)**2*1.4,prev,seq) for prev,(score,seq) in dp.items() if step*.56<=x-prev<=step*1.45]
            if choices:
                score,prev,seq=min(choices,key=lambda e:e[0]);nxt[x]=(score,seq+[x])
        if not nxt:raise ValueError("no grid boundary")
        dp=nxt
    _,seq=min(dp.values(),key=lambda q:q[0]+((size-(q[1][-1] if q[1] else 0)-step)/step)**2)
    return [0]+seq+[size]
def isolate_sprite(raw):
    a=np.array(raw.convert("RGBA"))
    # Unwanted glow/background is low-alpha. Keep robust central connected shape.
    mask=a[:,:,3]>=135
    tags,count=label(mask,np.ones((3,3),dtype=np.int8))
    if not count:raise ValueError("empty cell")
    sizes=np.bincount(tags.ravel());sizes[0]=0
    # Prefer big components centered in cell over clipped neighboring pixels.
    main=int(sizes.argmax());m=tags==main
    yy,xx=np.where(m)
    x0,x1,y0,y1=xx.min(),xx.max(),yy.min(),yy.max()
    for j in range(1,count+1):
        if j==main or sizes[j]<max(7,sizes[main]*.008):continue
        dy,dx=np.where(tags==j)
        if dx.min()>=x0-5 and dx.max()<=x1+5 and dy.min()>=y0-5 and dy.max()<=y1+5:m|=tags==j
    a[:,:,3]=np.where(m,255,0);a[a[:,:,3]==0,:3]=0
    im=Image.fromarray(a)
    b=im.getbbox()
    if not b:raise ValueError("empty cell")
    return im.crop(b)
def prepare(key,path,rows):
    im=Image.open(path).convert("RGBA");a=np.array(im)
    mask=a[:,:,3]>150
    # Vertical row cuts are global. Horizontal cuts are based on each row;
    # retain regular column spacing to limit shifts from extended weapons.
    projection=mask.sum(axis=1)
    y_nonzero=np.where(projection>15)[0]
    lo=max(0,int(y_nonzero[0])-5);hi=min(im.height,int(y_nonzero[-1])+6)
    ys=[lo+x for x in boundaries(projection[lo:hi],rows)]
    xs=boundaries(mask.sum(axis=0),6)
    print(key, im.size, "rows",ys,"columns",xs)
    for page in range(rows//6):
        out=Image.new("RGBA",(672,672))
        for local in range(6):
            r=page*6+local
            sprites=[]
            for c in range(6):
                img=im.crop((xs[c],ys[r],xs[c+1],ys[r+1]))
                sprites.append(isolate_sprite(img))
            # All six poses retain true scale; no zoom on individual death poses.
            factor=min(104/max(x.width for x in sprites),104/max(x.height for x in sprites))
            for c,img in enumerate(sprites):
                sprite=img.resize((max(1,round(img.width*factor)),max(1,round(img.height*factor))),Image.Resampling.LANCZOS)
                out.paste(sprite,(c*112+(112-sprite.width)//2,local*112+108-sprite.height))
        out.save(OUT/f"{key}_{page}.png",optimize=True)
if __name__=="__main__":
    for arg in sys.argv[1:]:
        key,path=arg.split("=",1)
        prepare(key,path,6 if key=="n3" else 12)
