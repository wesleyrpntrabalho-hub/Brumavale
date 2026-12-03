"""Deterministic authored story content, original races, and NPC placement.
Run after expand_world.py if changing region geometry.
"""
from pathlib import Path
import json, collections
ROOT=Path(__file__).resolve().parents[1]
src=(ROOT/'game/content.gd').read_text()
def read(name):return json.JSONDecoder().raw_decode(src.split('const '+name+' = ',1)[1])[0]
maps=read('BASE_MAPS')
extra=json.JSONDecoder().raw_decode((ROOT/'game/expanded_world.gd').read_text().split('const REGIONS = ',1)[1])[0]
races={
'human':{'name':'Humano','symbol':'◇','description':'Versátil, sem fraqueza elemental. +1 em todos os testes sociais.', 'checks':{'presence':1,'lore':1,'survival':1},'resists':{},'color':'#dbc39c'},
'sylvan':{'name':'Silvano','symbol':'♣','description':'Povo dos bosques: passos 10% mais rápidos, +12% contra veneno, −8% contra fogo. +3 Sobrevivência.','move':0.90,'resists':{'poison':0.12,'fire':-0.08},'checks':{'survival':3},'color':'#9fd795'},
'forgekin':{'name':'Pétreo','symbol':'◆','description':'Filhos da pedra: +2 defesa, +15% contra fogo; passos 8% mais demorados. +3 Saber.','defense':2,'move':1.08,'resists':{'fire':0.15},'checks':{'lore':3},'color':'#dbad7b'},
'veiled':{'name':'Velado','symbol':'☾','description':'Nascidos na penumbra: +4% crítico, +12% contra sombra, −10% contra luz. +3 Presença.','crit':0.04,'resists':{'shadow':0.12,'light':-0.10},'checks':{'presence':3},'color':'#d7a7e6'},
'tideborn':{'name':'Mareano','symbol':'≈','description':'Herdeiros das marés: +12% contra gelo, −10% contra raio, +1 peixe coletado. +3 Sobrevivência.','fish':1,'resists':{'ice':0.12,'lightning':-0.10},'checks':{'survival':3},'color':'#88dada'},
'astral':{'name':'Astral','symbol':'✦','description':'Viajantes celestes: +1 mana/s fora de combate, +10% contra raio, −1 defesa. +3 Saber.','regen':1,'defense':-1,'resists':{'lightning':0.10},'checks':{'lore':3},'color':'#ead795'},
}
# Quest: location, NPC, race, name, introduction; negotiated task (item or
# marker); combat species and exact region; distinct outcomes and rewards.
data=[
('village','Iria, a Coletora','sylvan','O remédio da névoa','Uma família ficou doente após colher ervas perto da mina. Iria quer cuidar deles sem espalhar pânico.','herb',3,'cave','rat',4,'survival','Levar ervas para o remédio','Eliminar os ratos da mina','As famílias receberam o remédio; Iria abre as portas de casa a você.','O caminho para buscar ervas ficou mais seguro, mas os doentes ainda precisam de cuidados.'),
('cave','Doran, o Mineiro','forgekin','O veio perdido','Um grupo de mineiros abandonou a galeria quando as sentinelas despertaram. Doran precisa decidir se vale a pena voltar.', 'copper',4,'cave','sentinel',3,'lore','Examinar amostras do minério','Derrubar as sentinelas','O veio foi identificado sem despertar outras criaturas.','Os mineiros retomaram a galeria à força.'),
('forest','Nim, a Batedora','sylvan','O ninho e a lâmina','Caçadores suspeitam que os lobos estão protegendo uma cria. Nim pede uma solução que não destrua o bosque.','marker',1,'forest','wolf',5,'survival','Mapear a trilha e afastar as famílias','Caçar os lobos agressivos','As famílias mudaram a rota; o ninho permaneceu intacto.','A trilha ficou segura, mas Nim lamenta que o bando tenha sido desfeito.'),
('ruins','Selka, a Copista','astral','O juramento apagado','Um texto antigo pode revelar por que Valdren caiu. Há partidários que preferem destruir as guardas rúnicas.','marker',1,'ruins','runeguard',4,'lore','Registrar o claustro e salvar a história','Romper os vigias rúnicos','A copista recuperou uma parte do juramento dos reis.','A passagem foi desobstruída; parte da memória de pedra foi perdida.'),
('crypt','Oren, o Vigia','veiled','As urnas sem nome','Oren promete proteger os restos mortais. As sombras rondam a cripta e ameaçam os peregrinos.','rune_light',2,'crypt','shade',5,'presence','Oferecer luz para o rito','Combater as sombras','O rito devolveu nome aos esquecidos.','A cripta se tornou mais quieta graças à sua caçada.'),
('marsh','Mira, a Curandeira','tideborn','A água amarga','O pântano está contaminado. Mira procura ingredientes para um filtro; aldeões querem eliminar as criaturas.','herb',5,'marsh','bog',5,'survival','Preparar o filtro de ervas','Expulsar as criaturas do brejo','Os viajantes agora têm água tratada.','A travessia ficou menos perigosa, mas o filtro ainda será construído.'),
('harbor','Tessa, a Cartógrafa','tideborn','O mapa dos náufragos','Tessa ouviu relatos de pescadores desaparecidos e quer encontrar um caminho pela costa.','fish',5,'marsh','spider',5,'presence','Ajudar os pescadores com provisões','Limpar a rota do pântano','Os pescadores compartilham pistas e rotas seguras.','A rota comercial voltou a funcionar.'),
('mountains','Bram, o Vigia','forgekin','Quando a neve cai','A neve bloqueou a passagem dos viajantes. Bram pede suprimentos ou ajuda na patrulha.','wood',6,'mountains','frost_wolf',5,'survival','Entregar lenha aos abrigos','Patrulhar a neve','Os viajantes encontraram abrigo e calor.','Os lobos foram afastados da passagem.'),
('desert','Sahra, a Errante','human','A última caravana','Uma caravana abandonou sua carga. Sahra busca água e ferramentas para reorganizar a travessia.','iron_ore',4,'desert','raider',6,'presence','Fornecer minério para reparar a caravana','Enfrentar os saqueadores','A caravana retomou a jornada com apoio dos viajantes.','Os saqueadores perderam o controle da estrada.'),
('underrealm','Neral, o Fundidor','forgekin','O fogo da forja','Ferramentas antigas foram esquecidas no Reino Subterrâneo. A forja precisa de material para voltar a funcionar.','silver_ore',3,'underrealm','deep_knight',5,'lore','Restaurar a forja com prata','Enfrentar os cavaleiros profundos','A forja voltou a produzir peças de proteção.','Os cavaleiros foram afastados das ferramentas antigas.'),
('isles','Yara, a Faroleira','tideborn','Um sinal na costa','O farol apagou e os pescadores se perderam. Yara quer reconstruir a luz ou limpar a costa dos piratas.','torch',5,'isles','pirate',6,'survival','Reabastecer os faróis','Caçar os corsários','Os faróis voltaram a orientar embarcações.','Os corsários perderam suas rotas de ataque.'),
('capital','Lys, a Mediadora','human','O pacto dos artesãos','As guildas disputam os materiais das oficinas. Lys busca um acordo antes que a disputa afete a cidade.','oak',4,'underrealm','crystal_crawler',6,'presence','Negociar suprimentos para a guilda','Abrir uma nova rota de minério','As guildas assinaram um acordo de ajuda mútua.','A nova rota de mineração reduziu a escassez.'),
('frosthold','Aven, o Intérprete','astral','A voz sob o gelo','Runas geladas começam a falar em sonhos. Aven precisa de energia para estudá-las ou proteção contra os guardas.','rune_fire',3,'frosthold','ice_golem',5,'lore','Estudar as runas com brasas','Quebrar os golens de gelo','O intérprete preservou os registros das vozes.','Os corredores se tornaram mais seguros.'),
('sanctuary','Oria, a Cantora','astral','A canção interrompida','Os ecos tornaram a música do santuário perigosa. Oria procura compreender a ressonância.','marker',1,'sanctuary','echo_sprite',6,'lore','Mapear o pórtico e a ressonância','Silenciar os ecos hostis','A canção voltou a ser compreendida.','A música ficou silenciosa e o salão voltou a ser acessível.'),
('eclipse','Vesper, o Exilado','veiled','O preço da sombra','Vesper quer reunir fragmentos de luz para proteger os exilados. Alguns pedem vingança contra os magos.','rune_light',4,'eclipse','eclipse_mage',6,'presence','Levar runas para um novo abrigo','Enfrentar os magos do Eclipse','Os exilados encontraram refúgio sem iniciar outra guerra.','A queda dos magos permitiu aos exilados respirar.'),
('citadel','Rhoan, o Cronista','human','O último estandarte','Rhoan quer registrar os nomes dos sobreviventes da cidadela antes que desapareçam.','marker',1,'citadel','abyss_guard',6,'lore','Registrar o bastião e sua história','Enfrentar os guardas do abismo','Os nomes serão lembrados no registro do Vale.','O acesso ao bastião foi reconquistado.'),
('volcano','Kaia, a Peregrina','forgekin','O coração da cinza','Kaia encontrou lembranças de uma antiga forja nas cinzas. Ela pede proteção contra a fúria das criaturas.','star_ore',4,'volcano','ember_golem',6,'survival','Restaurar o símbolo da forja','Derrotar os golens de brasa','O símbolo da forja foi restaurado e os peregrinos voltaram.','As encostas ficaram mais seguras para peregrinos.'),
]
quests={};npcs={}
block='~T^HWD#Fbocx'
for row in data:
 k,name,race,title,intro,item,num,kill_map,enemy,kill_count,check,aidtitle,actiontitle,ending_aid,ending_action=row
 m=maps[k];e=extra[k];w,h=e['width'],e['height'];tiles=e['tiles']
 taken={(a['x'],a['y']) for a in m['npcs']+m['enemies']+m['resources']+m['exits']+m.get('features',[])+e['features']+e['enemies']+e['resources']}
 banned=set(taken)|{(m['start']['x'],m['start']['y'])}
 for other in maps.values():
  for gate in other['exits']+other.get('features',[]):
   if gate.get('to')==k:banned.add((gate['spawn']['x'],gate['spawn']['y']))
 start=(m['start']['x'],m['start']['y'])
 q=collections.deque([start]);seen={start}
 while q:
  x,y=q.popleft()
  for dx,dy in [(0,1),(0,-1),(1,0),(-1,0)]:
   a,b=x+dx,y+dy
   if 0<=a<w and 0<=b<h and (a,b) not in seen and tiles[b][a] not in block and (a,b) not in {(g['x'],g['y']) for g in m['exits']+m['npcs']}:
    seen.add((a,b));q.append((a,b))
 focus=(start[0]+4,start[1]+3)
 candidates=[(x,y) for x,y in seen if 2<=x<m['width']-2 and 2<=y<m['height']-2 and (x,y) not in banned and sum(tiles[y+dy][x+dx] not in block and (x+dx,y+dy) not in banned for dx,dy in [(0,1),(0,-1),(1,0),(-1,0)])>=3 and all(abs(x-a)+abs(y-b)>=2 for a,b in taken)]
 if not candidates: raise RuntimeError(k)
 x,y=min(candidates,key=lambda p:(abs(p[0]-focus[0])+abs(p[1]-focus[1]),p[1],p[0]))
 id='story_'+k
 npcs[k]=[{'id':id,'name':name,'kind':'story','race':race,'x':x,'y':y}]
 tier=m['loot_tier'];lv=max(1,m['min_level']-1)
 task={'kind':'survey','marker':extra[k]['zones'][0]['marker'],'map':k} if item=='marker' else {'kind':'deliver','item':item,'count':num}
 quests[id]={'map':k,'npc':id,'title':title,'intro':intro,'level':lv,'race':race,'check':check,'dc':min(17,10+tier),'region':k if k in ('village','harbor','capital') else ('village' if tier<=2 else ('harbor' if tier<=5 else 'capital')),
 'aid':{'title':aidtitle,'task':task,'ending':ending_aid,'gold':18+tier*13,'xp':30+tier*36,'rep':5,'reward':'health' if tier<=2 else 'greater_health'},
 'action':{'title':actiontitle,'task':{'kind':'hunt','map':kill_map,'species':enemy,'count':kill_count},'ending':ending_action,'gold':30+tier*18,'xp':40+tier*42,'rep':3,'reward':'rune_fire' if tier<=2 else 'rune_ward'}}
