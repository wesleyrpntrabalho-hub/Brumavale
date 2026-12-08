extends RefCounted
## Tactical species profiles and explicit attack geometry. All timers are
## encounter-local. The map/model remains the authority for collisions.
const Rules=preload("res://game/combat_rules.gd")
const PACKS={"orc_warrior":"orcs","orc_shaman":"orcs","orc_champion":"orcs","orc_archer":"orcs","goblin_scout":"goblins","goblin_alchemist":"goblins","demon_servant":"demons",
	"rat":"rats","mine_bat":"bats","wolf":"wolves","frost_wolf":"wolves","glacial_fox":"foxes",
	"wild_boar":"boars","raider":"raiders","pirate":"pirates","wandering_skeleton":"skeletons",
	"giant_wasp":"wasps","tomb_scarab":"scarabs",
}
# Family roles are additive: the original four movement styles stay intact.
const ROLES={
	"orc_warrior":"vanguard","orc_champion":"vanguard","orc_shaman":"healer","orc_archer":"archer",
	"goblin_scout":"ambusher","goblin_alchemist":"alchemist",
	"dragon_young":"dragon","dragon_drake":"dragon","frost_drake":"dragon","night_dragon":"dragon",
	"undead_necromancer":"necromancer","undead_lich":"necromancer",
	"wolf":"predator","frost_wolf":"predator","glacial_fox":"predator","void_beast":"predator","beast_king":"predator"
}
const ROLE_HINTS={
	"vanguard":"Vanguarda · intercala flancos e protege o xamã próximo.",
	"healer":"Xamã · canaliza cura limitada em aliados orcs feridos; interrompa a conjuração.",
	"archer":"Retaguarda · atira enquanto a vanguarda ocupa o avanço.",
	"ambusher":"Emboscador · contorna a presa quando outro goblin está engajado.",
	"alchemist":"Alquimista · anuncia uma pequena explosão corrosiva; saia da marca.",
	"dragon":"Territorial · anuncia sopros e, nos grandes encontros, varreduras de asas.",
	"necromancer":"Necromante · ergue um esqueleto temporário; interrompa ou derrote o invocador.",
	"predator":"Predador · persegue presas feridas com mais tenacidade, dentro de seu território."
}
const BRUTES=["orc_champion","troll_warrior","dragon_young","orc_warrior","mushling","thorn","sentinel","treant","warden","runeguard","colossus","deep_knight","echo_guard","star_sentry","relic_guard","bone_sentinel","eclipse_guard","abyss_guard","ice_golem","winter_titan","glacial_colossus","magma_colossus","ember_golem","root_keeper","root_worm","leviathan","marsh_hydra"]
const STYLE={
	"pack":{"name":"Matilha","hint":"Alerta um aliado próximo da mesma família. Separe as criaturas; use gargalos."},
	"brute":{"name":"Pesado","hint":"Carrega golpes lentos em uma área marcada. Afaste-se e contra-ataque."},
	"ranged":{"name":"Atirador","hint":"Mantém distância e anuncia o disparo. Use cobertura ou saia da quadrícula marcada."},
	"hunter":{"name":"Caçador","hint":"Lembra a última posição vista e contorna obstáculos curtos. Quebre a linha de visão."},
}

