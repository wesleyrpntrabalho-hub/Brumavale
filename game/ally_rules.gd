extends RefCounted
## Named allies have independent supplies, equipment and rank. No passive XP,
## no solo kills, no resurrecting on travel or reloading a save.
const CAP=10
const VIGOR=12
const MODES={"follow":"Seguir","support":"Apoiar combate","retreat":"Retaguarda"}
const ALLIES={
	"brann":{"name":"Brann","role":"Defensor","town":"village","level":6,"cost":140,"hp":75,"weapon":"sword","classId":"guardian","skin":"#bd987b","hair":"#5c4437","tunic":"#6d8581","text":"Ex-guarda da Vila. Intercepta parte dos golpes próximos, gastando vida e vigor."},
	"lyra":{"name":"Lyra","role":"Arqueira","town":"harbor","level":10,"cost":220,"hp":55,"weapon":"bow","classId":"scout","skin":"#d2ac89","hair":"#513c32","tunic":"#8b7555","text":"Batedora das Marés. Dispara após seus golpes, sem poder finalizar inimigos."},
	"mira":{"name":"Mira","role":"Mística","town":"capital","level":14,"cost":320,"hp":60,"weapon":"staff","classId":"mystic","skin":"#b18d72","hair":"#b4acb9","tunic":"#776e9b","text":"Aprendiz da Aurora. Cura pequenas feridas durante o combate, gastando vigor."},
}

static func max_hp(id:String,record:Dictionary)->int:
	return int(ALLIES[id].hp)+6*(int(record.level)-1)+8*int(record.armor)

static func threshold(level:int)->int:
	return 18+level*12

static func fresh(id:String)->Dictionary:
	return {"level":1,"xp":0,"hp":ALLIES[id].hp,"vigor":VIGOR,"weapon":0,"armor":0,"mode":"follow"}

static func bounded(value:Variant,lo:int,hi:int,fallback:int)->int:
	if not (value is int or value is float) or not is_finite(float(value)): return fallback
	return int(clampf(float(value),lo,hi))

static func normalize(p:Dictionary)->void:
	var raw:Variant=p.get("allies",{})
	var known:Dictionary={}
	for id in ALLIES:
		if not raw is Dictionary or not raw.get(id) is Dictionary: continue
		var old:Dictionary=raw[id]
		var r:Dictionary=fresh(id)
		r.level=bounded(old.get("level"),1,CAP,1)
		r.xp=bounded(old.get("xp"),0,threshold(r.level)-1,0) if r.level<CAP else 0
		r.weapon=bounded(old.get("weapon"),0,2,0)
		r.armor=bounded(old.get("armor"),0,2,0)
		r.hp=bounded(old.get("hp"),0,max_hp(id,r),0)
		r.vigor=bounded(old.get("vigor"),0,VIGOR,0)
		r.mode=str(old.get("mode","follow")) if MODES.has(old.get("mode")) else "follow"
		known[id]=r
	p.allies=known
	p.activeAlly=str(p.get("activeAlly","")) if known.has(p.get("activeAlly")) else ""

static func gear_cost(rank:int)->Dictionary:
	return {"gold":60+rank*55,"ore":4+rank*4}

static func rest_cost(record:Dictionary)->int:
	return 12+int(record.level)*2
