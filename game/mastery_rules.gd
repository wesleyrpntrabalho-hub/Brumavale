extends RefCounted
## Optional combat disciplines. All bonuses trade away another strength.
## The save stores only confirmed action counts and a single active discipline.
const NAMES = {
	"sword":["Lâmina Vigilante","Juramento do Duelista"],
	"shield":["Contra-ataque de Ferro","Baluarte da Vigília"],
	"bow":["Flecha Certeira","Cadência da Caçada"],
	"staff":["Canalização Contínua","Ritual de Éter"],
	"dagger":["Fio da Penumbra","Dança do Assassino"],
	"axe":["Gume Implacável","Fúria Controlada"],
	"spear":["Ponta Vigilante","Investida do Bastião"],
	"crossbow":["Mira do Batedor","Salva de Cerco"],
	"greatsword":["Gume Titânico","Ritmo do Colosso"],
}
const PATHS = ["strike","technique"]
const HITS = [100,350]
const CASTS = [20,60]
const MASTERY = [8,18]
const LEVEL = [12,25]
const TECHNIQUE = [2,4]

static func limit(path:String)->int:
	return HITS[1] if path=="strike" else CASTS[1]

static func requirements(path:String,degree:int)->int:
	return HITS[degree-1] if path=="strike" else CASTS[degree-1]

static func name_of(branch:String,path:String)->String:
	return str(NAMES[branch][PATHS.find(path)])

static func eligible(player:Dictionary,branch:String)->bool:
	return int(player.get("level",1))>=10 and int(player.get("mastery",{}).get(branch,0))>=5

static func count(player:Dictionary,branch:String,path:String)->int:
	return int(player.get("disciplines",{}).get(branch,{}).get(path,0))

static func rank(player:Dictionary,branch:String,path:String)->int:
	if not NAMES.has(branch) or path not in PATHS: return 0
	for i in [1,0]:
		if int(player.get("level",1))>=LEVEL[i] and int(player.get("mastery",{}).get(branch,0))>=MASTERY[i] and int(player.get("skills",{}).get(branch,0))>=TECHNIQUE[i] and count(player,branch,path)>=requirements(path,i+1):
			return i+1
	return 0

static func normalize(player:Dictionary)->void:
	var raw:Variant=player.get("disciplines",{})
	var data:Dictionary={}
	for branch in NAMES:
		var old:Variant=raw.get(branch,{}) if raw is Dictionary else {}
		data[branch]={}
		for path in PATHS:
			var value:Variant=old.get(path,0) if old is Dictionary else 0
			data[branch][path]=clampi(int(value),0,limit(path)) if (value is int or value is float) and is_finite(float(value)) else 0
	player.disciplines=data
	var active:Variant=player.get("discipline",{})
	var branch:String=str(active.get("branch","")) if active is Dictionary else ""
	var path:String=str(active.get("path","")) if active is Dictionary else ""
	player.discipline={"branch":branch,"path":path} if rank(player,branch,path)>0 else {}

static func modifiers(player:Dictionary)->Dictionary:
	var a:Dictionary=player.get("discipline",{})
	var degree:int=rank(player,str(a.get("branch","")),str(a.get("path","")))
	if degree==0: return {"basic":1.0,"skill":1.0,"cost":1.0,"delay":1.0}
	if a.path=="strike":
		return {"basic":1.0+0.04*degree,"skill":1.0-0.05*degree,"cost":1.0+0.075*degree,"delay":1.0}
	return {"basic":1.0-0.06*degree,"skill":1.0+0.025*degree,"cost":1.0+0.05*degree,"delay":1.0-0.05*degree}

static func description(path:String,degree:int)->String:
	if path=="strike":
		return "Ataques básicos +%d%% · dano direto de técnicas −%d%% · custo de mana +%s%%." % [4*degree,5*degree,str(7.5*degree)]
	return "Ataques básicos −%d%% · dano direto de técnicas +%s%% · recarga −%d%% · mana +%d%%." % [6*degree,str(2.5*degree),5*degree,5*degree]
