extends RefCounted
## The Nine Seals: optional regional ecology and encounters. Stable IDs and fixed regional HP.
const WORLD_STORY = "Durante a Era dos Selos, Valdren prendeu a Bruma em nove âncoras ligadas à natureza. Séculos depois, a cobiça dos reis provocou o Eclipse. A prisão rachou, as cidades ruíram e os antigos protetores passaram a vigiar os fragmentos. Os moradores de Brumavale sobreviveram; o destino dos selos cabe a quem quiser investigá-los. Nenhuma dessas caçadas é obrigatória."
const CHRONOLOGY = [
	{"era":"I · Antes dos Selos","text":"A Bruma não era um povo ou um exército, mas uma força que alterava matéria, memória e vida. As primeiras comunidades aprenderam a sobreviver perto de suas manifestações; nenhum registro confiável explica de onde ela veio."},
	{"era":"II · A Era de Valdren","text":"Valdren uniu estudiosos, druidas, ferreiros e navegadores. Nove âncoras foram ligadas à rocha, às raízes, às águas, aos mortos, à tempestade, ao gelo, às marés, ao fogo e à própria Bruma. Guardiões aceitaram proteger esses lugares; os selos sustentaram séculos de paz."},
	{"era":"III · A noite do Eclipse","text":"Os reis desejaram usar a energia das âncoras como arma. Os escribas advertiram a corte, mas a sincronização foi interrompida. O nono selo rachou primeiro, a capital antiga caiu e os guardiões, separados de seus juramentos, começaram a confundir proteção com destruição."},
	{"era":"IV · O refúgio do Vale","text":"Amara e outros sobreviventes reuniram famílias na Vila do Vale. A Mina do Breu e os bosques sustentaram a reconstrução. No litoral, os navegadores mantiveram rotas de abastecimento; a Vigília de Aurora reuniu a guarda e os estudiosos que restaram."},
	{"era":"V · A cidade dos artesãos","text":"O comércio voltou lentamente. Os artesãos dependem da mineração e da coleta, enquanto a estalagem recebe aventureiros e a Vigília investiga as antigas inscrições. A Bruma continua a alterar criaturas e ruínas. Você chega como viajante, não como herói predestinado: pode proteger aldeias, procurar riqueza, estudar o passado ou adentrar as profundezas."},
	{"era":"VI · Um futuro em aberto","text":"Não há certeza de que destruir um guardião repare a prisão. Nocthar promete libertação, enquanto outros protetores resistem. As nove relíquias permitem investigar essa contradição; caçar os guardiões é uma escolha, não uma obrigação para a campanha."},
]
# The entrance populations retain their original spawn IDs, species and quest
# roles. Only these weak variants change; the settlements themselves stay safe.
# Fixed, authored PV by spawn: city entrances 100/150; deeper side routes
# 180–240. The vast majority of foes keep the ordinary regional curve.
const MINION_SPAWNS = {
	"cave":{"fungo-entrada":100,"fungo-camara":150,"rato-camara":150,"fungo-norte":180,"rato-norte":200,"fungo-sul":150,"rato-sul":180,"frontier-cave-mob-1-1":150,"frontier-cave-mob-1-4":100},
	"forest":{"forest-0":100,"forest-1":150,"forest-2":150,"forest-3":200,"frontier-forest-mob-1-3":100,"frontier-forest-mob-1-2":150,"frontier-forest-mob-2-3":150,"frontier-forest-mob-4-2":100},
	"amber_galleries":{"amber_galleries_1":180,"amber_galleries_2":220},
	"root_vault":{"root_vault_1":200,"root_vault_2":240},
	"mountains":{"mountains-12":100,"mountains-13":150},
	"desert":{"desert-6":100,"desert-3":150,"desert-2":100,"desert-1":150},
	"marsh":{"marsh-12":100,"marsh-13":150,"frontier-marsh-mob-2-6":100,"frontier-marsh-mob-2-8":150},
	"underrealm":{"frontier-underrealm-mob-5-6":100,"frontier-underrealm-mob-5-9":150},
	"crypt":{"frontier-crypt-mob-4-2":150,"frontier-crypt-mob-4-1":100,"frontier-crypt-mob-2-3":100,"frontier-crypt-mob-2-1":150},
	"sanctuary":{"frontier-sanctuary-mob-4-5":100,"frontier-sanctuary-mob-4-2":150},
	"frosthold":{"frontier-frosthold-mob-2-6":100,"frontier-frosthold-mob-2-8":150},
	"eclipse":{"frontier-eclipse-mob-5-6":100,"frontier-eclipse-mob-5-9":150},
}
const RANKS = {"minion":{"name":"Minion","damage":0.40,"xp":0.35,"color":"#91ce92"},"pawn":{"name":"Peão","hp":1,"damage":1.0,"xp":1.0,"color":"#b5c7aa"},"general":{"name":"General","hp":4,"damage":2.0,"xp":2.5,"color":"#89b9e4"},"commander":{"name":"Comandante","hp":16,"damage":3.0,"xp":6.0,"color":"#d2a3ef"},"boss":{"name":"Chefe","hp":40,"damage":4.5,"xp":12.0,"color":"#eea45d"},"elite":{"name":"Elite","hp":400,"damage":6.0,"xp":35.0,"color":"#ffda80"}}
const NEW_SPECIES = ["mine_bat","cave_centipede","root_worm","crystal_larva","wild_boar","mist_crow","giant_wasp","giant_leech","venom_toad","wandering_skeleton","chained_wraith","tomb_scarab","dune_lizard","ash_vulture","glacial_fox","frost_mite","tide_eel","salt_amphibian","ember_mite","void_larva"]
const FAMILIES = {
	"caverns": {"name": "Cavernas e raízes","story": "Valdren extraiu das veias de cristal a energia dos selos. A mineração despertou uma consciência mineral. Nharok protege a primeira âncora, acreditando que toda picareta é uma ameaça.","host": "root_lake","type": "root_keeper","elite": "Nharok, Coração da Rocha","lore": "A sentinela de pedra fundiu-se à raiz ancestral quando o selo rachou. A água conduz seus pulsos e mantém adormecida a Bruma abaixo.","trophy": "Âncora da Rocha","description": "Nó de cristal pulsante"},
	"forest": {"name": "Florestas da Névoa","story": "Os primeiros druidas plantaram o segundo selo entre raízes vivas. A floresta escolheu Vyrna como protetora; a corrupção fez a matriarca confundir viajantes com invasores.","host": "forest","type": "treant","elite": "Vyrna, Matriarca dos Espinhos","lore": "Vyrna foi uma árvore guardiã. Seus espinhos preservam os nomes dos druidas mortos, e sua fúria nasce do medo de perder a última semente.","trophy": "Semente de Vyrna","description": "Semente de prata"},
	"marsh": {"name": "Pântanos","story": "O terceiro selo reteve as águas de uma cidade submersa. O rompimento soltou uma hidra que absorveu as memórias dos afogados.","host": "marsh","type": "marsh_hydra","elite": "Devorador das Águas Mortas","lore": "O monstro guarda o sino da cidade afundada. Suas cabeças repetem os avisos que ninguém ouviu naquela noite.","trophy": "Sino dos Afogados","description": "Fragmento de sino submerso"},
	"ruins": {"name": "Ruínas e necrópoles","story": "Os escribas de Valdren registraram a linguagem dos nove selos. Quando os reis tentaram usá-la como arma, os mortos despertaram para proteger o quarto selo.","host": "eclipse_vault","type": "sepulcher_lord","elite": "Aurelion, Vigia dos Nove Selos","lore": "Último arquivista real, Aurelion jurou guardar os registros do ritual. Nem a morte anulou seu juramento.","trophy": "Códice de Aurelion","description": "Página de metal gravada"},
	"desert": {"name": "Dunas e cinzas","story": "O quinto selo aprisionou uma tempestade de fogo sob as dunas. Povoados desapareceram quando comerciantes escavaram suas colunas.","host": "desert","type": "sand_wyrm","elite": "Sahrak, Rei das Dunas","lore": "Sahrak aprendeu a ouvir o selo enterrado. Defende as ruínas para impedir que a tempestade que destruiu seu ninho retorne.","trophy": "Olho das Dunas","description": "Escama vitrificada"},
	"ice": {"name": "Cordilheiras geladas","story": "A rainha do inverno ocultou o sexto selo sob o gelo. O antigo guardião congelou aldeias para que o calor não libertasse aquilo que dormia.","host": "frozen_depths","type": "glacial_colossus","elite": "Iskarn, Fome do Inverno","lore": "Iskarn mantém o gelo eterno com o próprio coração. Seu dever tornou-se obsessão; cada fonte de calor é um inimigo.","trophy": "Coração Invernal","description": "Cristal de gelo eterno"},
	"coast": {"name": "Costas e mares","story": "O sétimo selo equilibrava as marés entre o continente e as ilhas. Uma frota o roubou; o mar reclamou seus navios e ergueu uma soberana.","host": "isles","type": "leviathan","elite": "Malthera, Soberana da Maré","lore": "Malthera vigia o altar onde os capitães quebraram o juramento das águas. Ataca quem tenta tomar outra relíquia do fundo.","trophy": "Pérola da Maré","description": "Pérola com uma tempestade dentro"},
	"volcano": {"name": "Caldeiras","story": "Ferreiros de Valdren forjaram o oitavo selo em Ignivar. A primeira chama ganhou vida e preserva a forja contra os que buscam armas capazes de quebrar a prisão.","host": "volcano","type": "ember_empress","elite": "Ignaroth, Primogênito da Brasa","lore": "Ignaroth carrega nas escamas as marcas dos ferreiros. A chama ancestral o mantém vivo enquanto o último martelo estiver quente.","trophy": "Brasa Primordial","description": "Carvão inesgotável"},
	"void": {"name": "Terras da Bruma","story": "O nono selo, no centro da cidadela, foi o primeiro a falhar. A Bruma tomou os antigos protetores e os transformou em arautos de sua vontade.","host": "citadel_reliquary","type": "veil_serpent","elite": "Nocthar, Arauto da Bruma","lore": "Nocthar foi o protetor do último selo. Agora tenta convencer os outros guardiões de que abrir a prisão libertará o mundo.","trophy": "Fragmento do Nono Selo","description": "Pedra negra que sussurra"}
}
const REGIONS = {
	"auroral_reach":{"family":"ice","species":["aurora_stag","glacial_fox"],"story":"Os Clãs da Aurora preservam o farol antigo."},
	"saffron_coast":{"family":"desert","species":["saffron_sentinel","dune_lizard"],"story":"A Liga das Dunas defende as cisternas."},
	"conclave":{"family":"void","species":["conclave_oracle","void_larva"],"story":"O autômato guarda o tratado das três casas."},
	"verdant_sanctum":{"family":"forest","species":["giant_wasp","wild_boar","mist_crow"],"story":"O santuário esconde raízes antigas."},
	"ashen_catacomb":{"family":"ruins","species":["wandering_skeleton","tomb_scarab","chained_wraith"],"story":"A catacumba guarda cinzas reais."},
	"echo_grotto":{"family":"caverns","species":["mine_bat","cave_centipede","root_worm"],"story":"Mineiros registravam ecos nas paredes para encontrar o caminho de volta. A última expedição deixou uma corda junto ao lago."},
	"fracture_ways":{"family":"caverns","species":["crystal_larva","root_worm","cave_centipede"],"story":"Os veios de Valdren foram partidos durante o Eclipse. Alavancas ainda contêm parte da pressão da rocha."},
	"silent_abyss":{"family":"caverns","species":["root_worm","crystal_larva","mine_bat"],"story":"Os cartógrafos ergueram o Portão do Silêncio para retornar ao lago. Sua relíquia preserva o mecanismo da passagem."},
	"village": {"family": "safe","species": [],"story": "Brumavale nasceu do refúgio dos sobreviventes da queda de Valdren. A anciã preserva fragmentos da história."},
	"harbor": {"family": "safe","species": [],"story": "Os navegadores da Maré mantêm as últimas rotas seguras entre o Vale e as ilhas."},
	"capital": {"family": "safe","species": [],"story": "A Vigília reuniu estudiosos e guardas para impedir um novo rompimento dos selos."},
	"home": {"family": "safe","species": [],"story": "O refúgio é seu lar, longe das ameaças e dos juramentos antigos."},
	"cave": {"family": "caverns","species": ["mine_bat","rat","cave_centipede"],"story": "A mina fornecia cristais a Valdren. Morcegos e ratos ocuparam as galerias mais rasas quando os mineiros fugiram."},
	"amber_galleries": {"family": "caverns","species": ["rat","mine_bat","cave_centipede","crystal_larva"],"story": "Insetos presos no âmbar voltaram à vida com a energia das antigas escavações."},
	"root_lake": {"family": "caverns","species": ["mine_bat","root_worm","crystal_larva"],"story": "As raízes transportam a energia do primeiro selo até o lago. O coração da rocha repousa junto delas."},
	"root_vault": {"family": "caverns","species": ["mine_bat","root_worm","cave_centipede"],"story": "A câmara abastecia o bosque; túneis tomados por raízes ligam a floresta à mina."},
	"underrealm": {"family": "caverns","species": ["cave_centipede","root_worm","crystal_larva","mine_bat"],"story": "Os exploradores desceram até rochas vivas; a fauna mudou na ausência de luz."},
	"forest": {"family": "forest","species": ["wild_boar","mist_crow","giant_wasp"],"story": "As trilhas de antigos peregrinos cercam o bosque sagrado de Vyrna."},
	"marsh": {"family": "marsh","species": ["giant_leech","venom_toad"],"story": "Casas e estradas afundaram nas águas. Ainda há memória da cidade em sinos soterrados."},
	"ruins": {"family": "ruins","species": ["wandering_skeleton","rat","tomb_scarab"],"story": "As ruas de Valdren permanecem vazias de vivos, mas não de antigos soldados."},
	"valdren_library": {"family": "ruins","species": ["rat","chained_wraith","tomb_scarab"],"story": "Os escribas morreram protegendo textos. Alguns continuam acorrentados aos seus livros."},
	"valdren_observatory": {"family": "ruins","species": ["wandering_skeleton","chained_wraith","tomb_scarab"],"story": "O observatório previa eclipses para sincronizar os nove selos."},
	"sanctuary": {"family": "ruins","species": ["wandering_skeleton","chained_wraith"],"story": "Peregrinos guardavam lembranças dos que combateram a primeira Bruma."},
	"crypt": {"family": "ruins","species": ["mine_bat","wandering_skeleton","tomb_scarab"],"story": "Os mortos antigos foram sepultados sob o eclipse; as criptas atraem animais na entrada."},
	"eclipse_ossuary": {"family": "ruins","species": ["wandering_skeleton","chained_wraith","tomb_scarab"],"story": "Os ossos da guarda real foram empilhados aqui após a queda da cidade."},
	"eclipse_vault": {"family": "ruins","species": ["chained_wraith","tomb_scarab","wandering_skeleton"],"story": "O último arquivo fúnebre guarda as inscrições que Aurelion jurou defender."},
	"desert": {"family": "desert","species": ["dune_lizard","ash_vulture"],"story": "O vento revela e esconde a estrada de uma antiga caravana destruída pela tempestade."},
	"mountains": {"family": "ice","species": ["glacial_fox","frost_mite"],"story": "O caminho das caravanas passa por tocas e minas congeladas."},
	"frosthold": {"family": "ice","species": ["glacial_fox","frost_mite","mine_bat"],"story": "O mausoléu de inverno transformou-se em fortaleza para os seguidores de Iskarn."},
	"frozen_depths": {"family": "ice","species": ["frost_mite","glacial_fox"],"story": "Na geleira profunda repousa o núcleo que mantém a prisão de gelo."},
	"isles": {"family": "coast","species": ["tide_eel","salt_amphibian","ash_vulture"],"story": "As embarcações desaparecidas repousam nos recifes próximos do altar das marés."},
	"tide_tunnel": {"family": "coast","species": ["tide_eel","salt_amphibian","rat","mine_bat"],"story": "As galerias inundáveis serviram de rota clandestina aos mercadores da costa."},
	"aurora_cistern": {"family": "coast","species": ["tide_eel","salt_amphibian","rat"],"story": "Os aquedutos da Vigília reaproveitaram as comportas construídas pelos antigos."},
	"volcano": {"family": "volcano","species": ["ember_mite","dune_lizard"],"story": "Os ácaros alimentam-se das brasas da forja abandonada, sob as escamas de Ignaroth."},
	"eclipse": {"family": "void","species": ["void_larva","chained_wraith"],"story": "As primeiras fissuras transformaram aldeias e campos em terra desolada."},
	"citadel": {"family": "void","species": ["void_larva","chained_wraith"],"story": "A guarda real tentou fechar a fortaleza por dentro, mas a Bruma tomou seus juramentos."},
	"citadel_reliquary": {"family": "void","species": ["void_larva","chained_wraith"],"story": "Aqui se guardava o selo final. O arauto vigia o que resta da prisão."}
}

