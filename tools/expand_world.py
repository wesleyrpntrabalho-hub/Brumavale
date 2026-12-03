"""Compile permanent contiguous additions to Brumavale's original map grids.
The 1.6 grids remain untouched in BASE_MAPS; generated data is deterministic.
No new map ID, city, or exit is created. Existing coordinates never move.
"""
from pathlib import Path
import json, math, random, hashlib, collections

ROOT=Path(__file__).resolve().parents[1]
source=(ROOT/'game/content.gd').read_text()
read=lambda name:json.JSONDecoder().raw_decode(source.split(f'const {name} = ',1)[1])[0]
base=read('BASE_MAPS')
enemies=read('ENEMY_TYPES')
BLOCK='~T^HWD#Fbocx'
# Each ordered entry is the name of a different subregion, not a new loading screen.
NAMES={
'village':['Pomares do Leste','Campos da Colheita','Jardim da Fonte','Estrada dos Moinhos','Bosque dos Viajantes'],
'cave':['Galerias do Cobre','Salão dos Fungos','Veios Esquecidos','Lago dos Ecos','Câmara de Quartzo'],
'forest':['Vale das Samambaias','Bosque das Corujas','Clareira dos Caçadores','Trilha dos Espinhos','Árvore Ancestral'],
'ruins':['Claustro Partido','Salão dos Juramentos','Jardim de Pedra','Biblioteca Caída','Átrio dos Reis'],
'crypt':['Catacumbas do Silêncio','Cripta dos Vigias','Corredor das Velas','Salão das Urnas','Mausoléu do Crepúsculo'],
'marsh':['Brejo das Garças','Lagoa da Névoa','Trilha das Raízes','Ilhota dos Juncos','Charco da Serpente'],
'harbor':['Cais do Leste','Baía das Conchas','Armazéns da Maré','Praia dos Faróis','Jardim das Âncoras'],
'desert':['Dunas Sussurrantes','Oásis das Pedras','Cânion de Cinza','Caravançarai Caído','Vale dos Ossos'],
'underrealm':['Vazios de Ametista','Salão de Estalactites','Estrada Profunda','Lago das Gemas','Forja Abandonada'],
'isles':['Costa dos Corais','Ilhota do Náufrago','Penhasco do Sal','Baía de Pedra','Fortim dos Corsários'],
'mountains':['Passo dos Ventos','Picos da Geada','Vale dos Pinheiros','Ravina da Prata','Circo Glacial'],
'capital':['Jardins da Aurora','Distrito dos Artesãos','Parque das Fontes','Avenida dos Sinos','Mirante do Sol'],
'eclipse':['Ermo da Lua','Fenda do Crepúsculo','Estrada do Vazio','Salão da Penumbra','Círculo das Sombras'],
'citadel':['Bastião do Leste','Pátio dos Guardas','Muralha Interior','Galeria dos Estandartes','Trono Desfeito'],
'frosthold':['Câmara dos Cristais','Salão da Neve Eterna','Fenda Gélida','Gruta do Vento','Templo do Inverno'],
'sanctuary':['Pórtico dos Ecos','Câmara do Canto','Altar das Ondas','Jardim Mineral','Salão da Ressonância'],
'volcano':['Encosta das Brasas','Gruta de Obsidiana','Fissura da Cinza','Forja de Lava','Coração de Ignivar'],
'home':['Pomar Particular','Trilha das Abelhas','Bosque do Descanso','Lago da Horta','Mirante do Refúgio'],
'amber_galleries':['Veio Dourado','Gruta das Resinas','Câmara do Âmbar','Ninho dos Besouros','Galeria da Lanterna'],
'root_lake':['Margem das Raízes','Gruta Alagada','Passo dos Juncos','Câmara das Correntes','Lago do Guardião'],
'root_vault':['Túnel dos Cipós','Raízes Petrificadas','Vestíbulo Verde','Câmara do Húmus','Coração das Raízes'],
'valdren_library':['Arquivo dos Mapas','Estantes do Norte','Sala dos Escribas','Acervo Proibido','Biblioteca das Estrelas'],
'valdren_observatory':['Galeria Solar','Salão dos Cometas','Câmara Lunar','Passadiço Celeste','Cúpula das Constelações'],
'tide_tunnel':['Galeria das Conchas','Poço da Maré','Canal de Pedra','Câmara das Âncoras','Túnel do Abismo'],
'aurora_cistern':['Reservatório do Leste','Condutos Antigos','Câmara das Fontes','Galeria dos Tanques','Poço da Aurora'],
'eclipse_ossuary':['Salão dos Crânios','Galeria dos Mortos','Altar das Cinzas','Câmara dos Lacres','Ossadas do Silêncio'],
'eclipse_vault':['Câmara dos Sarcófagos','Corredor das Máscaras','Abóbada Escura','Salão dos Lacres','Santuário do Sepulcro'],
'frozen_depths':['Veios de Gelo','Caverna das Agulhas','Túnel da Geada','Salão dos Espelhos','Abismo Branco'],
'citadel_reliquary':['Galeria dos Relicários','Salão das Coroas','Câmara do Véu','Arquivo dos Selos','Santuário dos Juramentos'],
}
SECTORS=[(1,0),(2,0),(0,1),(1,1),(2,1)]
LOOT=['frontier_sword','frontier_bow','frontier_staff','frontier_shield','frontier_axe','frontier_crossbow','frontier_blade','frontier_spear']
DIRS=((0,1),(0,-1),(1,0),(-1,0))
def flood(g,start,blocked=()):
 h,w=len(g),len(g[0]); seen={start}; q=collections.deque([start]); blocked=set(blocked)
 while q:
  x,y=q.popleft()
  for dx,dy in DIRS:
   a,b=x+dx,y+dy
   if 0<=a<w and 0<=b<h and (a,b) not in seen and (a,b) not in blocked and g[b][a] not in BLOCK:
    seen.add((a,b));q.append((a,b))
 return seen
