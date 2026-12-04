extends RefCounted
## Append-only real-world event calendar. Retired entries remain for trophies
## and the hunter's history. UTC seconds are shared by every installation.
const DURATION=864000
const EVENTS={
	"breu_202612":{
		"title":"A Sombra do Breu","name":"Varkul, a Sombra do Breu",
		"start":1796405400,"end":1797269400,
		"period":"04/12/2026, 14h30 — 14/12/2026, 14h30 (Brasília)",
		"level":12,"hp":6500,"type":"root_keeper","rank":"commander",
		"intro":"Mineiros encontraram escamas negras no interior da mina. Um antigo predador despertou e se refugiou sob o lago. Siga os vestígios antes que a Bruma o reclame.",
		"clues":[
			{"map":"cave","x":18,"y":33,"zone":"Veios Esquecidos","name":"Escama de obsidiana","text":"Uma escama negra riscou o minério. Marcas de arrasto seguem para as Galerias de Âmbar."},
			{"map":"amber_galleries","x":54,"y":37,"zone":"Ninho dos Besouros","name":"Ninho destruído","text":"As carapaças foram partidas por um predador muito maior. O rastro desce ao Lago das Raízes."},
			{"map":"root_lake","x":109,"y":45,"zone":"Lago do Guardião","name":"Rastro junto à água","text":"Escamas se prendem à margem. A criatura atravessou o Poço dos Ecos; leve uma corda e procure o Ninho do Eco."}
		],
		"arena":{"map":"echo_grotto","x":36,"y":22,"zone":"Ninho do Eco","name":"Covil de Varkul"},
		"spawn":{"x":40,"y":20},
		"trophy":"legend_breu_202612","gold":120,"xp":220,
	}
}

static func fresh()->Dictionary:
	return {"clues":[],"completed":false,"finished":0}

static func integer(value:Variant,lo:int,hi:int)->int:
	if not (value is int or value is float) or not is_finite(float(value)): return lo
	return int(clampf(float(value),lo,hi))

static func normalize(p:Dictionary)->void:
	var raw:Variant=p.get("legendary",{})
	var old:Dictionary=raw if raw is Dictionary else {}
	var records:Dictionary={}
	var previous:Variant=old.get("records",{})
	for id in EVENTS:
		var r:Dictionary=fresh()
		var saved:Variant=previous.get(id,{}) if previous is Dictionary else {}
		if saved is Dictionary:
			var seen:Variant=saved.get("clues",[])
			if seen is Array:
				for value in seen:
					if not (value is int or value is float) or not is_finite(float(value)) or value!=floor(value): continue
					var i:int=int(value)
					if i>=0 and i<EVENTS[id].clues.size() and i not in r.clues: r.clues.append(i)
			var finished:int=integer(saved.get("finished",0),0,4102444800)
			if saved.get("completed",false)==true and finished>=EVENTS[id].start and finished<EVENTS[id].end and r.clues.size()==EVENTS[id].clues.size():
				r.completed=true
				r.finished=finished
		records[id]=r
	p.legendary={"lastSeen":integer(old.get("lastSeen",0),0,4102444800),"records":records}

static func status(id:String,now:int)->String:
	var e:Dictionary=EVENTS[id]
	if now<e.start: return "upcoming"
	if now>=e.end: return "expired"
	return "active"

static func marker(id:String,index:int)->Dictionary:
	var e:Dictionary=EVENTS[id]
	var data:Dictionary=(e.arena if index<0 else e.clues[index]).duplicate()
	data.merge({"id":"legend-"+id+"-"+str(index),"kind":"legendary","event":id,"part":index})
	return data

static func remaining(seconds:int)->String:
	var mins:int=maxi(0,ceili(seconds/60.0))
	return "%dd %02dh %02dm"%[mins/1440,(mins/60)%24,mins%60]