const BLOCKED = "~T^HWD#Fbocx"
const STEPS = [Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT]

static func base_hp(map: Dictionary) -> int:
	# A fixed regional curve (no scaling to the player's experience).
	var depth: int = maxi(0,int(map.min_level)-2)
	return 400 + 32*depth + roundi(0.55*depth*depth)

# Stored v11 limits are part of the migration contract.
static func v11_base_hp(map: Dictionary) -> int:
	return 200 + maxi(0,int(map.min_level)-4)*18

static func spawn_rank(spawn: Dictionary, spec: Dictionary) -> String:
	var rank:String=str(spawn.get("rank","watch" if spawn.get("elite",false) else ("story" if legacy_boss(spawn.type,spec) else "pawn")))
	if rank=="pawn" and not spawn.get("optional_encounter",false):
		for entries in MINION_SPAWNS.values():
			if entries.has(spawn.get("id","")):return "minion"
	return rank

static func minion_hp(map:Dictionary,spawn:Dictionary)->int:
	return int(MINION_SPAWNS.get(map.id,{}).get(spawn.id,0))

static func spawn_hp(map: Dictionary, spawn: Dictionary, spec: Dictionary) -> int:
	if spawn_rank(spawn,spec)=="minion": return minion_hp(map,spawn)
	return previous_spawn_hp(map,spawn,spec)

