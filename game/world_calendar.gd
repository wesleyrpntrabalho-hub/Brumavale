extends RefCounted
## Local weather fronts and gathering opportunities; simulation time, not wall time.
const PERIOD:=360
const CLIMATES={
	"clear":["clear","clear","mist","rain"],
	"mist":["mist","mist","rain","clear"],
	"rain":["rain","rain","mist","clear"],
	"coast":["coast","coast","rain","clear"],
}
const NAMES={"clear":"Céu aberto","mist":"Névoa","rain":"Chuva","coast":"Brisa marítima","cave":"Subterrâneo","snow":"Neve","sand":"Areia","storm":"Tempestade","ash":"Cinzas"}
const WINDOWS=["Madrugada","Manhã","Tarde","Noite"]
const OPPORTUNITY={"rain":"herbalism","coast":"fishing","clear":"woodcutting","mist":"herbalism"}
const OPPORTUNITY_TEXT={"herbalism":"Ervas favorecidas pela umidade","fishing":"Cardumes próximos à costa","woodcutting":"Madeira seca e fácil de recolher"}

static func prepare(player:Dictionary)->void:
	var raw:Variant=player.get("worldDay",1)
	player.worldDay=clampi(int(raw),1,1000000) if (raw is int or raw is float) and is_finite(float(raw)) else 1
	var minutes:Variant=player.get("worldMinutes",480.0)
	player.worldMinutes=fposmod(float(minutes),1440.0) if (minutes is int or minutes is float) and is_finite(float(minutes)) else 480.0

static func advance(player:Dictionary,minutes:float)->void:
	var total:float=float(player.get("worldMinutes",480.0))+maxf(0.0,minutes)
	player.worldDay=mini(1000000,int(player.get("worldDay",1))+floori(total/1440.0))
	player.worldMinutes=fposmod(total,1440.0)

static func slot(player:Dictionary)->int:
	return (int(player.get("worldDay",1))-1)*4+clampi(floori(float(player.get("worldMinutes",480))/PERIOD),0,3)

static func weather(map:Dictionary,player:Dictionary,offset:int=0)->String:
	var base:String=map.get("weather","clear")
	if not CLIMATES.has(base) or map.get("id","")=="home": return base
	var s:int=slot(player)+offset
	# Keep the opening morning familiar; thereafter fronts pass every six hours.
	if s==1: return base
	var phase:int=0
	for letter in str(map.get("id","")): phase=(phase+letter.unicode_at(0))%4
	return CLIMATES[base][posmod(s+floori(float(s)/4)+phase,4)]

static func opportunity(map:Dictionary,player:Dictionary,offset:int=0)->String:
	var w:String=weather(map,player,offset)
	var kind:String=OPPORTUNITY.get(w,"")
	if map.get("id","")=="home": return ""
	for node in map.get("resources",[]):
		if node.kind==kind: return kind
	return ""

static func yield_bonus(map:Dictionary,player:Dictionary,kind:String)->int:
	return 1 if kind==opportunity(map,player) and int(player.get("professions",{}).get(kind,{}).get("level",0))>=7 else 0

static func summary(map:Dictionary,player:Dictionary,offset:int=0)->String:
	var kind:=opportunity(map,player,offset)
	return str(NAMES.get(weather(map,player,offset),"Normal"))+(" · "+OPPORTUNITY_TEXT[kind]+" (+1 no nível 7)" if not kind.is_empty() else "")

static func period_name(player:Dictionary,offset:int=0)->String:
	var s:=slot(player)+offset
	return "Dia %d · %s" % [floori(float(s)/4)+1,WINDOWS[posmod(s,4)]]