shops={
'merchant':{'region':'village','title':'Armazém do Vale','specialty':['torch','rope','shovel','health','mana'],'factor':1.0,'stock':['living_ring']},
'harbor_merchant':{'region':'harbor','title':'Casa das Marés','specialty':['greater_health','greater_mana','antidote','rune_ice','rune_lightning'],'factor':0.90,'stock':['living_boots','tide_tonic']},
'capital_merchant':{'region':'capital','title':'Empório da Aurora','specialty':['rune_fire','rune_ice','rune_lightning','rune_poison','rune_light','rune_shadow','rune_ward'],'factor':0.88,'stock':['living_helm','aurora_tonic']},
}
affixes={
'keen':{'name':'Afiado','stat':'crit','values':[0.015,0.025,0.04],'slots':['weapon','ring','accessory']},
'vampiric':{'name':'Vital','stat':'leech','values':[0.02,0.035,0.05],'slots':['weapon','ring','accessory']},
'strong':{'name':'Potente','stat':'attack','values':[2,4,6],'slots':['weapon','ring','accessory']},
'sturdy':{'name':'Robusto','stat':'defense','values':[1,2,4],'slots':['armor','head','legs','boots','shield','accessory','ring']},
'fireward':{'name':'da Brasa','stat':'fire','values':[0.04,0.07,0.10],'slots':['armor','head','legs','boots','shield','ring','accessory']},
'iceward':{'name':'da Geada','stat':'ice','values':[0.04,0.07,0.10],'slots':['armor','head','legs','boots','shield','ring','accessory']},
'shadowward':{'name':'da Penumbra','stat':'shadow','values':[0.04,0.07,0.10],'slots':['armor','head','legs','boots','shield','ring','accessory']},
'stormward':{'name':'do Trovão','stat':'lightning','values':[0.04,0.07,0.10],'slots':['armor','head','legs','boots','shield','ring','accessory']},
'venomward':{'name':'do Antídoto','stat':'poison','values':[0.04,0.07,0.10],'slots':['armor','head','legs','boots','shield','ring','accessory']},
'lightward':{'name':'do Alvorecer','stat':'light','values':[0.04,0.07,0.10],'slots':['armor','head','legs','boots','shield','ring','accessory']},
}
# One rare respawn candidate per hostile region; existing IDs and HP remain.
rare={}
for k,m in maps.items():
 if not m['enemies']:continue
 candidates=[s for s in extra[k]['enemies'] if s['id']==f'frontier-{k}-mob-5-1']
 assert len(candidates)==1
 rare[candidates[0]['id']]={'map':k,'name':'Errante '+m['name'],'loot':['rare_wanderer_ring','rare_wanderer_amulet','rare_wanderer_blade'][min(2,(m['loot_tier']-1)//3)],'chance':0.10}
# One concealed action/treasure event per region. Placed in an existing sector
# away from all previous objects, deterministic and accessible from anchor.
secrets={}
riddles=[
 ('Cresço quando me alimentam com lenha e desapareço com água. Quem sou?',['Vento','Fogo','Pedra'],1),
 ('Viajo sem pés, levo o barco e beijo a margem. Quem sou?',['Água','Cinza','Areia'],0),
 ('Guardo a voz depois que a boca se cala. Quem sou?',['Raiz','Tocha','Eco'],2),
 ('Cub ro o chão de branco, derreto ao calor e nasço do frio. Quem sou?'.replace('Cub ro','Cubro'),['Neve','Sal','Brasa'],0),
 ('Nasço quando uma luz encontra um obstáculo, mas não posso ser tocada. Quem sou?',['Névoa','Sombra','Ferro'],1),
 ('Quando me enterram, posso crescer; quando me queimam, não volto. Quem sou?',['Cristal','Corda','Semente'],2),
 ('Não tenho voz, mas levo notícias de um porto a outro, seladas com cera. Quem sou?',['Carta','Âncora','Sino'],0),
 ('Sou uma muralha de grãos que o vento constrói e desfaz. Quem sou?',['Rocha','Duna','Rio'],1),
 ('Vivo preso ao teto de uma caverna, cresço gota a gota e aponto para baixo. Quem sou?',['Raiz','Estrela','Estalactite'],2),
 ('Não tenho pernas, mas guio o marinheiro: minha agulha busca o norte. Quem sou?',['Bússola','Lanterna','Remo'],0),
 ('Quanto mais alto subo, mais frio sinto, mas nunca dou um passo. Quem sou?',['Fornalha','Montanha','Semente'],1),
 ('Tenho dentes, mas não mordo; giro para abrir uma fechadura. Quem sou?',['Pente','Serra','Chave'],2),
 ('Surjo entre a luz do sol e a sombra da terra, e escureço o rosto da lua. Quem sou?',['Eclipse','Cometa','Aurora'],0),
 ('Defendo a entrada sem espada; uma ponte me vence quando é baixada. Quem sou?',['Muralha','Fosso','Porta'],1),
 ('Sou água que o frio tornou sólida; o calor me devolve ao rio. Quem sou?',['Vapor','Pedra','Gelo'],2),
 ('Quanto mais cera perco, mais luz ofereço ao viajante. Quem sou?',['Vela','Espelho','Chave'],0),
 ('Sou pedra derretida que corre e, ao esfriar, faço chão novo. Quem sou?',['Areia','Lava','Neve'],1),
 ('Abro meus braços à chuva e ao sol; abaixo de mim a família se abriga. Quem sou?',['Ponte','Farol','Telhado'],2),
 ('Prendi uma folha há muito tempo e guardo sua lembrança em resina dourada. Quem sou?',['Âmbar','Ferro','Carvão'],0),
 ('Bebo do lago sem boca e sustento a árvore sem mãos. Quem sou?',['Nuvem','Raiz','Lua'],1),
 ('Tenho argolas, firmeza e muitos elos; seguro o portão sem ser pedra. Quem sou?',['Fivela','Corda','Corrente'],2),
 ('Tenho folhas e lombada, mas não cresço no bosque. Quem sou?',['Livro','Planta','Escudo'],0),
 ('Aproximo os astros com vidro e metal, sem subir ao céu. Quem sou?',['Relógio','Luneta','Pássaro'],1),
 ('Sobe e desce o mar ao meu ritmo, embora eu esteja longe no céu. Quem sou?',['Vento','Sol','Lua'],2),
 ('Bebo a chuva por cima e guardo água em meu ventre de pedra. Quem sou?',['Cisterna','Forja','Celeiro'],0),
 ('Fui parte de um guerreiro e descanso branco sob a terra. Quem sou?',['Elmo','Osso','Fivela'],1),
 ('Quanto mais tiro de dentro de mim, maior fico. Quem sou?',['Tesouro','Barril','Buraco'],2),
 ('Caminho sobre a neve sem pernas: o vento me levanta e me espalha. Quem sou?',['Floco','Tocha','Martelo'],0),
 ('Não tenho vida, mas conto o tempo conforme a areia passa por minha cintura. Quem sou?',['Mapa','Ampulheta','Anel'],1)]
for index,(k,m) in enumerate(maps.items()):
 e=extra[k];w=e['width'];h=e['height'];tiles=e['tiles'];anchor=e['zones'][2]['center']
 taken={(a['x'],a['y']) for a in m['npcs']+m['enemies']+m['resources']+m['exits']+m.get('features',[])+e['features']+e['enemies']+e['resources']+npcs.get(k,[])}
 origin=(anchor['x'],anchor['y']);seen={origin};q=collections.deque([origin])
 while q:
  x,y=q.popleft()
  for dx,dy in [(0,1),(0,-1),(1,0),(-1,0)]:
   a,b=x+dx,y+dy
   if 0<=a<w and m['height']<=b<h and a<m['width'] and (a,b) not in seen and tiles[b][a] not in block:seen.add((a,b));q.append((a,b))
 candidates=[p for p in seen if p not in taken and 4<=abs(p[0]-origin[0])+abs(p[1]-origin[1])<=14 and all(abs(p[0]-a)+abs(p[1]-b)>=2 for a,b in taken)]
 if not candidates: candidates=[p for p in seen if p not in taken and all(abs(p[0]-a)+abs(p[1]-b)>=2 for a,b in taken)]
 x,y=max(candidates,key=lambda p:(abs(p[0]-origin[0])+abs(p[1]-origin[1]),-p[1],-p[0]))
 question,answers,correct=riddles[index%len(riddles)]
 secrets[k]={'question':question,'answers':answers,'correct':correct,'id':'buried-'+k,'kind':'buried','name':'Tesouro enterrado','x':x,'y':y,'secret':True,'gold':12+m['loot_tier']*9,'xp':16+m['loot_tier']*7,'items':{'rune_fragment':m['loot_tier'],'health' if m['loot_tier']<3 else 'greater_health':1}}
# Data only; model and UI share same source.
lines=['extends RefCounted','## Conteúdo original de Mundo Vivo. Gerado por tools/build_living_world.py.']
for key,value in [('RACES',races),('QUESTS',quests),('NPCS',npcs),('SHOPS',shops),('AFFIXES',affixes),('RARE',rare),('SECRETS',secrets)]:
 lines.append('const '+key+' = '+json.dumps(value,ensure_ascii=False,indent='\t'))
(ROOT/'game/living_world.gd').write_text('\n\n'.join(lines)+'\n')
print('races',len(races),'stories',len(quests),'rare',len(rare),'buried secrets',len(secrets))