# v14 saves created before 1.64 used the ordinary pawn curve at these IDs.
static func previous_spawn_hp(map:Dictionary,spawn:Dictionary,spec:Dictionary)->int:
	var rank: String = spawn_rank(spawn,spec)
	if rank=="minion":rank="pawn"
	var base: int = int(map.pawn_hp)
	if spawn.get("optional_encounter",false): return base*int(RANKS[rank].hp)
	match rank:
		"watch": return maxi(base*int(RANKS.commander.hp),roundi(float(spec.hp)*3.0))
		"story": return maxi(base*3,roundi(float(spec.hp)*2.0))
		_: return maxi(base,roundi(float(spec.hp)*1.8))

static func v11_spawn_hp(map: Dictionary, spawn: Dictionary, spec: Dictionary) -> int:
	var rank: String = spawn_rank(spawn,spec)
	if rank=="minion":rank="pawn"
	var base: int = v11_base_hp(map)
	if spawn.get("optional_encounter",false): return base*int(RANKS[rank].hp)
	if rank=="watch": return roundi(float(spec.hp)*1.65)
	if rank=="story": return int(spec.hp)
	return maxi(int(spec.hp),base)

# Repeated species have a minimum regional attack; keep their individual
# elemental affinities, stronger base attacks and relative skill multipliers.
static func regional_damage(map: Dictionary, spec: Dictionary, raw: int) -> int:
	var floor_damage: int = 7 + roundi(maxi(0,int(map.min_level)-2)*1.15)
	return roundi(float(raw)*maxf(1.0,float(floor_damage)/maxf(1.0,float(spec.damage))))

