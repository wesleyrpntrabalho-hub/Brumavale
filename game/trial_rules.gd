extends RefCounted
## Permanent, optional three-wave trials. Only completed records are saved;
## an interrupted attempt cannot preserve a wounded wave or farm its rewards.
const TRIALS={
	"thorns":{
		"name":"Provação dos Espinhos","map":"forest","zone":"Trilha dos Espinhos","x":51,"y":34,"spawn":{"x":54,"y":35},
		"level":8,"seconds":180,"radius":12,"trophy":"trial_thorns_trophy","gold":65,"xp":120,
		"intro":"O bosque põe à prova quem deseja proteger suas trilhas. Resista às três criaturas sem abandonar o círculo.",
		"waves":[["wild_boar",600,"pawn","Javali dos Espinhos"],["giant_wasp",900,"general","Vespa do Juramento"],["treant",1500,"commander","Guardião dos Espinhos"]]
	},
	"urns":{
		"name":"Provação das Urnas","map":"crypt","zone":"Salão das Urnas","x":59,"y":36,"spawn":{"x":62,"y":38},
		"level":20,"seconds":260,"radius":12,"trophy":"trial_urns_trophy","gold":110,"xp":250,
		"intro":"As urnas do Vale guardam os juramentos de três sentinelas. Enfrente a vigília antes que o último sino toque.",
		"waves":[["tomb_scarab",1500,"pawn","Escaravelho Sepulcral"],["wandering_skeleton",2200,"general","Sentinela das Urnas"],["sepulcher_lord",3800,"commander","Senhor do Juramento"]]
	},
	"winter":{
		"name":"Provação do Inverno","map":"frozen_depths","zone":"Salão dos Espelhos","x":75,"y":45,"spawn":{"x":78,"y":46},
		"level":35,"seconds":360,"radius":12,"trophy":"trial_winter_trophy","gold":180,"xp":430,
		"intro":"Os espelhos da geleira refletem três ameaças. A última é a guardiã do frio eterno.",
		"waves":[["frost_mite",2600,"pawn","Ácaro da Geleira"],["glacial_fox",4000,"general","Raposa dos Espelhos"],["glacial_colossus",6900,"commander","Sentinela do Inverno"]]
	}
}

static func fresh()->Dictionary:
	return {"attempts":0,"complete":false,"remaining":0}

static func number(value:Variant,limit:int)->int:
	if not (value is int or value is float) or not is_finite(float(value)):return 0
	return int(clampf(float(value),0,limit))

static func normalize(p:Dictionary)->void:
	var raw:Variant=p.get("trials",{})
	var records:Dictionary={}
	for id in TRIALS:
		var old:Variant=raw.get(id,{}) if raw is Dictionary else {}
		var r:Dictionary=fresh()
		if old is Dictionary:
			r.attempts=number(old.get("attempts",0),1000000)
			r.complete=old.get("complete",false)==true and r.attempts>0
			r.remaining=number(old.get("remaining",0),TRIALS[id].seconds) if r.complete else 0
		records[id]=r
	p.trials=records

static func marker(id:String)->Dictionary:
	var s:Dictionary=TRIALS[id]
	return {"id":"trial-"+id,"kind":"trial","trial":id,"x":s.x,"y":s.y,"name":s.name}

static func clock(seconds:float)->String:
	var n:int=maxi(0,ceili(seconds))
	return "%02d:%02d"%[n/60,n%60]
