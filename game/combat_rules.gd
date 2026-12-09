extends RefCounted
## Combat affinities use bounded multipliers, never total immunity.
const Lore=preload("res://game/living_rules.gd")
const ELEMENTS = {
	"earth":{"name":"Terra","color":"#bba06b","short":"Terra"},
	"physical":{"name":"Físico","color":"#dbc19a","short":"Fís"},
	"fire":{"name":"Fogo","color":"#ff9364","short":"Fogo"},
	"ice":{"name":"Gelo","color":"#91e0fa","short":"Gelo"},
	"lightning":{"name":"Raio","color":"#f5df79","short":"Raio"},
	"shadow":{"name":"Sombra","color":"#d6a7ee","short":"Sombra"},
	"poison":{"name":"Veneno","color":"#8dd277","short":"Veneno"},
	"light":{"name":"Luz","color":"#fff0bd","short":"Luz"}
}
const GROUPS = {
	"plant":["mushling","thorn","treant","root_lurker","root_worm"],
	"animal":["rat","wolf","void_beast","mine_bat","wild_boar","mist_crow","dune_lizard","ash_vulture"],
	"stone":["saffron_sentinel","sentinel","warden","runeguard","colossus","deep_knight","echo_guard","star_sentry","relic_guard","crystal_larva"],
	"undead":["undead_necromancer","undead_lich","revenant","shade","bone_sentinel","sepulcher_lord","eclipse_guard","eclipse_lord","void_reaver","abyss_guard","eclipse_mage","night_dragon","beast_king","veil_serpent","wandering_skeleton","chained_wraith","void_larva"],
	"water":["bog","marsh_hydra","sea_serpent","leviathan","tide_crawler","root_keeper","tide_eel","salt_amphibian"],
	"venom":["spider","scorpion","crystal_crawler","amber_beetle","sand_wyrm","cave_centipede","giant_wasp","giant_leech","venom_toad","tomb_scarab"],
	"frost":["aurora_stag","frost_wolf","ice_golem","frost_drake","winter_titan","glacial_spider","glacial_colossus","glacial_fox","frost_mite"],
	"ember":["magma_colossus","ember_lizard","ember_golem","ember_empress","ember_mite"],
	"spirit":["conclave_oracle","echo_sprite","echo_keeper","archive_wisp"],
	"human":["raider","pirate"],
	"orc":["orc_warrior","orc_shaman","orc_archer","orc_champion"],
	"goblin":["goblin_scout","goblin_alchemist"],
	"troll":["troll_warrior","troll_hunter"],
	"dragon":["dragon_young","dragon_drake"],
	"demon":["demon_servant","demon_herald"]
}
const PROFILES = {
	"plant":{"mod":{"fire":1.40,"ice":0.80,"poison":0.75},"attack":"physical","reach":1},
	"animal":{"mod":{"fire":1.15,"poison":0.85},"attack":"physical","reach":1},
	"stone":{"mod":{"physical":0.90,"fire":0.80,"lightning":1.35,"poison":0.60},"attack":"physical","reach":1},
	"undead":{"mod":{"shadow":0.60,"poison":0.55,"light":1.40},"attack":"shadow","reach":1},
	"water":{"mod":{"fire":0.70,"lightning":1.40,"ice":0.85},"attack":"physical","reach":1},
	"venom":{"mod":{"poison":0.55,"ice":1.30,"fire":1.10},"attack":"poison","reach":1},
	"frost":{"mod":{"ice":0.55,"fire":1.40,"lightning":0.90},"attack":"ice","reach":1},
	"ember":{"mod":{"fire":0.55,"ice":1.40,"poison":0.75},"attack":"fire","reach":1},
	"spirit":{"mod":{"physical":0.85,"shadow":0.70,"light":1.35},"attack":"lightning","reach":3},
	"human":{"mod":{"physical":1.0,"poison":1.20},"attack":"physical","reach":1},
	"orc":{"mod":{"fire":1.20,"earth":0.85},"attack":"physical","reach":1},
	"goblin":{"mod":{"fire":1.25,"poison":0.75},"attack":"physical","reach":1},
	"troll":{"mod":{"fire":1.35,"physical":0.85},"attack":"physical","reach":1},
	"dragon":{"mod":{"ice":0.60,"fire":1.35,"physical":0.90},"attack":"ice","reach":1},
	"demon":{"mod":{"light":1.40,"fire":0.65,"shadow":0.70},"attack":"shadow","reach":1}
}
const RANGED = {"conclave_oracle":4,"orc_archer":4,"goblin_alchemist":3,"troll_hunter":3,"undead_necromancer":4,"undead_lich":4,"dragon_drake":3,"demon_herald":4,"orc_shaman":3,"mist_crow":2,"chained_wraith":3,"ash_vulture":2,"tide_eel":2,"shade":3,"eclipse_mage":4,"eclipse_lord":4,"sepulcher_lord":4,"archive_wisp":3,"echo_sprite":3,"echo_keeper":4,"sand_wyrm":3,"frost_drake":3,"ember_empress":3,"night_dragon":3,"veil_serpent":3}
const STATUS = {"burn":{"name":"Queimadura","color":"#ff9364"},"venom":{"name":"Envenenado","color":"#8dd277"},"chill":{"name":"Congelamento","color":"#91e0fa"},"shock":{"name":"Choque","color":"#f5df79"},"bleed":{"name":"Sangramento","color":"#c95858"}}
const STATUS_ELEMENT = {"burn":"fire","venom":"poison","chill":"ice","shock":"lightning","bleed":"physical"}
const RESIST_LOOT = {"ember_golem":"emberward_ring","star_sentry":"stormward_ring","sepulcher_lord":"shadeguard_amulet"}
const ARMOR_RESIST = {"warden":{"shadow":0.18,"lightning":0.12},"frost":{"ice":0.30,"fire":0.10},"eclipse":{"shadow":0.30,"poison":0.20},"ember":{"fire":0.30,"ice":0.10}}

