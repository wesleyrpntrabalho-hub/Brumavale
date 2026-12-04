extends RefCounted
## City of the Vale: physical, optional trades, not a new character attribute system.
const SHOPS = {
	"vale_smith":{"title":"Forja do Martelo","role":"Ferreiro","name":"Garrik","stock":["ironblade","dagger_starter","axe_starter","spear_starter","greatsword_starter","city_forge_blade"],"categories":["melee"],"services":["craft","refine"],"factor":0.94,"region":"village","description":"O minério da Mina do Breu sustenta minha forja. Traga metais e fragmentos para fabricar ou reforçar suas armas.","color":"#cf9161","plot":[39,11,8,6],"x":42,"y":17},
	"vale_armorer":{"title":"Armaduras da Vigília","role":"Armeira","name":"Elara","stock":["helm_1","boots_1","legs_1","mail","woodshield","city_guard_mail","city_guard_shield"],"categories":["armor"],"services":["craft","refine"],"factor":0.94,"region":"village","description":"Cuido dos escudos, armaduras e proteções usados pelos guardas da cidade.","color":"#8caac7","plot":[47,3,7,5],"x":50,"y":8},
	"vale_bowyer":{"title":"Arcos do Freixo","role":"Arqueiro artesão","name":"Rowan","stock":["longbow","crossbow_starter","city_ash_bow"],"categories":["ranged"],"services":["craft","refine"],"factor":0.94,"region":"village","description":"A madeira dos bosques tem memória. Conheço as melhores fibras para arcos e bestas.","color":"#95b883","plot":[58,3,8,5],"x":61,"y":8},
	"vale_arcane":{"title":"Luz entre Brumas","role":"Artefatos mágicos","name":"Miriel","stock":["runestaff","rune_fire","rune_ice","city_ember_staff","city_ward_amulet"],"categories":["arcane"],"services":["craft","refine"],"factor":0.94,"region":"village","description":"Estudo os cristais que restaram dos antigos selos. Cajados, runas e talismãs são minha especialidade.","color":"#b6a4dc","plot":[58,14,8,5],"x":61,"y":19},
	"vale_alchemist":{"title":"Ervas e Elixires","role":"Alquimista","name":"Iolanda","stock":["health","mana","antidote","greater_health","greater_mana"],"categories":["alchemy"],"services":["craft"],"factor":0.94,"region":"village","description":"Preparo remédios com as plantas do Vale. Não entre nas cavernas sem suprimentos.","color":"#79baaa","plot":[3,29,7,5],"x":6,"y":34},
	"vale_inn":{"title":"Estalagem da Lanterna","role":"Estalajadeira","name":"Nora","stock":["travel_stew","herbal_tea"],"categories":["food"],"services":["rest","craft"],"factor":1.0,"region":"village","description":"Os viajantes dividem histórias aqui. Pode comprar comida ou descansar por seis moedas.","color":"#d8b77a","plot":[21,28,8,5],"x":24,"y":33},
	"vale_broker":{"title":"Mercado dos Coletores","role":"Comerciante de recursos","name":"Tomas","stock":["copper","wood","herb","fish"],"categories":["materials"],"services":[],"factor":1.0,"region":"village","description":"Negocio minérios, madeira, ervas e materiais de exploração. Os artesãos dependem dos coletores.","color":"#bb9b71","plot":[3,41,8,4],"x":6,"y":45},
	"vale_jeweler":{"title":"Prata Lunar","role":"Joalheira","name":"Selen","stock":["ring_1","living_ring","city_moon_ring"],"categories":["jewelry"],"services":["craft","refine"],"factor":0.94,"region":"village","description":"Anéis e joias carregam encantamentos discretos. Posso fabricar e melhorar seus acessórios.","color":"#e4c5af","plot":[22,41,8,4],"x":25,"y":45},
}
const GUARD = {"id":"vale_guard","name":"Roderic","kind":"guide","city_role":"Guarda","color":"#a7b8c5","x":13,"y":31,"dialogue":"Bem-vindo à Cidade do Vale! As oficinas ficam a leste do centro antigo; o mercado, a estalagem e a joalheria ficam ao sul. Abra o Mapa no menu para localizar e caminhar até qualquer comerciante. A mina e o bosque continuam pelos caminhos antigos."}
const HOMES = [[39,29,7,5],[59,30,7,4],[58,43,7,4]]
const REST_PRICE = 6
const BLOCKED = "~T^HWD#Fbocx"

static func matches(merchant: String, id: String, item: Dictionary) -> bool:
	if not SHOPS.has(merchant): return true
	var categories: Array = SHOPS[merchant].categories
	if id in ["travel_stew","herbal_tea"]: return "food" in categories
	if id=="torch": return "melee" in categories
	match item.get("kind"):
		"equipment":
			var slot: String = item.get("slot","")
			if slot=="weapon":
				var branch: String=item.get("branch","sword")
				if branch in ["bow","crossbow"]: return "ranged" in categories
				if branch=="staff": return "arcane" in categories
				return "melee" in categories
			if slot in ["ring","accessory"]:
				return "jewelry" in categories or ("arcane" in categories and slot!="ring")
			return "armor" in categories
		"rune": return "arcane" in categories
		"consumable": return "alchemy" in categories
		"material": return "materials" in categories
	return false

