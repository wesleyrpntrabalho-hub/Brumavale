"""Create item-specific icon and equipped atlas pages from detailed original templates."""
from PIL import Image,ImageColor,ImageEnhance,ImageDraw
from pathlib import Path
import numpy as np, math, json, hashlib, sys
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/world/art_v166'
catalog=json.load(open(sys.argv[1],encoding="utf-8"))
base=Image.open(OUT/'gear.png').convert('RGBA')
ids=sorted(catalog)
sheets=[Image.new('RGBA',(16*48,math.ceil(len(ids)/16)*48)) for _ in range(2)]
themes={'fire':'#ff8f55','ice':'#8cdfff','light':'#ffe599','lightning':'#d8d5ff','shadow':'#bd85e5','poison':'#a8dc65','earth':'#bda778','heal':'#abedbe'}
for i,ident in enumerate(ids):
    item=catalog[ident];slot=item.get('slot','');branch=item.get('branch','sword')
    rng=int.from_bytes(hashlib.sha256(ident.encode()).digest()[:8],'big')
    level=int(item.get('level',0)); rare=item.get('rarity','') in ['Raro','Épico','Lendário','Mítico']
    elem=item.get('element','')
    if slot=='weapon':
        if branch in ['sword','greatsword']: index={'shadow':3,'ice':4,'fire':5,'light':2}.get(elem,2 if rare or level>=35 else (0 if level<8 else 1))
        elif branch=='axe':index=7 if rare or level>20 else 6
        elif branch=='staff':index={'shadow':13,'ice':15,'light':14,'fire':14}.get(elem,17 if rare else 12 if level<20 else 16)
        else:index={'dagger':8,'spear':9,'bow':10,'crossbow':11}.get(branch,1)
    elif slot=='armor':index=23 if elem=='shadow' or item.get('set')=='eclipse' else 22 if rare else 21 if item.get('class')=='mystic' or 'robe' in ident else 20 if level>=25 else 19 if level>=8 else 18
    elif slot=='shield':index=27 if elem=='shadow' else 26 if rare else 25 if level>=8 else 24
    else:index={'head':29 if rare else 28,'boots':31 if level>=15 or rare else 30,'legs':33 if level>=15 or rare else 32,'ring':34,'accessory':35}.get(slot,35)
    img=base.crop((index%6*96,index//6*96,(index%6+1)*96,(index//6+1)*96))
    img=img.crop(img.getbbox())
    a=np.array(img);rgb=a[:,:,:3].astype(float)
    tint=ImageColor.getrgb(themes.get(elem,item.get('regional_tint') or ['#d6c4a1','#b5c8d5','#c4a2ba','#97c3b3','#d2b07b','#9b9dcf','#b9c696'][rng%7]))
    luminance=rgb.mean(2)/255
    mix=.36 if elem or rare else .20+(rng%7)*.025
    rgb=rgb*(1-mix)+(np.array(tint)[None,None,:]*luminance[:,:,None])*mix
    a[:,:,:3]=np.clip(rgb,0,255).astype(np.uint8);img=Image.fromarray(a)
    for si,sheet in enumerate(sheets):
        sprite=img
        if si==1 and slot=='weapon':
            # Swords point down-left in the source; polearms point up-right.
            angle=-135 if index<=5 else 45 if index in [6,7,9,12,13,14,15,16,17] else 0
            if angle:sprite=sprite.rotate(angle,resample=Image.Resampling.BICUBIC,expand=True)
        sprite=sprite.crop(sprite.getbbox())
        factor=min((40+(rng%5))/sprite.width,(41+(rng%4))/sprite.height)
        sprite=sprite.resize((max(1,round(sprite.width*factor*(.83+(rng%6)*.032))),max(1,round(sprite.height*factor))),Image.Resampling.LANCZOS)
        canvas=Image.new('RGBA',(48,48));canvas.paste(sprite,((48-sprite.width)//2,(48-sprite.height)//2))
        # Distinct smith's marks within the opaque metal, not corner watermarks.
        pixels=[(x,y) for y in range(5,43) for x in range(5,43) if canvas.getpixel((x,y))[3]>200]
        if pixels:
            d=ImageDraw.Draw(canvas)
            for j in range(2 if rare else 1):
                xy=pixels[(rng>>(j*13))%len(pixels)];d.point(xy,fill=(*tint,255))
        sheet.paste(canvas,(i%16*48,i//16*48))
for name,sheet in zip(['inventory.png','equipped.png'],sheets):
    sheet.save(OUT/name,optimize=True)
print(len(ids),'individual equipment icons and equipped sprites')
