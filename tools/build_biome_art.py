"""Append 20 original four-frame creatures to the creator's existing atlas.
Only new cells are written; never regenerate the recovered 1.9 base art.
Run with Python 3 + Pillow.
"""
from PIL import Image, ImageDraw, ImageColor
from pathlib import Path
import json, math, random

ROOT = Path(__file__).resolve().parents[1]
ATLAS = ROOT/'assets/world/visual/monsters.png'
C = json.JSONDecoder().raw_decode((ROOT/'game/content.gd').read_text().split('const ENEMY_TYPES = ',1)[1])[0]
# Use the historical game's palette and anatomical drawing routines without
# running that generator's atlas-writing top-level code.
legacy = (ROOT/'tools/build_visual_art.py').read_text()
exec(legacy[legacy.index('def rgb('):legacy.index('# rows are an explicit')])
exec(legacy[legacy.index('families={'):legacy.index("monsters=pack('monsters.png'")])
BASE_COUNT=53

def new_creature(id, spec, i, frame):
    fam=spec['art']
    base=rgb(spec['tint'])
    dark=shade(base,.36); mid=shade(base,.7); hi=mix(base,'#e6e3bc',.45); eye='#f4d391'; ink='#25242d'
    im=rgba(96,96); d=ImageDraw.Draw(im)
    phase=[0,2,-1,1][frame]
    if fam in ('skeleton','ghost','toad','lizard','beetle','spider','fox','boar'):
        families[id]={'fox':'wolf','boar':'wolf'}.get(fam,fam)
        im=creature(id,spec,i,frame); d=ImageDraw.Draw(im); b=im.getbbox()
        x,y=b[2]-7,b[1]+int(b[3]-b[1])//2
        if fam=='boar':
            # Broad tusks and sharp bristles, unlike a wolf.
            pol(d,[(x-6,y+7),(x+2,y+4),(x+5,y-4),(x+5,y+7),(x+1,y+10)],'#ead6ab',ink)
            for k in range(b[0]+6,b[0]+26,5):
                pol(d,[(k,b[1]+9),(k+2,b[1]),(k+5,b[1]+10)],mid,ink)
        elif fam=='fox':
            pol(d,[(b[0]+9,y+9),(b[0]+2,y+1),(b[0]-5,y-11),(b[0]+3,y-15),(b[0]+17,y+4)],base,ink)
            pol(d,[(b[0]-5,y-11),(b[0]+3,y-15),(b[0]+7,y-8),(b[0]+2,y-5)],'#e0ebdf')
        elif id=='chained_wraith':
            for cx in (b[0]+7,b[2]-8):
                for cy in range(b[1]+20,b[3]-4,5):
                    ellipse(d,(cx-3,cy-2,cx+3,cy+2),'#808a9a',ink)
                    dot(d,(cx-1,cy-1),'#d9c7a9')
        elif id=='venom_toad' or id=='salt_amphibian':
            for xx,yy in [(b[0]+12,y),(b[0]+19,y-4),(b[0]+25,y+3)]:
                ellipse(d,(xx-2,yy-2,xx+2,yy+2),hi,dark)
        return im
    def shape(pts,color): pol(d,pts,color,ink)
    def limb(pts,color,w):
        line(d,pts,ink,w+2);line(d,pts,color,w)
    if fam in ('bat','bird','wasp'):
        fly=phase*4
        for side in (-1,1):
            x=48
            if fam=='bat':
                shape([(x+side*5,49),(x+side*22,30+fly),(x+side*34,26+fly),(x+side*31,52),(x+side*20,42),(x+side*17,58),(x+side*6,48)],mid)
                for off,yy in [(22,30+fly),(34,26+fly),(20,42),(17,58)]:line(d,[(x+side*4,45),(x+side*off,yy)],base,2)
            elif fam=='bird':
                shape([(x+side*5,46),(x+side*18,34+fly),(x+side*34,25+fly),(x+side*30,40),(x+side*27,48),(x+side*12,58)],dark)
                for k in range(4):
                    line(d,[(x+side*6,46),(x+side*(33-k*4),29+fly+4*k)],base,2)
            else:
                shape([(x+side*4,44),(x+side*13,29+fly),(x+side*27,30+fly),(x+side*25,39+fly),(x+side*8,52)],'#a0bbbc')
                line(d,[(x+side*9,44),(x+side*23,33+fly)],'#e4e1ba',2)
        if fam=='wasp':
            ellipse(d,(38,42,59,67),base,ink); shape([(38,54),(58,53),(54,62),(41,62)],dark)
            shape([(44,66),(53,65),(48,74)],hi);ellipse(d,(39,33,57,48),dark,ink)
            box(d,(41,36,44,40),eye);box(d,(51,36,54,40),eye)
            for side in (-1,1):limb([(48+side*5,37),(48+side*10,29),(48+side*14,28)],mid,2)
        else:
            shape([(38,37),(46,33),(55,34),(60,46),(57,59),(48,65),(38,57),(35,46)],base)
            if fam=='bat':
                for side in (-1,1):shape([(48+side*5,38),(48+side*12,22),(48+side*14,42)],mid)
                box(d,(41,43,44,46),eye);box(d,(52,43,55,46),eye)
                pol(d,[(46,53),(48,53),(47,58)],'#e1d7b3')
            else:
                shape([(42,38),(57,34),(67,38),(60,44),(53,48),(44,47)],hi)
                box(d,(54,37,56,40),ink);dot(d,(55,37),eye)
                pol(d,[(62,40),(72,42),(63,47)],'#cda069',ink)
                shape([(42,58),(34,73),(48,69),(59,72),(53,56)],mid)
    elif fam in ('worm','centipede','larva','leech','eel'):
        # Curved chain of segments, each one independently shaded.
        pts=[(20,60),(27,66),(37,67),(47,60),(56,50),(63,47+phase),(71,53+phase)]
        if fam=='eel': pts=[(18,62),(25,55),(37,50),(47,53),(56,62),(66,61),(73,52+phase)]
        if fam=='larva': pts=[(31,64),(39,59),(47,52),(53,42),(58,34+phase)]
        if fam=='leech': pts=[(22,62),(32,66),(45,64),(56,58),(65,48),(67,40+phase)]
        w=7 if fam in ('centipede','eel') else 11
        for j,(x,y) in enumerate(pts):
            if fam=='centipede':
                for side in (-1,1):
                    limb([(x,y),(x+4*side,y+6),(x+9*side,y+11+(phase%2))],mid,2)
            if j: limb([pts[j-1],(x,y)],mid,w)
            ellipse(d,(x-w//2,y-w//2,x+w//2,y+w//2),base,ink)
            line(d,[(x-w//3,y-2),(x,y-4),(x+w//3,y-3)],hi,2)
            if fam=='larva':
                shape([(x-5,y-4),(x-3,y-14),(x+2,y-17),(x+5,y-3)],hi)
                line(d,[(x+1,y-13),(x+2,y-5)],'#e7ecea',2)
        x,y=pts[-1]
        if fam=='leech':
            ellipse(d,(x-8,y-8,x+8,y+8),hi,ink);ellipse(d,(x-5,y-5,x+5,y+5),dark,ink)
            for dx in (-3,0,3):dot(d,(x+dx,y-4),'#ead8aa')
        else:
            ellipse(d,(x-7,y-6,x+7,y+6),mid,ink);box(d,(x+1,y-3,x+3,y-1),eye)
            if fam=='centipede':
                limb([(x+4,y),(x+10,y-4),(x+13,y)],base,2)
                limb([(x+5,y+2),(x+10,y+7)],base,2)
            if fam=='eel': shape([(x-4,y+4),(x+5,y+1),(x+10,y+4),(x+4,y+8)],hi)
    bounds=im.getbbox(); crop=im.crop(bounds)
    scale=min(66/crop.width,54/crop.height)
    crop=crop.resize((round(crop.width*scale),round(crop.height*scale)),Image.Resampling.NEAREST)
    out=rgba(96,96);out.paste(crop,((96-crop.width)//2,70-crop.height))
    return out

def main():
    original=Image.open(ATLAS).convert('RGBA')
    out=rgba(768,96*math.ceil(len(C)/2))
    out.paste(original,(0,0))
    for i,(id,spec) in enumerate(C.items()):
        if i<BASE_COUNT or i>=BASE_COUNT+20: continue
        for frame in range(4):
            n=i*4+frame
            out.paste(new_creature(id,spec,i,frame),((n%8)*96,(n//8)*96))
    out.save(ATLAS,optimize=True)
    print(f'{len(C)-BASE_COUNT} new species, atlas {out.size}; original cells preserved')

if __name__=='__main__': main()
