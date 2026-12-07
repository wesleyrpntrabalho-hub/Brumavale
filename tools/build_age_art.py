"""Append three original creatures to the existing atlas without changing old cells."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageColor
import random, math, json
ROOT=Path(__file__).resolve().parents[1]
ATLAS=ROOT/'assets/world/visual/monsters.png'
source=(ROOT/'tools/build_visual_art.py').read_text()
exec(source[source.index('def rgb('):source.index('# rows are an explicit')])
exec(source[source.index('families={'):source.index("monsters=pack('monsters.png'")])
specs=json.JSONDecoder().raw_decode((ROOT/'game/content.gd').read_text().split('const ENEMY_TYPES = ',1)[1])[0]
families.update({'aurora_stag':'wolf','saffron_sentinel':'golem','conclave_oracle':'mage'})
old=Image.open(ATLAS).convert('RGBA')
out=rgba(768,96*math.ceil(len(specs)/2));out.alpha_composite(old,(0,0))
for idx,id in enumerate(specs):
    if id not in ['aurora_stag','saffron_sentinel','conclave_oracle']:continue
    for f in range(4):
        base=creature(id,specs[id],idx,f);d=ImageDraw.Draw(base)
        if id=='aurora_stag':
            for side in [-1,1]:
                line(d,[(48+side*6,32),(48+side*14,17),(48+side*18,8)],'#d1ecdc',3)
                line(d,[(48+side*14,17),(48+side*7,10)],'#8ac4c5',2)
        elif id=='saffron_sentinel':
            for side in [-1,1]:
                pol(d,[(48+side*13,35),(48+side*24,40),(48+side*17,47)],'#eab46c','#483b33')
            box(d,(43,43,52,50),'#f3ca78','#483b33')
        else:
            for side in [-1,1]:
                pol(d,[(48+side*5,23),(48+side*16,14),(48+side*10,31)],'#cfa7ee','#3a3044')
            d.ellipse((38,36,58,56),outline='#f2d69b',width=2)
        n=idx*4+f;out.paste(base,(n%8*96,n//8*96))
out.save(ATLAS,optimize=True)