# Distinct attack preparations for common creatures. No secret tracking of
# the player during windup; the same fixed tiles are used for damage and art.
const SPECIES_TACTICS={
	"wolf":["pounce",0,1.0,2,7.0,"physical"],
	"frost_wolf":["pounce",0,1.05,2,6.0,"ice"],
	"glacial_fox":["frost_spikes",1,1.12,3,8.0,"ice"],
	"void_beast":["pounce",0,.9,2,6.0,"shadow"],
	"wild_boar":["charge",2,1.25,3,8.0,"physical"],
	"troll_warrior":["quake",1,1.45,2,8.5,"earth"],
	"cave_centipede":["venom",0,1.1,2,7.0,"poison"],
	"giant_wasp":["venom",0,1.2,3,7.5,"poison"],
	"venom_toad":["venom",1,1.35,3,8.0,"poison"],
	"giant_leech":["siphon",0,1.18,1,8.0,"physical"],
	"scorpion":["venom",0,1.15,2,8.0,"poison"],
	"glacial_spider":["frost_spikes",1,1.35,3,8.0,"ice"],
	"ember_lizard":["flame",1,1.3,3,8.0,"fire"],
	"ember_mite":["flame",0,1.15,2,7.0,"fire"],
	"mist_crow":["gale",1,1.24,3,8.0,"physical"],
	"ash_vulture":["gale",1,1.28,3,8.0,"fire"],
	"tide_eel":["charge",1,1.12,3,7.0,"lightning"],
	"salt_amphibian":["venom",0,1.15,2,8.0,"poison"],
	"root_worm":["quake",1,1.4,2,8.0,"earth"],
	"chained_wraith":["siphon",1,1.35,3,8.5,"shadow"],
	"void_larva":["siphon",0,1.25,2,8.0,"shadow"],
	"aurora_stag":["charge",2,1.4,3,9.0,"ice"],
	"dune_lizard":["charge",1,1.15,2,7.0,"earth"],
	"spider":["venom",0,1.3,2,9.0,"poison"],
	"crystal_crawler":["frost_spikes",1,1.5,2,10.0,"earth"],
	"tomb_scarab":["charge",1,1.4,2,9.0,"physical"],
	"orc_champion":["quake",1,1.5,2,10.0,"earth"],
	"demon_servant":["flame",1,1.45,3,10.0,"fire"],
	"archive_wisp":["siphon",0,1.4,3,9.0,"shadow"],
	"bone_sentinel":["sweep",1,1.45,2,10.0,"physical"],
	"pirate":["line",1,1.45,2,10.0,"physical"]
}
const PATROL=["wolf","frost_wolf","glacial_fox","wild_boar","aurora_stag","dune_lizard","ember_lizard","mist_crow","giant_wasp","ash_vulture","tide_eel"]
const BOSS_FAMILIES={
	"marsh_hydra":["venom","breath","sweep","siphon"],
	"sand_wyrm":["quake","charge","cross","sweep"],
	"leviathan":["gale","charge","breath","cross"],
	"sea_serpent":["charge","gale","sweep","venom"],
	"ice_golem":["frost_spikes","quake","cross","sweep"],
	"winter_titan":["quake","frost_spikes","sweep","cross"],
	"magma_colossus":["flame","quake","cross","sweep"],
	"ember_empress":["flame","wing","breath","cross"],
	"glacial_colossus":["frost_spikes","quake","cross","sweep"],
	"root_keeper":["quake","sweep","cross","siphon"],
	"sepulcher_lord":["siphon","cross","burst","line"],
	"eclipse_lord":["siphon","cross","sweep","line"],
	"beast_king":["pounce","wing","breath","sweep"],
	"echo_keeper":["gale","cross","burst","line"],
	"undead_lich":["siphon","cross","line","burst"],
	"warden":["quake","cross","sweep","burst"],
	"colossus":["quake","sweep","cross","burst"],
	"eclipse_guard":["siphon","sweep","line","cross"]
}
static func tactic(id:String)->Dictionary:
	var row:Array=SPECIES_TACTICS.get(id,[])
	if row.is_empty():return {}
	return {"kind":row[0],"radius":row[1],"windup":row[2],"reach":row[3],"recovery":row[4],"element":row[5]}

static func tactic_element(kind:String,id:String)->String:
	var spec:=tactic(id)
	if spec.get("kind","")==kind:return spec.element
	return {"venom":"poison","frost_spikes":"ice","flame":"fire","quake":"earth","siphon":"shadow","charge":"","gale":"","pounce":""}.get(kind,"")

static func style(id:String)->String:
	if Rules.reach(id)>1: return "ranged"
	if id in BRUTES: return "brute"
	if PACKS.has(id): return "pack"
	return "hunter"

static func description(id:String)->String:
	var p:Dictionary=STYLE[style(id)]
	var role:String=ROLES.get(id,"")
	var attack:=tactic(id)
	return p.name+" · "+p.hint+(" "+ROLE_HINTS[role] if not role.is_empty() else "")+(" Especial: "+str(MOVES[attack.kind].name)+"." if not attack.is_empty() else "")

static func role(id:String)->String:return ROLES.get(id,"")

static func boss_pattern(id:String,rank:String,phase:int)->Array:
	if BOSS_FAMILIES.has(id):
		var attacks:Array=BOSS_FAMILIES[id]
		return attacks if phase>=3 else ([attacks[1],attacks[0],attacks[2]] if phase==2 else [attacks[0],attacks[1],"line"])
	if id=="conclave_oracle":
		return ["cross","burst","line","sweep"] if phase>=3 else (["sweep","cross","line"] if phase==2 else ["line","burst","line"])
	if role(id)=="dragon":
		match phase:
			3:return ["breath","wing","cross","breath"]
			2:return ["breath","sweep","wing"]
			_:return ["breath","line","wing"]
	if phase>=3:return ["cross","sweep","line","burst"]
	if phase==2:return ["sweep","cross","burst"]
	return sequence(rank)

static func memory(id:String)->float:
	return {"pack":2.4,"brute":1.5,"ranged":2.2,"hunter":3.2}[style(id)]