static func rank_damage(enemy: Dictionary) -> float:
	if enemy.get("rank","")=="minion": return float(RANKS.minion.damage)
	if challenge(enemy): return float(RANKS[enemy.rank].damage)
	if enemy.get("rank","")=="watch": return float(RANKS.commander.damage)
	if enemy.get("rare",false): return 1.35
	return 1.0

# Bound late-region species whose ordinary stats were designed for veterans.
static func attack_damage(map:Dictionary,spec:Dictionary,enemy:Dictionary,raw:int)->int:
	var scaled:int=roundi(regional_damage(map,spec,raw)*rank_damage(enemy))
	if enemy.get("rank","")=="minion":
		return clampi(scaled,1,roundi(2.0+float(enemy.get("maxHp",100))/50.0))
	# Offset the increased guardian vitality without changing regional HP or loot.
	if enemy.get("rank","")=="general" and challenge(enemy):
		return ceili(float(scaled)*1.10)
	return scaled

static func minion_reward(enemy:Dictionary,base:int,gold:bool=false)->int:
	var hp:int=int(enemy.get("maxHp",100))
	return clampi(roundi(float(base)*(float(RANKS.minion.xp) if gold else 0.45)),1,maxi(2,roundi(float(hp)/(50.0 if gold else 8.0))))

