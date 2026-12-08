"""Complete the 1.53 creature atlas: 33 small fauna/spirit/plant species.
Preserves 96px cell dimensions, anchor, index and previous 57 species.
"""
from evolve_visual_art import ROOT,OUT,SPECS,new,p,l,r,e,anchor,creature_colors,mix,INK
from PIL import Image, ImageDraw
import math,random
def draw(name,spec,idx,f):
    base,deep,mid,hi,glow=creature_colors(spec,name)
    im=new();d=ImageDraw.Draw(im)
    step=[0,3,-4,4][f];attack=f==3
    kind=spec.get('art','')
    rng=random.Random(1600+idx)
    def limb(pts,w=5,col=mid):
        l(d,pts,INK,w+3);l(d,pts,col,w);l(d,pts,hi,max(1,w//3))
    def eyes(x,y,n=2):
        for i in range(n):
            xx=x+i*7;r(d,(xx,y,xx+4,y+4),INK);r(d,(xx+1,y+1,xx+3,y+2),glow)
    def shell(cx,cy,wx,hy):
        p(d,[(cx-wx,cy),(cx-wx+5,cy-hy+4),(cx,cy-hy),(cx+wx-5,cy-hy+4),(cx+wx,cy),(cx+wx-3,cy+hy-3),(cx,cy+hy),(cx-wx+3,cy+hy-3)],mid)
        p(d,[(cx-wx+5,cy-2),(cx-wx+7,cy-hy+5),(cx,cy-hy+2),(cx+wx-6,cy-hy+6),(cx+4,cy+2)],base,None)
        l(d,[(cx-wx+6,cy-hy+5),(cx,cy-hy+1),(cx+wx-6,cy-hy+5)],hi,2)
        for xx in range(cx-wx+7,cx+wx-5,5):
            yy=cy+rng.randint(-hy//2,hy//2);l(d,[(xx,yy),(xx+2,yy+1)],hi)
    if name in ('mushling','thorn','root_lurker'):
        if name=='mushling':
            for x in [37,55]:
                limb([(x,52),(x+step,64),(x+step+3,69)],7,'#9e8a6c')
            p(d,[(35,36),(59,36),(64,49),(57,63),(40,62),(31,49)],'#baab86')
            p(d,[(36,37),(23,33),(26,24),(35,15),(48,11),(61,16),(70,25),(73,34),(61,39)],'#a85d61')
            p(d,[(28,29),(38,18),(51,15),(61,19),(66,27),(49,26),(37,30)],'#d18d7c',None)
            for x,y in [(34,24),(48,19),(61,27),(30,32),(58,33)]:
                e(d,(x,y,x+5,y+3),'#f4d1a0')
            l(d,[(31,36),(47,39),(63,36)],'#594649',3);eyes(40,46)
            for side in [-1,1]:limb([(48+side*11,47),(48+side*20,52+side*step),(48+side*24,47 if attack else 56)],5,'#ae9271')
            return anchor(im,47,50)
        for side in [-1,1]:
            limb([(48+side*8,50),(48+side*16,64),(48+side*23,69+side*step)],6,deep)
            limb([(48+side*8,38),(48+side*20,29+step),(48+side*29,40 if attack else 23)],5,base)
            for n in range(3):
                x=48+side*(9+n*8);y=46-n*9
                p(d,[(x,y),(x+side*7,y-11),(x+side*10,y+2)],hi)
        shell(48,45,17,22)
        p(d,[(31,35),(37,18),(44,26),(49,13),(55,27),(64,19),(66,36),(58,44),(38,43)],base)
        eyes(39,34)
        for x in [38,45,56]:l(d,[(x,45),(x-3,54),(x+1,62)],deep,2)
        return anchor(im,64 if name=='thorn' else 67,58)
    if name in ['shade','echo_sprite','archive_wisp','chained_wraith']:
        if name in ['echo_sprite','archive_wisp']:
            z=3*step//2
            p(d,[(48,16+z),(60,27+z),(67,41+z),(59,52+z),(48,64+z),(37,52+z),(29,41+z),(36,27+z)],deep)
            p(d,[(48,22+z),(59,34+z),(58,44+z),(48,55+z),(39,44+z),(38,34+z)],base)
            p(d,[(48,26+z),(55,38+z),(48,49+z),(41,38+z)],glow)
            for side in [-1,1]:
                x=48+side*(21+step)
                p(d,[(x,27+z),(x+side*8,36+z),(x+side*2,43+z),(x-side*6,35+z)],hi)
            if name=='archive_wisp':
                for x in [28,63]:
                    p(d,[(x,53+z),(x+9, 50+z),(x+10,59+z),(x,62+z)],'#b7a88e')
                    l(d,[(x+2,55+z),(x+6,54+z)],deep)
            return anchor(im,44,48,foot=68)
        p(d,[(35,25),(42,14),(54,13),(64,28),(65,39),(73,55),(65,63),(59,61),(51,72),(45,64),(37,71),(30,60),(22,62),(31,43)],deep)
        p(d,[(36,27),(42,18),(54,16),(61,28),(59,33),(49,30),(38,34)],mid)
        p(d,[(42,24),(54,22),(58,34),(53,43),(43,43),(38,34)],'#282536')
        eyes(41,31)
        for side in [-1,1]:
            x=48+side*12
            limb([(x,40),(x+side*12,48+step),(x+side*17,39 if attack else 55)],5,mid)
            for n in [0,1,2]:
                l(d,[(x+side*(15+n*2),49+step),(x+side*(18+n*2),45+step)],hi)
            if name=='chained_wraith':
                for q in range(4):
                    xx=x+side*(13+q*5);yy=47+q*4
                    e(d,(xx-3,yy-3,xx+3,yy+3),None,'#b5a497')
        l(d,[(35,39),(40,52),(37,63),(46,62)],hi,2)
        return anchor(im,62,65,foot=67)
    if kind in ['spider','beetle','centipede'] or name in ['tide_crawler','crystal_crawler']:
        scorpion=name=='scorpion'
        beetle=kind=='beetle' or name in ['amber_beetle','tomb_scarab','ember_mite']
        pede=kind=='centipede'
        if pede:
            for i in range(7):
                x=20+i*9;y=50+round(math.sin(i*.75+step*.2)*7)
                for side in [-1,1]:limb([(x,y),(x-4,y+side*(12+i%2*2)),(x-8+side*step,y+side*16)],3,mid)
                shell(x,y,8,8)
            e(d,(73,37,87,53),base,INK);eyes(77,42,1)
            return anchor(im,76,39)
        legs=3 if beetle else 4
        for side in [-1,1]:
            for i in range(legs):
                y=36+i*8
                limb([(48+side*12,y),(48+side*(24+i%2*4),y-11+side*step),(48+side*(32+i%2*6),y+6-side*step)],4,mid)
                l(d,[(48+side*(32+i%2*6),y+6-side*step),(48+side*(35+i%2*6),y+10-side*step)],deep,2)
        shell(48,40,18 if not beetle else 22,21)
        shell(48,59,12,11);eyes(40,56)
        if beetle:
            l(d,[(48,22),(48,58)],deep,3);l(d,[(45,23),(46,55)],hi)
            for xx in [36,57]:
                p(d,[(xx-5,28),(xx,24),(xx+6,29),(xx+2,44),(xx-4,47)],base,None)
            limb([(39,62),(31,69),(25,62)],4,hi);limb([(57,62),(65,69),(71,62)],4,hi)
        else:
            limb([(42,64),(35,69),(32,59)],4,hi);limb([(54,64),(61,69),(64,59)],4,hi)
        if scorpion:
            for i in range(5):
                x=48+i*5;y=22-i*3
                shell(x,y,7,6)
            p(d,[(69,7),(80,9),(83,17),(78,24),(74,17),(72,11)],hi)
            for side in [-1,1]:
                x=48+side*26;y=56
                limb([(48+side*10,59),(x-3*side,y),(x,y+5)],6,base)
                p(d,[(x,y),(x+side*9,y-7),(x+side*10,y+5),(x+side*3,y+9),(x+side*8,y+15),(x-side*3,y+11)],base)
        if name in ['crystal_crawler','glacial_spider','frost_mite']:
            for x,y in [(37,31),(48,24),(59,34)]:
                p(d,[(x-5,y+8),(x,y-10),(x+5,y+5),(x+1,y+13)],hi)
                l(d,[(x,y-9),(x-2,y+6)],glow)
        return anchor(im,72 if scorpion else (49 if name.endswith('mite') else 65),54 if not scorpion else 61)
    if kind in ['bat','bird','wasp']:
        lift=[0,-4,5,0][f];y=45
        if kind=='wasp':
            for side in [-1,1]:
                x=48+side*5
                p(d,[(x,y),(x+side*16,y-24+lift),(x+side*28,y-16+lift),(x+side*13,y+3)],'#c8c7a0')
                l(d,[(x,y),(x+side*16,y-12+lift),(x+side*24,y-16+lift)],'#727b82')
            shell(48,52,13,20)
            for yy in [43,53,62]:l(d,[(38,yy),(58,yy)],'#43333b',5)
            shell(48,34,9,9);eyes(43,32,1)
            p(d,[(45,68),(51,68),(48,82)],deep)
        else:
            for side in [-1,1]:
                a=48+side*8
                if kind=='bat':
                    p(d,[(a,y),(48+side*18,18+lift),(48+side*34,12+lift),(48+side*42,33+lift),(48+side*34,29+lift),(48+side*31,48),(48+side*20,38),(48+side*14,55),(a,51)],mid)
                    l(d,[(a,y),(48+side*18,18+lift),(48+side*34,12+lift)],hi,3)
                    l(d,[(48+side*18,18+lift),(48+side*31,48)],deep,2)
                else:
                    p(d,[(a,y),(48+side*19,23+lift),(48+side*34,15+lift),(48+side*39,24+lift),(48+side*32,38),(48+side*20,50),(a,54)],mid)
                    for k in range(5):
                        x=48+side*(14+k*5);yy=34-k*3+lift
                        p(d,[(x-side*3,yy),(x+side*3,yy-4),(x+side*9,yy+8),(x+side*4,yy+11)],base)
                        l(d,[(x,yy-2),(x+side*5,yy+7)],hi)
            shell(48,46,11,19)
            shell(48,30,11,12)
            eyes(41,30)
            if kind=='bat':
                for side in [-1,1]:p(d,[(48+side*7,21),(48+side*11,9),(48+side*13,24)],mid)
                p(d,[(40,39),(55,39),(48,48)],deep);p(d,[(42,39),(45,39),(44,45)],'#e9d6ae')
            else:
                p(d,[(49,33),(58,33),(65,39),(55,42)],'#c6a573')
                p(d,[(41,61),(48,73),(55,61)],deep)
        return anchor(im,68 if kind=='bird' else 58,44,foot=68)
    if kind in ['serpent','worm','larva','eel','leech']:
        big=name in ['sand_wyrm','sea_serpent','root_keeper','veil_serpent']
        larva=kind=='larva'
        # articulated coil: each segment follows a distinct wave, not a generic blob.
        centers=[]
        n=7 if big else 6
        for i in range(n):
            x=20+i*(8 if big else 9);y=57-round(math.sin((i/(n-1))*2.6+step*.08)*15)-(i*2 if big else 0)
            centers.append((x,y))
            size=11 if big else 7
            shell(x,y,size,max(6,size-2))
            if 'crystal' in name:
                p(d,[(x-4,y-4),(x+1,y-18),(x+6,y-4),(x,y+1)],hi)
            elif name in ['sand_wyrm','root_worm','root_keeper']:
                l(d,[(x-4,y-6),(x+4,y-7)],hi,2)
        x,y=centers[-1]
        if name in ['sand_wyrm','root_worm','giant_leech']:
            shell(x+8,y-2,13 if big else 10,13 if big else 9)
            e(d,(x,y-10,x+17,y+7),deep,INK)
            for t in range(6):
                a=t*math.tau/6;xx=x+8+math.cos(a)*7;yy=y-2+math.sin(a)*7
                p(d,[(round(xx),round(yy)),(round(xx+2),round(yy+2)),(x+8,y-2)],'#e1d1a0',None)
        else:
            p(d,[(x-4,y-8),(x+5,y-17),(x+9,y-7),(x+20,y-1),(x+16,y+7),(x+2,y+7)],base)
            eyes(x+7,y-6,1);l(d,[(x+8,y+2),(x+17,y+1)],deep,2)
            if big or name=='tide_eel':
                p(d,[(x+3,y-10),(x+2,y-24),(x+11,y-12),(x+11,y-5)],hi)
        return anchor(im,78 if big else 51,61 if big else 36)
    # Amphibians: low body, enormous folded jumping hindlegs and eye crests.
    for side in [-1,1]:
        x=48+side*18
        p(d,[(x-10,54),(x-9,43),(x+side*6,39),(x+side*16,48),(x+side*17,63+step),(x,67),(x-5,60)],mid)
        l(d,[(x,43),(x+side*11,48),(x+side*13,61+step)],hi,3)
        limb([(48+side*9,54),(48+side*20,65+step),(48+side*27,69)],5,base)
    shell(48,49,23,19);shell(48,39,20,15)
    for side in [-1,1]:
        x=48+side*12;e(d,(x-8,26,x+8,42),base,INK);e(d,(x-4,30,x+4,38),glow,INK)
    l(d,[(32,46),(41,50),(56,50),(64,46)],deep,3)
    if name=='venom_toad':
        for x,y in [(34,49),(41,56),(51,58),(57,47)]:e(d,(x,y,x+4,y+4),'#b8bd58',INK)
        if attack:p(d,[(44,49),(52,49),(56,59),(48,63),(40,59)],'#a4b74a')
    return anchor(im,70 if name=='bog' else 58,44)

NAMES=['mushling','thorn','shade','bog','spider','scorpion','sand_wyrm','crystal_crawler','sea_serpent','echo_sprite','amber_beetle','root_lurker','root_keeper','archive_wisp','tide_crawler','glacial_spider','veil_serpent','mine_bat','cave_centipede','root_worm','crystal_larva','mist_crow','giant_wasp','giant_leech','venom_toad','chained_wraith','tomb_scarab','ash_vulture','frost_mite','tide_eel','salt_amphibian','ember_mite','void_larva']
atlas=Image.open(OUT/'monsters.png').convert('RGBA')
order=list(SPECS)
for name in NAMES:
    idx=order.index(name)
    for f in range(4):
        n=idx*4+f
        atlas.paste(draw(name,SPECS[name],idx,f),(n%8*96,n//8*96))
# Additional individual boss silhouettes over the original high-detail
# body art. The ornaments follow the feet/anchor and vary with the frame.
def boss_identity(sprite,name,f):
    d=ImageDraw.Draw(sprite);pts=sprite.getbbox()
    if pts is None:return sprite
    left,top,right,bottom=pts;cx=(left+right)//2
    base,deep,mid,hi,glow=creature_colors(SPECS[name],name)
    phase=[0,1,-1,2][f]
    if name in ['night_dragon','beast_king','frost_drake','ember_empress','leviathan']:
        # Crown, fin and wing morphology unique to these bosses.
        if name=='night_dragon':
            for x in range(left+8,cx+3,8):
                y=max(5,top+10+(x-left)//5)
                p(d,[(x-4,y+6),(x,y-8-phase),(x+5,y+5)],'#46345c')
                l(d,[(x,y-6),(x+1,y+2)],'#d19fe3')
        elif name=='frost_drake':
            for x in [cx-10,cx,cx+10]:
                y=max(5,top+9+abs(x-cx)//2)
                p(d,[(x-5,y+10),(x,y-5),(x+6,y+8)],'#acd9e5')
                l(d,[(x,y-4),(x-1,y+7)],'#e5f9f7')
        elif name=='leviathan':
            p(d,[(left+3,bottom-23),(left-1,bottom-7),(left+17,bottom-18),(left+26,bottom-11),(left+22,bottom-30)],base)
            l(d,[(left+1,bottom-8),(left+16,bottom-20),(left+25,bottom-11)],'#b2e8db',2)
            for x in [cx-4,cx+7]:p(d,[(x,bottom-27),(x+7,bottom-38),(x+11,bottom-25)],'#78cbbf')
        elif name=='beast_king':
            for x in [cx+6,cx+14,cx+21]:
                y=top+11+abs(x-cx-10)//2
                p(d,[(x-5,y+14),(x,y-6),(x+6,y+12)],'#bd796f')
                l(d,[(x,y-3),(x,y+8)],'#f2bd86',2)
        else:
            for k in range(3):
                x=cx+4+k*8;y=top+11+k*3
                p(d,[(x-5,y+8),(x-2,y-7-phase),(x+3,y-1),(x+6,y+10)],'#e09453')
                l(d,[(x,y-4),(x+1,y+5)],'#ffe0a0',2)
    elif name in ['winter_titan','magma_colossus','colossus','glacial_colossus','saffron_sentinel','star_sentry']:
        if name in ['winter_titan','glacial_colossus']:
            for x in [left+12,cx-10,cx+11,right-12]:
                y=top+15+abs(x-cx)//4
                p(d,[(x-5,y+13),(x-2,y-8),(x+5,y+3),(x+7,y+12)],'#9cc7d7')
                l(d,[(x-2,y-6),(x,y+7)],'#daeff0',2)
        elif name=='magma_colossus':
            for x in [left+13,right-13]:
                y=top+15
                p(d,[(x-7,y+6),(x-6,y-7),(x-2,y-14-phase),(x+1,y-3),(x+6,y-8),(x+7,y+7)],'#d46c43')
                l(d,[(x-3,y+5),(x-2,y-7),(x+2,y+1)],'#ffd08b',2)
        elif name=='colossus':
            for side in [-1,1]:
                x=cx+side*18;y=top+20
                p(d,[(x-6,y+13),(x-7,y-1),(x,y-8),(x+7,y-1),(x+6,y+13)],'#ac8b61')
                l(d,[(x-6,y),(x,y-6),(x+6,y)],'#e3cca3',2)
        else:
            cy=bottom-28
            p(d,[(cx,cy-12),(cx+9,cy),(cx,cy+12),(cx-9,cy)],deep)
            p(d,[(cx,cy-8),(cx+5,cy),(cx,cy+8),(cx-5,cy)],glow)
            if name=='star_sentry':
                l(d,[(cx-10,cy),(cx+10,cy)],hi,2);l(d,[(cx,cy-14),(cx,cy+14)],hi,2)
    elif name in ['conclave_oracle','eclipse_lord','sepulcher_lord','undead_lich']:
        y=max(4,top+6)
        if name=='conclave_oracle':
            e(d,(cx-15,y-3,cx+15,y+16),None,'#d9c48d')
            for x in [cx-15,cx,cx+15]:p(d,[(x,y-4),(x+2,y),(x,y+4),(x-2,y)],'#e9e1b2')
        elif name=='eclipse_lord':
            p(d,[(cx-15,y+13),(cx-20,y-4),(cx-6,y+5),(cx,y-3),(cx+6,y+5),(cx+20,y-4),(cx+15,y+13)],'#77517d')
            l(d,[(cx-16,y),(cx-6,y+7),(cx,y),(cx+6,y+7),(cx+16,y)],'#d4a5d2',2)
        elif name=='sepulcher_lord':
            for x in [cx-12,cx+12]:p(d,[(x-5,y+16),(x-7,y-3),(x+7,y+7),(x+4,y+16)],'#a09d96')
        else:
            p(d,[(cx-14,y+13),(cx-16,y-4),(cx-5,y+3),(cx,y-7),(cx+5,y+3),(cx+16,y-4),(cx+14,y+13)],'#baa16d')
            l(d,[(cx-13,y+2),(cx-5,y+5),(cx,y-3),(cx+5,y+5),(cx+13,y+2)],'#e7d59f',2)
    return sprite
BOSSES=['night_dragon','beast_king','frost_drake','ember_empress','leviathan','winter_titan','magma_colossus','colossus','glacial_colossus','saffron_sentinel','star_sentry','conclave_oracle','eclipse_lord','sepulcher_lord','undead_lich']
# Source body frames are regenerated from the previous authored functions so
# repeated execution never accumulates decorations.
from evolve_visual_art import dragon,golem,humanoid
for name in BOSSES:
    idx=order.index(name);spec=SPECS[name]
    for f in range(4):
        fn=dragon if spec.get('art')=='dragon' else (golem if spec.get('art')=='golem' or name=='colossus' else None)
        sprite=fn(name,spec,idx,f) if fn else humanoid(name,spec,idx,f,'mage')
        n=idx*4+f;atlas.paste(anchor(boss_identity(sprite,name,f),90,69),(n%8*96,n//8*96))
atlas.save(OUT/'monsters.png',optimize=True)
print(f"{len(NAMES)} species redrawn, {len(BOSSES)} individual boss silhouettes, {4*(len(NAMES)+len(BOSSES))} upgraded poses")