# Rank scripts are intentionally fixed, readable sequences. Campaign guardians
# keep their familiar burst and alternate with a narrower line.
static func sequence(rank:String)->Array:
	match rank:
		"general": return ["burst","burst","line"]
		"commander","watch": return ["line","burst","sweep"]
		"boss": return ["burst","sweep","line","burst"]
		"elite": return ["sweep","line","burst","cross"]
		_: return ["burst","line"]

const MOVES={
	"pounce":{"name":"Bote","hint":"Saia da casa marcada","mult":1.0},
	"charge":{"name":"Carga","hint":"Saia do corredor marcado","mult":1.15},
	"venom":{"name":"Cuspe tóxico","hint":"Evite a área venenosa","mult":.82},
	"frost_spikes":{"name":"Espinhos de gelo","hint":"Saia dos eixos marcados","mult":1.0},
	"flame":{"name":"Labareda","hint":"Afaste-se das chamas","mult":1.0},
	"quake":{"name":"Tremor","hint":"Afaste-se das pedras","mult":1.22},
	"gale":{"name":"Rajada de vento","hint":"Saia das faixas marcadas","mult":1.0},
	"siphon":{"name":"Drenagem","hint":"Saia do alcance marcado","mult":.88},
	"breath":{"name":"Sopro territorial","hint":"Saia do corredor marcado","mult":1.65},
	"wing":{"name":"Varredura de asas","hint":"Afaste-se da área marcada","mult":1.55},
	"acid":{"name":"Frasco corrosivo","hint":"Saia da área antes da explosão","mult":0.90},
	"mend":{"name":"Ritual de cura","hint":"Interrompa o xamã","mult":0.0},
	"raise":{"name":"Erguer ossos","hint":"Interrompa o necromante","mult":0.0},
	"burst":{"name":"Explosão","hint":"Saia da área marcada","mult":1.8},
	"line":{"name":"Investida","hint":"Desvie para o lado","mult":1.65},
	"sweep":{"name":"Varredura","hint":"Recue para fora da faixa","mult":1.65},
	"cross":{"name":"Ruptura","hint":"Saia dos eixos marcados","mult":1.8},
	"heavy":{"name":"Golpe pesado","hint":"Saia da quadrícula marcada","mult":1.0},
}

static func direction(origin:Vector2i,target:Vector2i)->Vector2i:
	var d:=target-origin
	return Vector2i(signi(d.x),0) if absi(d.x)>=absi(d.y) and d.x!=0 else (Vector2i(0,signi(d.y)) if d.y!=0 else Vector2i.DOWN)

# Each returned coordinate is threatened exactly once; the model then removes
# obstructed cells. The target cannot be re-aimed during the windup.
static func shape(kind:String,origin:Vector2i,target:Vector2i,radius:int)->Array[Vector2i]:
	var cells:Array[Vector2i]=[]
	match kind:
		"burst","heavy","wing","acid","mend","raise","pounce","venom","flame","quake","siphon":
			for y in range(-radius,radius+1):
				for x in range(-radius,radius+1):
					if absi(x)+absi(y)<=radius: cells.append(target+Vector2i(x,y))
		"cross","frost_spikes":
			for i in range(-radius,radius+1):
				cells.append(target+Vector2i(i,0))
				if i!=0: cells.append(target+Vector2i(0,i))
		"line","sweep","breath","charge","gale":
			var axis:=direction(origin,target)
			var side:=Vector2i(-axis.y,axis.x)
			# A line always passes through the originally aimed tile. Sweep
			# covers three parallel lanes. Both extend behind the target.
			var start:=target-axis*mini(radius,absi((target.x-origin.x)*axis.x+(target.y-origin.y)*axis.y))
			for i in range(radius*2+1):
				var center:=start+axis*i
				var width:int=1 if kind in ["sweep","gale"] else (mini(2,1+i/2) if kind=="breath" else 0)
				for j in range(-width,width+1):
					cells.append(center+side*j)
	return cells

static func clear_warning(enemy:Dictionary)->void:
	for key in ["dodgeEscape","warningTiles","warningKind","warningTotal","warningX","warningY","warningRadius","shotX","shotY","aiCastKind","aiCastTarget","aiCastTime","aiCastTotal"]:
		enemy.erase(key)
	enemy.warning=0.0
	enemy.shotTimer=0.0

static func reset(enemy:Dictionary)->void:
	clear_warning(enemy)
	for key in ["aiMemory","aiX","aiY","aiAlert","aiRetreat","aiReturning","aiPatrolWait","aiPhase","aiPhaseStage","aiTacticWait","aiTacticUses","aiGuarding","aiHunt","comboElement","comboTime","comboReady","injuryTime","counterWindow"]:
		enemy.erase(key)
	enemy.specialWait=5.0
	enemy.enraged=false

static func remember(enemy:Dictionary,point:Vector2i,seconds:float)->void:
	enemy.aiMemory=seconds
	enemy.aiX=point.x
	enemy.aiY=point.y