static func recipe_ids(merchant: String, recipes: Dictionary, items: Dictionary) -> Array:
	var result: Array=[]
	if not SHOPS.has(merchant) or "craft" not in SHOPS[merchant].services: return result
	for id in recipes:
		var item_id: String=recipes[id].item
		if matches(merchant,item_id,items[item_id]): result.append(id)
	return result

static func can_refine(merchant: String,id: String,item: Dictionary) -> bool:
	return item.kind=="equipment" and not item.get("unique",false) and (not SHOPS.has(merchant) or ("refine" in SHOPS[merchant].services and matches(merchant,id,item)))

static func decorate(map: Dictionary) -> void:
	var rows: Array = map.tiles.duplicate()
	var protected: Dictionary={}
	for e in map.npcs+map.exits+map.resources+map.features+[map.start]:
		protected[Vector2i(e.x,e.y)]=true
	# Wide streets join the existing gates. The original 36 × 26 village stays intact.
	for rect in [[36,8,35,3],[36,18,35,3],[54,2,3,23],[67,2,3,24],[36,24,35,2],[1,34,34,3],[11,26,3,25],[17,26,3,25],[1,39,70,2],[1,45,34,3],[50,25,3,25],[36,36,35,3],[35,27,3,22]]:
		_fill(rows,rect,":",protected)
	for id in SHOPS:
		var shop: Dictionary=SHOPS[id]
		_plot(rows,shop.plot,protected)
		_fill(rows,[shop.x-1,shop.y,3,2],":",protected)
		map.npcs.append({"id":id,"name":shop.name,"kind":"merchant","city_role":shop.role,"color":shop.color,"x":shop.x,"y":shop.y})
	for rect in HOMES: _plot(rows,rect,protected)
	_fill(rows,[47,17,5,5],":",protected)
	_fill(rows,[49,19,1,1],"~",protected)
	_fill(rows,[13,31,1,1],":",protected)
	map.npcs.append(GUARD.duplicate(true))
	map.tiles=rows
	map["city_name"]="Cidade do Vale"
	map["city_districts"]=[
		{"name":"Bairro dos Artesãos","rect":[36,2,35,24]},
		{"name":"Bairro do Mercado","rect":[1,27,34,24]},
		{"name":"Jardins do Vale","rect":[36,27,35,23]},
	]
	map["subtitle"]="Cidade dos artesãos"

static func _fill(rows: Array,rect: Array,token: String,protected: Dictionary) -> void:
	for y in range(rect[1],rect[1]+rect[3]):
		for x in range(rect[0],rect[0]+rect[2]):
			if x<=0 or y<=0 or x>=rows[0].length()-1 or y>=rows.size()-1 or (x<36 and y<26) or protected.has(Vector2i(x,y)): continue
			rows[y]=rows[y].substr(0,x)+token+rows[y].substr(x+1)

static func _plot(rows: Array,r: Array,protected: Dictionary) -> void:
	_fill(rows,[r[0]-1,r[1]-1,r[2]+2,r[3]+2],":",protected)
	_fill(rows,[r[0],r[1],r[2],r[3]-1],"H",protected)
	_fill(rows,[r[0],r[1]+r[3]-1,r[2],1],"W",protected)
	_fill(rows,[r[0]+r[2]/2-1,r[1]+r[3]-1,1,1],"D",protected)

static func walkable(map: Dictionary,p: Vector2i) -> bool:
	return p.x>=0 and p.y>=0 and p.x<map.width and p.y<map.height and not BLOCKED.contains(map.tiles[p.y][p.x])

static func relocate(map: Dictionary,old_map: Dictionary,value: Variant,avoid: Array=[]) -> void:
	if not value is Dictionary: return
	for key in ["x","y"]:
		if not (value.get(key) is int or value.get(key) is float) or not is_finite(float(value[key])) or float(value[key])!=floorf(float(value[key])): return
	var p:=Vector2i(value.x,value.y)
	if not walkable(old_map,p): return
	var occupied: Dictionary={}
	for e in map.npcs: occupied[Vector2i(e.x,e.y)]=true
	if walkable(map,p) and not occupied.has(p) and p not in avoid: return
	for e in map.exits+map.resources+map.features: occupied[Vector2i(e.x,e.y)]=true
	for q in avoid: occupied[q]=true
	for radius in range(1,maxi(map.width,map.height)):
		for y in range(p.y-radius,p.y+radius+1):
			for x in range(p.x-radius,p.x+radius+1):
				if absi(x-p.x)+absi(y-p.y)!=radius: continue
				var q:=Vector2i(x,y)
				if walkable(map,q) and not occupied.has(q):
					value.x=x
					value.y=y
					return
