extends RefCounted
## Tactical species profiles and explicit attack geometry. All timers are
## encounter-local. The map/model remains the authority for collisions.
const Rules=preload("res://game/combat_rules.gd")
const PACKS={"orc_archer":"orcs","goblin_scout":"goblins","goblin_alchemist":"goblins","demon_servant":"demons",
	"rat":"rats","mine_bat":"bats","wolf":"wolves","frost_wolf":"wolves","glacial_fox":"foxes",
	"wild_boar":"boars","raider":"raiders","pirate":"pirates","wandering_skeleton":"skeletons",
	"giant_wasp":"wasps","tomb_scarab":"scarabs",
}
const BRUTES=["orc_champion","troll_warrior","dragon_young","orc_warrior","mushling","thorn","sentinel","treant","warden","runeguard","colossus","deep_knight","echo_guard","star_sentry","relic_guard","bone_sentinel","eclipse_guard","abyss_guard","ice_golem","winter_titan","glacial_colossus","magma_colossus","ember_golem","root_keeper","root_worm","leviathan","marsh_hydra"]
const STYLE={
	"pack":{"name":"Matilha","hint":"Alerta um aliado próximo da mesma família. Separe as criaturas; use gargalos."},
	"brute":{"name":"Pesado","hint":"Carrega golpes lentos em uma área marcada. Afaste-se e contra-ataque."},
	"ranged":{"name":"Atirador","hint":"Mantém distância e anuncia o disparo. Use cobertura ou saia da quadrícula marcada."},
	"hunter":{"name":"Caçador","hint":"Lembra a última posição vista e contorna obstáculos curtos. Quebre a linha de visão."},
}

static func style(id:String)->String:
	if Rules.reach(id)>1: return "ranged"
	if PACKS.has(id): return "pack"
	if id in BRUTES: return "brute"
	return "hunter"

static func description(id:String)->String:
	var p:Dictionary=STYLE[style(id)]
	return p.name+" · "+p.hint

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
		"burst","heavy":
			for y in range(-radius,radius+1):
				for x in range(-radius,radius+1):
					if absi(x)+absi(y)<=radius: cells.append(target+Vector2i(x,y))
		"cross":
			for i in range(-radius,radius+1):
				cells.append(target+Vector2i(i,0))
				if i!=0: cells.append(target+Vector2i(0,i))
		"line","sweep":
			var axis:=direction(origin,target)
			var side:=Vector2i(-axis.y,axis.x)
			# A line always passes through the originally aimed tile. Sweep
			# covers three parallel lanes. Both extend behind the target.
			var start:=target-axis*mini(radius,absi((target.x-origin.x)*axis.x+(target.y-origin.y)*axis.y))
			for i in range(radius*2+1):
				var center:=start+axis*i
				for j in range(-1 if kind=="sweep" else 0,2 if kind=="sweep" else 1):
					cells.append(center+side*j)
	return cells

static func clear_warning(enemy:Dictionary)->void:
	for key in ["warningTiles","warningKind","warningTotal","warningX","warningY","warningRadius","shotX","shotY"]:
		enemy.erase(key)
	enemy.warning=0.0
	enemy.shotTimer=0.0

static func reset(enemy:Dictionary)->void:
	clear_warning(enemy)
	for key in ["aiMemory","aiX","aiY","aiAlert","aiRetreat","aiReturning","aiPhase"]:
		enemy.erase(key)
	enemy.specialWait=5.0
	enemy.enraged=false

static func remember(enemy:Dictionary,point:Vector2i,seconds:float)->void:
	enemy.aiMemory=seconds
	enemy.aiX=point.x
	enemy.aiY=point.y