def build(k,m):
 W,H=m['width'],m['height']; w,h=W*3,H*2
 r=random.Random(int(hashlib.sha256(k.encode()).hexdigest()[:12],16))
 safe=not m['enemies']; cave=m.get('theme','cave' if k=='cave' else 'village')=='cave'
 weather=m.get('weather','clear')
 basegrid=[list(v) for v in m['tiles']]
 g=[['#' if cave else 'T']*w for _ in range(h)]
 for y,row in enumerate(basegrid):g[y][:W]=row
 occupied={(a['x'],a['y']) for listname in ['npcs','enemies','resources','features','exits'] for a in m.get(listname,[])}|{(m['start']['x'],m['start']['y'])}
 taken=set(occupied)
 # Room/trail drawing restricted to the new sectors. Existing geometry may only be
 # modified at the short, explicitly recorded portals to the extension.
 def paint(x,y,t):
  if 0<x<w-1 and 0<y<h-1 and (x>=W or y>=H):g[y][x]=t
 def blob(cx,cy,rx,ry,t,region=None):
  for y in range(cy-ry,cy+ry+1):
   for x in range(cx-rx,cx+rx+1):
    if ((x-cx)/max(rx,1))**2+((y-cy)/max(ry,1))**2<=1 and (region is None or region[0]<x<region[2] and region[1]<y<region[3]):paint(x,y,t)
 def path(a,b,rad=1,t=':',bend=True):
  x,y=a;bx,by=b
  mid=(bx,y) if bend else (x,by)
  for ex,ey in [mid,(bx,by)]:
   while (x,y)!=(ex,ey):
    for dx in range(-rad,rad+1):
     for dy in range(-rad,rad+1):paint(x+dx,y+dy,t)
    x+=(ex>x)-(ex<x);y+=(ey>y)-(ey<y)
   for dx in range(-rad,rad+1):
    for dy in range(-rad,rad+1):paint(x+dx,y+dy,t)
 centers={}; nodes={}; zones=[]
 for i,(col,row) in enumerate(SECTORS):
  x0,y0=col*W,row*H
  rect=(x0,y0,x0+W-1,y0+H-1)
  # Open countryside between natural features; underground, broad chambers and
  # looping corridors. Themes use the same original regional art.
  if not cave:
   for y in range(y0+1,y0+H-1):
    for x in range(x0+1,x0+W-1):paint(x,y,r.choice(['.','.','.','.',' ',',',',']).replace(' ','.'))
   obstacles = ['T','T','^','b','o'] if weather not in ('sand','snow','coast','rain') else {'sand':['^','^','o','b'],'snow':['T','^','^','o'],'coast':['~','~','^','T'],'rain':['~','~','T','T','^']}[weather]
   n=max(5,W*H//140)
   for j in range(n):
    cx=x0+r.randrange(4,W-4);cy=y0+r.randrange(4,H-4)
    blob(cx,cy,r.randrange(2,max(3,W//8)),r.randrange(2,max(3,H//7)),r.choice(obstacles),rect)
  # Nine anchors guide irregular regional terrain; room sizes, optional loops and
  # path shapes vary by biome and sector.
  pts=[]
  for yy in (0.22,0.50,0.78):
   for xx in (0.20,0.50,0.80):
    cx=x0+round(W*xx)+r.randint(-max(1,W//16),max(1,W//16));cy=y0+round(H*yy)+r.randint(-max(1,H//16),max(1,H//16))
    pts.append((cx,cy))
    if cave:
     rx=r.randint(max(3,W//11),max(4,W//5));ry=r.randint(max(3,H//9),max(4,H//4))
     blob(cx,cy,rx,ry,'.',rect)
     if r.random()<.65:blob(cx+r.randint(-rx//2,rx//2),cy+r.randint(-ry//2,ry//2),max(2,rx//2),max(2,ry//2),'.',rect)
     if r.random()<.42:
      dx,dy=r.choice([(-1,-1),(1,1),(1,-1),(-1,1)])
      rock='~' if k in ('root_lake','root_vault','tide_tunnel','aurora_cistern','underrealm','volcano','frozen_depths') and r.random()<.6 else ('c' if 'frost' in k or k in ('frozen_depths','underrealm','sanctuary') else 'o')
      blob(cx+dx*max(2,rx//2),cy+dy*max(2,ry//2),max(1,rx//4),max(1,ry//4),rock,rect)
    else:blob(cx,cy,3,3,'.',rect)
  # Random spanning tree with additional loops; no disconnected anchor.
  edges=[(j,j+1) for j in range(9) if j%3!=2]+[(j,j+3) for j in range(6)]
  r.shuffle(edges); parent=list(range(9)); chosen=[];rest=[]
  def root(j):
   while parent[j]!=j:j=parent[j]
   return j
  for a,b in edges:
   if root(a)!=root(b):parent[root(a)]=root(b);chosen.append((a,b))
   else:rest.append((a,b))
  chosen+=rest[:r.randint(1,len(rest))]
  urban=safe and k!='home'
  for a,b in chosen:
   p,q=pts[a],pts[b]
   # Two bends in natural trails instead of a repeated square grid.
   if not urban and r.random()<.60:
    mid=((p[0]+q[0])//2+r.randint(-2,2),(p[1]+q[1])//2+r.randint(-2,2))
    path(p,mid,1 if cave else 0,',' if cave else ':',bool(r.randrange(2)))
    path(mid,q,1 if cave else 0,',' if cave else ':',bool(r.randrange(2)))
   else:path(p,q,1,':' if not cave else ',',bool(r.randrange(2)))
  # A landmark plaza in the middle and an asymmetrical scenic feature.
  c=pts[4]; centers[(col,row)]=c; nodes[(col,row)]=pts
  blob(*c,4,3,':' if not cave else '.',rect)
  if cave:
   for cx,cy in (pts[0],pts[8]):
    for dx,dy in [(-3,-2),(3,-2),(-3,2),(3,2)]:
     paint(cx+dx,cy+dy,'c' if weather in ('snow','cave') else '!')
  else:
   if safe:
    # Orchards/gardens/market yards. Preserve the playable paths.
    for px,py in (pts[0],pts[8]):
     for dx,dy in [(-3,-2),(3,-2),(-3,2),(3,2)]:paint(px+dx,py+dy,'T' if k in ('village','home') else '!')
    if k in ('village','harbor','capital'):
     for j in range(max(1,W*H//900)):
      for attempt in range(45):
       bx=x0+r.randrange(3,W-8);by=y0+r.randrange(3,H-7)
       if all(g[yy][xx] in '.,' for yy in range(by,by+5) for xx in range(bx,bx+6)):
        for yy in range(by,by+3):
         for xx in range(bx,bx+5):paint(xx,yy,'H')
        for xx in range(bx,bx+5):paint(xx,by+3,'D' if xx==bx+2 else 'W')
        paint(bx+2,by+4,':')
        break
  zones.append({'name':NAMES[k][i],'rect':[x0,y0,W,H],'center':{'x':c[0],'y':c[1]},'marker':f'frontier-{k}-marker-{i+1}'})
 # Connect the five contiguous sectors through gaps in their shared borders.
 for col,row in SECTORS:
  for dc,dr in ((1,0),(0,1)):
   other=(col+dc,row+dr)
   if other in centers:
    p=nodes[(col,row)][5 if dc else 7]; q=nodes[other][3 if dc else 1]
    path(p,q,1,':' if not cave else ',',bool(dc))
    if not cave:
     # Open natural gaps along the old sector grid; sectors are labels,
     # not separate rooms or loading screens.
     for fraction in (.20,.50,.80):
      if dc:
       y=row*H+round(H*fraction)+r.randint(-2,2);x=(col+1)*W
       for yy in range(y-2,y+3):
        for xx in range(x-3,x+3):paint(xx,yy,'.')
      else:
       x=col*W+round(W*fraction)+r.randint(-2,2);y=(row+1)*H
       for yy in range(y-3,y+3):
        for xx in range(x-2,x+3):paint(xx,yy,'.')
 start=(m['start']['x'],m['start']['y'])
 seen=flood(basegrid,start,[(a['x'],a['y']) for a in m['exits']])
 cuts=[]
 # Open two entrances on each original boundary using the nearest reachable
 # interior tile. Avoid changing existing interactables and exit triggers.
 for side in ('east','south'):
  for fraction in (.33,.70):
   candidates=[p for p in seen if p not in occupied and (p[0]<W-1 if side=='east' else p[1]<H-1) and 2<=p[1]<=H-3 and 2<=p[0]<=W-3]
   def score(p):
    return (W-1-p[0] if side=='east' else H-1-p[1])*5+abs((p[1] if side=='east' else p[0])-fraction*(H if side=='east' else W))
   for p in sorted(candidates,key=lambda p:(score(p),p[1],p[0])):
    x,y=p
    cut=[(xx,y) for xx in range(x,W)] if side=='east' else [(x,yy) for yy in range(y,H)]
    if any(q in occupied for q in cut) or any(g[b][a] in 'HWD' for a,b in cut):continue
    for a,b in cut:
     if g[b][a] in BLOCK:
      g[b][a]=':';cuts.append([a,b])
    edge=(W,y) if side=='east' else (x,H)
    dest=nodes[(1,0)][3] if side=='east' else nodes[(0,1)][1]
    path(edge,dest,1,':' if not cave else ',',side=='east')
    break
   else:raise ValueError(f'no safe entrance {k} {side}')
 seen=flood(g,start,[(a['x'],a['y']) for a in m['exits']])
 # Avoid dead ends/overlaps; distribute spawn points across sectors.
 def choose(cx,cy,region,min_gap=2):
  x0,y0=region
  pts=[p for p in seen if x0+2<=p[0]<x0+W-2 and y0+2<=p[1]<y0+H-2 and p not in taken]
  pts.sort(key=lambda p:(abs(p[0]-cx)+abs(p[1]-cy),p[1],p[0]))
  for p in pts:
   if all(abs(p[0]-a)+abs(p[1]-b)>=min_gap for a,b in taken):
    taken.add(p);return {'x':p[0],'y':p[1]}
  raise ValueError(f'no room {k}')
 mobs=[];resources=[];features=[]
 types=list(dict.fromkeys(a['type'] for a in m['enemies'] if not enemies[a['type']].get('boss',False) and a['type'] not in ('warden','treant','colossus','eclipse_lord')))
 tier=max(1,min(4,(m['loot_tier']+1)//2))
 for i,region in enumerate(SECTORS):
  x0,y0=region[0]*W,region[1]*H; c=centers[region]
  mark=choose(*c,(x0,y0),2); zones[i]['center']=mark
  features.append({'id':zones[i]['marker'],'kind':'survey','name':zones[i]['name'],'text':f'Você encontrou {zones[i]["name"]}. Registre este marco no atlas de {m["name"]}.',**mark})
  # Moderate patrol density; multiple distinct hunting pockets, safe trails.
  if types:
   n=max(4,min(9,W*H//550+3))
   for j in range(n):
    px,py=nodes[region][[0,2,6,8,1,3,5,7,4][j]]
    pos=choose(px+r.randint(-3,3),py+r.randint(-3,3),(x0,y0),3)
    mobs.append({'id':f'frontier-{k}-mob-{i+1}-{j+1}','type':types[(j+i)%len(types)],**pos})
  kinds=['mining','herbalism'] if cave else (['fishing','herbalism','woodcutting'] if weather in ('coast','rain') or k in ('village','home','capital') else ['mining','woodcutting','herbalism'])
  for j in range(3 if W*H<1800 else 5):
   px,py=nodes[region][(j*2+i)%9]
   kind=kinds[(j+i)%len(kinds)]
   if kind=='fishing':
    banks=[(a,b) for a,b in seen if x0+3<=a<x0+W-3 and y0+3<=b<y0+H-3 and (a,b) not in taken and any(g[b+dy][a+dx]=='~' for dx,dy in DIRS) and all(abs(a-u)+abs(b-v)>=2 for u,v in taken)]
    if banks:
     px,py=min(banks,key=lambda p:(abs(p[0]-px)+abs(p[1]-py),p[1],p[0]))
     pos={'x':px,'y':py};taken.add((px,py))
    else:
     kind='herbalism';pos=choose(px,py,(x0,y0),2)
   else:pos=choose(px+r.randint(-2,2),py+r.randint(-2,2),(x0,y0),2)
   resources.append({'id':f'frontier-{k}-resource-{i+1}-{j+1}','kind':kind,'tier':tier,'amount':1+(tier>1),'cooldown':30+tier*5,**pos})
  if i in (1,3):
   pos=choose(*nodes[region][8],(x0,y0),2)
   features.append({'id':f'frontier-{k}-cache-{i}','kind':'chest','name':f'Esconderijo · {zones[i]["name"]}','secret':True,'items':{'torch':1,'health' if tier<3 else 'greater_health':1,'rune_fragment':tier},'gold':8*m['loot_tier'],'xp':12*m['loot_tier'],**pos})
 # The fifth sector contains the named elite. Does not replace quest bosses.
 region=SECTORS[-1]; bounds=(region[0]*W,region[1]*H)
 if types:
  pos=choose(*nodes[region][8],bounds,4)
  elite_id=f'frontier-{k}-elite'
  mobs.append({'id':elite_id,'type':types[-1],'elite':True,'elite_name':f'Vigia de {zones[-1]["name"]}','rare_loot':LOOT[5 if k=='eclipse' else m['loot_tier']-1],**pos})
 else:elite_id=''
 chest=choose(*nodes[region][4],bounds,2)
 reward={'id':f'frontier-{k}-treasure','kind':'chest','name':'Relíquia da fronteira','requires':[z['marker'] for z in zones],
 'items':{'rune_fragment':max(1,m['loot_tier']),'health' if tier<3 else 'greater_health':2,'mana' if tier<3 else 'greater_mana':1},'gold':25+18*m['loot_tier'],'xp':35+40*m['loot_tier'],**chest}
 if elite_id:reward['defeat']=elite_id
 features.append(reward)
 for entity in mobs+resources+features:assert (entity['x'],entity['y']) in seen,(k,entity)
 return {'width':w,'height':h,'tiles':[''.join(row) for row in g],'cuts':cuts,'zones':zones,'enemies':mobs,'resources':resources,'features':features,'survey':{'name':f'Além dos limites · {m["name"]}','treasure':reward['id'],'elite':elite_id}}
exp={k:build(k,v) for k,v in base.items()}
# One independent constant, original content remains byte-stable.
lines=['extends RefCounted','## Gerado por tools/expand_world.py. Não editar manualmente.','const REGIONS = {']
for i,(k,v) in enumerate(exp.items()):
 lines.append('\t'+json.dumps(k)+': {')
 for j,(key,value) in enumerate(v.items()):
  suffix=',' if j<len(v)-1 else ''
  if key=='tiles':lines.append('\t\t"tiles": [\n'+',\n'.join('\t\t\t'+json.dumps(row) for row in value)+'\n\t\t]'+suffix)
  else:lines.append('\t\t'+json.dumps(key)+': '+json.dumps(value,ensure_ascii=False,separators=(',',':'))+suffix)
 lines.append('\t}'+(',' if i<len(exp)-1 else ''))
lines.append('}')
(ROOT/'game/expanded_world.gd').write_text('\n'.join(lines)+'\n')
print('Maps',len(exp),'area',sum(v['width']*v['height'] for v in exp.values()),'new mobs',sum(len(v['enemies']) for v in exp.values()),'new resources',sum(len(v['resources']) for v in exp.values()),'features',sum(len(v['features']) for v in exp.values()),'cuts',sum(len(v['cuts']) for v in exp.values()))
