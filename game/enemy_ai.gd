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

static func style(id:String)->String:
	if Rules.reach(id)>1: return "ranged"
	if id in BRUTES: return "brute"
	if PACKS.has(id): return "pack"
	return "hunter"

static func description(id:String)->String:
	var p:Dictionary=STYLE[style(id)]
	var role:String=ROLES.get(id,"")
	return p.name+" · "+p.hint+(" "+ROLE_HINTS[role] if not role.is_empty() else "")

static func role(id:String)->String:return ROLES.get(id,"")

static func boss_pattern(id:String,rank:String,phase:int)->Array:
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
		"burst","heavy","wing","acid","mend","raise":
			for y in range(-radius,radius+1):
				for x in range(-radius,radius+1):
					if absi(x)+absi(y)<=radius: cells.append(target+Vector2i(x,y))
		"cross":
			for i in range(-radius,radius+1):
				cells.append(target+Vector2i(i,0))
				if i!=0: cells.append(target+Vector2i(0,i))
		"line","sweep","breath":
			var axis:=direction(origin,target)
			var side:=Vector2i(-axis.y,axis.x)
			# A line always passes through the originally aimed tile. Sweep
			# covers three parallel lanes. Both extend behind the target.
			var start:=target-axis*mini(radius,absi((target.x-origin.x)*axis.x+(target.y-origin.y)*axis.y))
			for i in range(radius*2+1):
				var center:=start+axis*i
				var width:int=1 if kind=="sweep" else (mini(2,1+i/2) if kind=="breath" else 0)
				for j in range(-width,width+1):
					cells.append(center+side*j)
	return cells

static func clear_warning(enemy:Dictionary)->void:
	for key in ["warningTiles","warningKind","warningTotal","warningX","warningY","warningRadius","shotX","shotY","aiCastKind","aiCastTarget","aiCastTime","aiCastTotal"]:
		enemy.erase(key)
	enemy.warning=0.0
	enemy.shotTimer=0.0

static func reset(enemy:Dictionary)->void:
	clear_warning(enemy)
	for key in ["aiMemory","aiX","aiY","aiAlert","aiRetreat","aiReturning","aiPhase","aiPhaseStage","aiTacticWait","aiTacticUses","aiGuarding","aiHunt","comboElement","comboTime","comboReady","injuryTime"]:
		enemy.erase(key)
	enemy.specialWait=5.0
	enemy.enraged=false

static func remember(enemy:Dictionary,point:Vector2i,seconds:float)->void:
	enemy.aiMemory=seconds
	enemy.aiX=point.x
	enemy.aiY=point.y