static func control_factor(enemy: Dictionary) -> float:
	return float({"general":0.45,"commander":0.25,"watch":0.25,"boss":0.15,"elite":0.05,"story":0.65}.get(enemy.get("rank","pawn"),1.0))

static func damage_floor(enemy: Dictionary) -> float:
	return float({"general":0.45,"commander":0.55,"watch":0.55,"boss":0.65,"elite":0.75,"story":0.34}.get(enemy.get("rank","pawn"),0.25))

static func legacy_boss(id: String, spec: Dictionary) -> bool:
	return spec.get("boss",id in ["warden","treant","colossus","eclipse_lord"])

static func challenge(enemy: Dictionary) -> bool:
	return enemy.get("optional_encounter",false) and enemy.get("rank","pawn") not in ["pawn","minion"]

# New ranks and the old optional frontier watches only fight when provoked.
static func opt_in(enemy: Dictionary) -> bool:
	return challenge(enemy) or enemy.get("rank","")=="watch"

static func neutral(enemy: Dictionary) -> bool:
	return opt_in(enemy) and enemy.alive and enemy.hp==enemy.maxHp

static func rank_name(enemy: Dictionary) -> String:
	var rank: String = str(enemy.get("rank","pawn"))
	if RANKS.has(rank): return RANKS[rank].name
	return "Vigia · Comandante" if rank=="watch" else "Guardião da história"

