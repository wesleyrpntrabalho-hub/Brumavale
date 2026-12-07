extends RefCounted
## Optional, deterministic regional crises. Only one active commission per character.
const Calendar=preload("res://game/world_calendar.gd")
const REGIONS={
	"cave":{"title":"Surto na Mina do Breu","target":3,"reward":18},
	"forest":{"title":"Predadores nas trilhas","target":4,"reward":24},
	"marsh":{"title":"Praga do pântano","target":4,"reward":30},
	"ruins":{"title":"Patrulha das ruínas","target":4,"reward":36},
	"isles":{"title":"Alarme nos recifes","target":5,"reward":42},
	"mountains":{"title":"Ameaça nas montanhas","target":5,"reward":48},
	"crypt":{"title":"A vigília dos mortos","target":5,"reward":54},
	"eclipse":{"title":"Incursão do eclipse","target":6,"reward":60},
}
static func region(map:Dictionary)->String:
	var id:String=str(map.get("root_region",map.get("id","")))
	return id if REGIONS.has(id) else ""
static func day(p:Dictionary)->int:return int(p.get("worldDay",1))
static func phase(id:String,p:Dictionary)->String:
	var offset:int=0
	for letter in id:offset+=letter.unicode_at(0)
	return ["shortage","caravan","calm"][posmod(day(p)+offset,3)]
static func normalize(p:Dictionary)->void:
	var raw:Variant=p.get("chronicle",{})
	var old:Dictionary=raw if raw is Dictionary else {}
	var memory:Dictionary={}
	var visits:Variant=old.get("visits",{})
	if visits is Dictionary:
		for key in visits:
			if memory.size()>=512:break
			var value:Variant=visits[key]
			if key is String and key.length()<=160 and (value is int or value is float):
				if is_finite(float(value)):memory[key]=clampi(int(value),1,3)
	var record:Dictionary={}
	var active:Variant=old.get("active",{})
	if active is Dictionary:
		var id:String=str(active.get("region",""))
		var expires:Variant=active.get("expires",0)
		var progress:Variant=active.get("progress",0)
		if REGIONS.has(id) and (expires is int or expires is float) and is_finite(float(expires)) and (progress is int or progress is float) and is_finite(float(progress)):
			var ending:int=int(expires)
			if ending>=Calendar.slot(p) and ending<=Calendar.slot(p)+4:
				record={"region":id,"expires":ending,"progress":clampi(int(progress),0,int(REGIONS[id].target))}
	var done:Dictionary={}
	var history:Variant=old.get("done",{})
	if history is Dictionary:
		for id in REGIONS:
			var value:Variant=history.get(id,0)
			if (value is int or value is float) and is_finite(float(value)) and int(value)==day(p):done[id]=day(p)
	p.chronicle={"visits":memory,"active":record,"done":done}
static func visit(p:Dictionary,map:String,id:String)->int:
	var memory:Dictionary=p.chronicle.visits
	var key:String=map+"|"+id
	var count:int=int(memory.get(key,0))
	if count>0 or memory.size()<512:memory[key]=mini(3,count+1)
	return count
static func expire(p:Dictionary)->bool:
	if not p.chronicle.active.is_empty() and Calendar.slot(p)>int(p.chronicle.active.expires):
		p.chronicle.active={}
		return true
	return false
static func accept(p:Dictionary,id:String)->bool:
	expire(p)
	if not REGIONS.has(id) or not p.chronicle.active.is_empty() or int(p.chronicle.done.get(id,0))==day(p):return false
	p.chronicle.active={"region":id,"expires":Calendar.slot(p)+3,"progress":0}
	return true
static func defeat(p:Dictionary,id:String)->void:
	expire(p)
	var active:Dictionary=p.chronicle.active
	if active.get("region","")==id and REGIONS.has(id):active.progress=mini(int(REGIONS[id].target),int(active.progress)+1)
static func claim(p:Dictionary)->int:
	expire(p)
	var active:Dictionary=p.chronicle.active
	var id:String=active.get("region","")
	if not REGIONS.has(id) or int(active.progress)<int(REGIONS[id].target) or int(p.chronicle.done.get(id,0))==day(p):return 0
	p.chronicle.done[id]=day(p)
	p.chronicle.active={}
	return int(REGIONS[id].reward)
static func market_factor(region_id:String,p:Dictionary)->float:
	if region_id.is_empty():return 1.0
	match phase(region_id,p):
		"shortage":return 1.12
		"caravan":return 0.9
		_:return 1.0
static func market_text(region_id:String,p:Dictionary)->String:
	match phase(region_id,p):
		"shortage":return "Escassez · suprimentos +12%"
		"caravan":return "Caravana chegou · suprimentos −10%"
		_:return "Abastecimento regular"

static func rare_factor(weather:String)->float:
	return 1.4 if weather in ["storm","mist","snow","ash"] else 1.0