static func profile(id: String) -> Dictionary:
	for group in GROUPS:
		if id in GROUPS[group]:
			return PROFILES[group]
	return {"mod":{},"attack":"physical","reach":1}

const FAMILIES={"plant":"Plantas","animal":"Feras","stone":"Constructos","undead":"Mortos-vivos","water":"Aquáticos","venom":"Artrópodes e venenosos","frost":"Criaturas glaciais","ember":"Criaturas ígneas","spirit":"Espíritos","human":"Humanos","orc":"Orcs","goblin":"Goblins","troll":"Trolls","dragon":"Dracônicos","demon":"Demônios"}
const DRAGONS=["frost_drake","night_dragon","ember_empress","veil_serpent","sea_serpent","sand_wyrm"]

static func family_name(id:String)->String:
	if id in DRAGONS:return "Dracônicos"
	for group in GROUPS:
		if id in GROUPS[group]:return FAMILIES.get(group,"Outras criaturas")
	return "Outras criaturas"

static func attack_element(id: String) -> String:
	if id=="orc_shaman":return "earth"
	if id=="goblin_alchemist":return "poison"
	if id=="demon_herald":return "fire"
	if id in ["marsh_hydra","root_keeper"]: return "poison"
	if id in ["sea_serpent","leviathan","tide_crawler"]: return "ice"
	if id in ["star_sentry","runeguard"]: return "lightning"
	if id=="rat": return "physical"
	return str(profile(id).attack)

static func reach(id: String) -> int:
	return int(RANGED.get(id,profile(id).reach))

static func multiplier(id: String, element: String) -> float:
	return float(profile(id).mod.get(element,1.0))

static func adjusted_damage(id: String, raw: int, element: String) -> int:
	return maxi(1,roundi(float(raw)*multiplier(id,element))) if raw>0 else 0

static func weapon_element(raw: String) -> String:
	if raw=="heal": return "light"
	return raw if ELEMENTS.has(raw) else "physical"

static func element_name(element: String) -> String:
	return str(ELEMENTS.get(element,ELEMENTS.physical).name)

static func affinity_text(id: String, weak: bool) -> String:
	var mods: Dictionary = profile(id).mod
	var names := PackedStringArray()
	for element in mods:
		var m: float = mods[element]
		if (weak and m>1.0) or (not weak and m<1.0):
			names.append("%s %s%d%%" % [element_name(element),"+" if weak else "",roundi((m-1.0)*100)])
	return ", ".join(names) if not names.is_empty() else "Nenhuma"

static func weakness_brief(id: String) -> String:
	var mods: Dictionary=profile(id).mod
	var names:=PackedStringArray()
	for element in mods:
		if float(mods[element])>=1.2: names.append(str(ELEMENTS[element].short))
	return "Fraco: "+"/".join(names) if not names.is_empty() else "Afinidade neutra"

static func resistance(player: Dictionary, element: String, items: Dictionary) -> float:
	if element=="physical": return 0.0
	var amount: float = float(Lore.race(player.get("avatar",{})).resists.get(element,0.0))+float(player.get("bonusResists",{}).get(element,0.0))
	for slot in ["armor","accessory","ring","head","legs","boots","shield"]:
		var item: Dictionary=items.get(player.get("equipment",{}).get(slot,""),{})
		if slot=="shield" and player.get("hotbar",{}).get("branch","")!="sword": continue
		var set_id: String = item.get("set","")
		if slot=="armor": amount += float(ARMOR_RESIST.get(set_id,{}).get(element,0.0))
		elif slot=="accessory": amount += float(ARMOR_RESIST.get(set_id,{}).get(element,0.0))*0.5
		amount += float(item.get("resists",{}).get(element,0.0))
	if float(player.get("wardTime",0))>0:
		amount += 0.30
	return clampf(amount,-0.15,0.60)

static func reaction(first:String,second:String)->String:
	if first==second:return ""
	if first in ["fire","ice"] and second in ["fire","ice"]:return "Choque térmico"
	if first=="ice" and second=="lightning":return "Condução glacial"
	if first=="poison" and second=="fire":return "Combustão"
	if first=="shadow" and second=="light":return "Ruptura do véu"
	return ""