static func color(enemy: Dictionary) -> Color:
	return Color(RANKS.get("commander" if enemy.get("rank","")=="watch" else enemy.get("rank","pawn"),RANKS.pawn).color)

static func point(entity: Dictionary) -> Vector2i:
	return Vector2i(int(entity.x),int(entity.y))

static func walkable(map: Dictionary,p: Vector2i) -> bool:
	return p.x>=0 and p.y>=0 and p.x<map.width and p.y<map.height and not BLOCKED.contains(map.tiles[p.y][p.x])

# Existing expanded enemies are reachable anchors. Search their neighborhoods
# rather than modifying any map, placing on exits, or blocking a narrow corridor.
static func _spot(map: Dictionary,anchors: Array,used: Dictionary,protected: Dictionary,offset: int) -> Vector2i:
	for i in anchors.size():
		var a: Vector2i = point(anchors[posmod(offset+i,anchors.size())])
		var visited: Dictionary = {a:true}
		var queue: Array[Vector2i] = [a]
		var cursor:=0
		while cursor<queue.size():
			var p: Vector2i = queue[cursor]
			cursor+=1
			if absi(p.x-a.x)+absi(p.y-a.y)>6: continue
			if not used.has(p) and not protected.has(p):
				var open:=0
				for d in STEPS:
					if walkable(map,p+d) and not used.has(p+d) and not protected.has(p+d): open+=1
				if open>=3: return p
			for d in STEPS:
				var q: Vector2i = p+d
				if not visited.has(q) and not protected.has(q) and walkable(map,q):
					visited[q]=true
					queue.append(q)
	return Vector2i(-1,-1)

