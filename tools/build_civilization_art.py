"""Add 12 original animated creatures without rewriting previous cells."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageColor
import random, math, json
ROOT=Path(__file__).resolve().parents[1]
ATLAS=ROOT/'assets/world/visual/monsters.png'
source=(ROOT/'tools/build_visual_art.py').read_text()
exec(source[source.index('def rgb('):source.index('# rows are an explicit')])
exec(source[source.index('families={'):source.index("monsters=pack('monsters.png'")])
specs=json.JSONDecoder().raw_decode((ROOT/'game/content.gd').read_text().split('const ENEMY_TYPES = ',1)[1])[0]
new_families={
 'orc_archer':'knight','orc_champion':'knight','goblin_scout':'knight','goblin_alchemist':'mage',
 'troll_warrior':'golem','troll_hunter':'knight','undead_necromancer':'mage','undead_lich':'mage',
 'dragon_young':'dragon','dragon_drake':'dragon','demon_servant':'knight','demon_herald':'mage'
}
families.update(new_families)
def frame(id,idx,f):
    base=creature(id,specs[id],idx,f)
    if id.startswith('dragon_'):
        if id=='dragon_young':
            crop=base.crop(base.getbbox());crop=crop.resize((round(crop.width*.76),round(crop.height*.76)),Image.Resampling.NEAREST)
            base=rgba(96,96);base.paste(crop,((96-crop.width)//2,70-crop.height))
        return base
    if id.startswith('goblin_') or id.startswith('troll_'):
        crop=base.crop(base.getbbox());factor=.78 if id.startswith('goblin_') else 1.15
        crop=crop.resize((round(crop.width*factor),round(crop.height*factor)),Image.Resampling.NEAREST)
        base=rgba(96,96);base.paste(crop,((96-crop.width)//2,70-crop.height))
    d=ImageDraw.Draw(base);b=base.getbbox()
    # Add species anatomical silhouettes and signature implements.
    top=b[1]+4;center=48;ink='#26242d'
    if id.startswith(('orc_','goblin_')):
        for side in [-1,1]:
            pol(d,[(center+side*7,top+5),(center+side*16,top+1),(center+side*12,top+12)],specs[id]['tint'],ink)
            pol(d,[(center+side*4,top+13),(center+side*7,top+9),(center+side*7,top+15)],'#f1ddaa',ink)
    if id.startswith('demon_'):
        for side in [-1,1]:
            pol(d,[(center+side*5,top+5),(center+side*15,top-5),(center+side*12,top+9)],'#bba59d',ink)
    if id=='undead_lich':
        pol(d,[(40,top+2),(38,top-5),(45,top-1),(48,top-7),(51,top-1),(58,top-5),(56,top+4)],'#c7b26b',ink)
    if id=='orc_archer' or id=='troll_hunter':
        x=72
        line(d,[(x-6,33),(x+3,42),(x+5,54),(x-6,65)],'#977653',3)
        line(d,[(x-6,33),(x-6,65)],'#e2d7b6',1)
    if id=='goblin_alchemist':
        box(d,(57,53,63,62),'#68bf79',ink);box(d,(59,49,61,52),'#b6a16d')
    return base
original=Image.open(ATLAS).convert('RGBA')
out=rgba(768,96*math.ceil(len(specs)/2));out.paste(original.crop((0,0,768,96*38)),(0,0))
for idx,id in enumerate(specs):
    if id not in new_families:continue
    for f in range(4):
        n=idx*4+f
        out.paste(frame(id,idx,f),(n%8*96,n//8*96))
out.save(ATLAS,optimize=True)
