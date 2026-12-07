extends RefCounted
## The new era: deterministic civilian identities, persistent bonds and the
## optional three-chapter legacy. Existing campaign remains intact.
const Cal=preload("res://game/world_calendar.gd")
const PERSONALITIES=["Prudente","Generoso","Ambicioso","Curioso","Reservado","Orgulhoso"]
const VALUES=["segurança","solidariedade","prestígio","conhecimento","privacidade","honra"]
const VOICES=["Não arrisque suas reservas por uma promessa.","Ninguém sobrevive à Bruma sozinho.","Uma cidade cresce pela iniciativa de seus moradores.","Há uma história por trás de cada ruína.","Prefiro ouvir antes de confiar.","Um nome vale mais que uma bolsa de moedas."]
const ENDINGS={
	"seal":{"name":"Concórdia dos Selos","text":"As novas nações mantêm os selos em custódia coletiva. O poder fica dividido entre elas.","reward":"greater_health"},
	"free":{"name":"Horizonte Livre","text":"As âncoras deixam de comandar as terras distantes. Cada povo assume a responsabilidade por seu futuro.","reward":"greater_mana"},
	"guard":{"name":"Vigília Unida","text":"Você funda uma vigília entre continentes, reunindo guardas e estudiosos para conter a Bruma.","reward":"rune_ward"}
}
static func normalize(p:Dictionary)->void:
	var raw:Variant=p.get("era",{})
	var old:Dictionary=raw if raw is Dictionary else {}
	var bonds:Dictionary={}
	var prior:Variant=old.get("bonds",{})
	if prior is Dictionary:
		for key in prior:
			if bonds.size()>=256 or not key is String or key.length()>120 or not prior[key] is Dictionary:continue
			var a:Dictionary=prior[key]
			var trust:Variant=a.get("trust",0);var day:Variant=a.get("day",0)
			bonds[key]={"trust":clampi(int(trust),-5,10) if (trust is int or trust is float) and is_finite(float(trust)) else 0,"day":clampi(int(day),0,1000000) if (day is int or day is float) and is_finite(float(day)) else 0}
	var ending:String=str(old.get("ending",""))
	p.era={"bonds":bonds,"ending":ending if ENDINGS.has(ending) else ""}
static func temperament(id:String)->int:return posmod(hash(id),PERSONALITIES.size())
static func relation(a:String,b:String)->String:
	var x:int=temperament(a);var y:int=temperament(b)
	return "aliado" if x==y or posmod(x-y,6) in [1,5] else ("rival" if posmod(x-y,6)==3 else "conhecido")
static func bond(p:Dictionary,map:String,id:String)->Dictionary:
	return p.get("era",{}).get("bonds",{}).get(map+":"+id,{"trust":0,"day":0})
static func respond(p:Dictionary,map:String,id:String,choice:String)->bool:
	if choice not in ["listen","aid","dismiss"]:return false
	var key:String=map+":"+id
	var a:Dictionary=bond(p,map,id).duplicate()
	if a.day==int(p.worldDay) or (not p.era.bonds.has(key) and p.era.bonds.size()>=256):return false
	a.day=int(p.worldDay)
	a.trust=clampi(int(a.trust)+(2 if choice=="aid" else (1 if choice=="listen" else -1)),-5,10)
	p.era.bonds[key]=a
	return true
static func chapter(p:Dictionary)->int:
	var flags:Dictionary=p.get("exploration",{}).get("flags",{})
	if not str(p.get("era",{}).get("ending","")).is_empty():return 4
	if flags.get("defeat:era-conclave-general",false):return 3
	if flags.get("defeat:era-auroral-general",false) and flags.get("defeat:era-saffron-general",false):return 2
	return 1 if int(p.get("level",1))>=45 else 0