static func decorate(maps: Dictionary) -> void:
	# Preserve original and frontier indices for v1–v10 saves.
	for id in maps:
		var map: Dictionary = maps[id]
		var region: Dictionary = REGIONS[id]
		map["legacy_enemy_count"]=map.enemies.size()
		map["biome"]=region.family
		map["history"]=region.story
		map["pawn_hp"]=base_hp(map)
		map["encounters"]=[]
		if region.family=="safe": continue
		var anchors: Array = map.enemies.slice(int(map.base_enemy_count))
		if anchors.is_empty(): anchors=map.enemies.duplicate()
		var occupied: Dictionary = {}
		var protected: Dictionary = {point(map.start):true}
		for e in map.npcs+map.exits+map.resources+map.features+map.enemies:
			occupied[point(e)]=true
		for e in map.npcs+map.exits:
			protected[point(e)]=true
		for other in maps.values():
			for gate in other.exits:
				if gate.to==id: protected[point(gate.spawn)]=true
		var family: Dictionary = FAMILIES[region.family]
		var index:=0
		# Spread two of each species through existing expanded sectors.
		for species in region.species:
			for n in 2:
				var spot: Vector2i = _spot(map,anchors,occupied,protected,index*7)
				if spot.x<0: continue
				var spawn: Dictionary = {"id":"biome-%s-pawn-%s-%d"%[id,species,n],"type":species,"x":spot.x,"y":spot.y,"rank":"pawn","optional_encounter":true}
				map.enemies.append(spawn)
				occupied[spot]=true
				index+=1
		# Each hazardous area gets a general. The nine seat regions also house
		# a commander, boss and elite, never inserted in existing mission data.
		var ranks: Array = ["general"]
		if family.host==id: ranks.append_array(["commander","boss","elite"])
		for rank in ranks:
			var spot: Vector2i = _spot(map,anchors,occupied,protected,anchors.size()-1-index*3)
			if spot.x<0: continue
			var species: String = str(region.species[0]) if rank=="general" else str(region.species[mini(1,region.species.size()-1)])
			if species=="rat" or species=="mine_bat": species=str(region.species[0])
			var name: String
			match rank:
				"general": name="General de "+map.name
				"commander": name="Comandante de "+family.name
				"boss": name="Guardião do Selo • "+family.name
				_: name=family.elite
			# Tier variants reuse recognizable local silhouettes with rank badges.
			var spawn: Dictionary = {"id":"biome-%s-%s"%[id,rank],"type":species,"x":spot.x,"y":spot.y,"rank":rank,"optional_encounter":true,"encounter_name":name,"encounter_lore":family.lore if rank=="elite" else family.story}
			if rank!="general": spawn["art_type"]=family.type
			if rank=="elite": spawn["trophy"]="seal_"+region.family
			map.enemies.append(spawn)
			map.encounters.append(spawn)
			occupied[spot]=true
			index+=1
