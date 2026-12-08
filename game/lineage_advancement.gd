extends RefCounted
## Mortal paths deepen a lineage without gods, class locks or new save format.
const Content=preload("res://game/content.gd")
const Mysteries=preload("res://game/mystery_rules.gd")
const Lineages=preload("res://game/lineage_rules.gd")
const LEVELS=[20,30,40]
const PRACTICE=[30,80,160]
const PATHS={
	"human":{
		"tempest":{"name":"Arcanista da Tempestade","boost":["spark","fire","storm"],"signature":{"id":"ascendance_human_tempest","name":"Cataclismo elétrico","short":"Cataclismo","element":"lightning","reach":4,"factor":2.8,"level":30,"cost":40,"delay":26.0,"desc":"Raios devastam uma área e interrompem brevemente o alvo.","racial":true,"ascendance":true,"area":2,"stun":0.6}},
		"warden":{"name":"Guardião Elemental","boost":["ice","earth","innate"],"signature":{"id":"ascendance_human_warden","name":"Prisão de cristal","short":"Prisão","element":"ice","reach":4,"factor":2.15,"level":30,"cost":40,"delay":26.0,"desc":"Congela o solo: dano em área e lentidão de 5s no alvo.","racial":true,"ascendance":true,"area":2,"slow":5.0}},
	},
	"sylvan":{
		"thorn":{"name":"Tecelão de Espinhos","boost":["thorn","vines","spores","forest"],"signature":{"id":"ascendance_sylvan_thorn","name":"Jardim carnívoro","short":"Jardim","element":"poison","reach":4,"factor":2.6,"level":30,"cost":40,"delay":26.0,"desc":"Uma floração tóxica engole os inimigos próximos.","racial":true,"ascendance":true,"area":2,"slow":3.0}},
		"sap":{"name":"Guardião da Seiva","boost":["sap","bark","innate"],"signature":{"id":"ascendance_sylvan_sap","name":"Coração de seiva","short":"Coração","element":"light","reach":0,"factor":0,"level":30,"cost":40,"delay":26.0,"desc":"Restaura 34% da vida e purifica veneno e queimadura.","racial":true,"ascendance":true,"heal":0.34,"cleanse":true}},
	},
	"forgekin":{
		"furnace":{"name":"Mestre da Fornalha","boost":["fist","forge","crack","tectonic"],"signature":{"id":"ascendance_forgekin_furnace","name":"Rio de metal","short":"Metal","element":"fire","reach":3,"factor":2.65,"level":30,"cost":40,"delay":26.0,"desc":"Metal em fusão abrasa um grupo.","racial":true,"ascendance":true,"area":2}},
		"basalt":{"name":"Colosso de Basalto","boost":["shard","wall","innate"],"signature":{"id":"ascendance_forgekin_basalt","name":"Bastião mineral","short":"Bastião","element":"earth","reach":0,"factor":0,"level":30,"cost":40,"delay":26.0,"desc":"Carapaça mineral reduz o dano por 8s.","racial":true,"ascendance":true,"guard":8.0}},
	},
	"veiled":{
		"night":{"name":"Predador da Penumbra","boost":["needle","illusion","drain","eclipse"],"signature":{"id":"ascendance_veiled_night","name":"Abismo faminto","short":"Abismo","element":"shadow","reach":4,"factor":2.65,"level":30,"cost":40,"delay":26.0,"desc":"Dilacera o alvo e seus vizinhos; drena 45% do dano real ao alvo principal.","racial":true,"ascendance":true,"area":1,"leech":0.45}},
		"mirror":{"name":"Tecelão do Véu","boost":["mist","bind","innate"],"signature":{"id":"ascendance_veiled_mirror","name":"Corpo de neblina","short":"Miragem","element":"shadow","reach":0,"factor":0,"level":30,"cost":40,"delay":26.0,"desc":"Evita impactos diretos por 3s, sem teletransportar.","racial":true,"ascendance":true,"evade":3.0}},
	},
	"tideborn":{
		"winter":{"name":"Herdeiro do Inverno","boost":["water","current","avalanche","tsunami"],"signature":{"id":"ascendance_tideborn_winter","name":"Mar congelado","short":"Geada","element":"ice","reach":4,"factor":2.6,"level":30,"cost":40,"delay":26.0,"desc":"Uma onda glacial fere um grupo e retarda o alvo.","racial":true,"ascendance":true,"area":2,"slow":4.0}},
		"reef":{"name":"Guardião do Recife","boost":["mist","shield","innate"],"signature":{"id":"ascendance_tideborn_reef","name":"Fonte das profundezas","short":"Fonte","element":"light","reach":0,"factor":0,"level":30,"cost":40,"delay":26.0,"desc":"Restaura 36% da vida, removendo queimadura e veneno.","racial":true,"ascendance":true,"heal":0.36,"cleanse":true}},
	},
	"astral":{
		"star":{"name":"Arauto Estelar","boost":["ray","orb","stars"],"signature":{"id":"ascendance_astral_star","name":"Supernova","short":"Supernova","element":"lightning","reach":4,"factor":2.8,"level":30,"cost":40,"delay":26.0,"desc":"Uma erupção de luz atinge uma grande área.","racial":true,"ascendance":true,"area":2}},
		"gravity":{"name":"Tecelão da Gravidade","boost":["pulsar","gravity","phase","innate"],"signature":{"id":"ascendance_astral_gravity","name":"Singularidade","short":"Singular","element":"earth","reach":4,"factor":2.25,"level":30,"cost":40,"delay":26.0,"desc":"Dobra o peso da matéria na região do alvo.","racial":true,"ascendance":true,"area":2,"slow":5.0,"stun":0.6}},
	},
	"orc":{
		"rage":{"name":"Vanguarda da Fúria","boost":["strike","whirl","eruption","rage"],"signature":{"id":"ascendance_orc_rage","name":"Quebra-montanhas","short":"Quebrar","element":"earth","reach":1,"factor":2.95,"level":30,"cost":40,"delay":26.0,"desc":"Esmaga a terra ao redor e interrompe o alvo.","racial":true,"ascendance":true,"area":2,"self_area":true,"stun":1.2}},
		"blood":{"name":"Guardião do Sangue","boost":["cry","blood","innate"],"signature":{"id":"ascendance_orc_blood","name":"Sangue indomável","short":"Vigor","element":"physical","reach":0,"factor":0,"level":30,"cost":40,"delay":26.0,"desc":"Resiste à exaustão e recupera 36% da vida.","racial":true,"ascendance":true,"heal":0.36}},
	},
	"goblin":{
		"corrosion":{"name":"Alquimista da Corrosão","boost":["dart","bomb","chain","innate"],"signature":{"id":"ascendance_goblin_corrosion","name":"Caldeirão corrosivo","short":"Caldeirão","element":"poison","reach":4,"factor":2.65,"level":30,"cost":40,"delay":26.0,"desc":"Cria uma explosão corrosiva na região do alvo.","racial":true,"ascendance":true,"area":2}},
		"saboteur":{"name":"Sabotador da Bruma","boost":["glue","smoke","elixir"],"signature":{"id":"ascendance_goblin_saboteur","name":"Vapor paralisante","short":"Vapor","element":"poison","reach":4,"factor":2.05,"level":30,"cost":40,"delay":26.0,"desc":"Vapor tóxico atinge uma área e retarda o alvo por 6s.","racial":true,"ascendance":true,"area":2,"slow":6.0}},
	},
	"troll":{
		"bog":{"name":"Algoz do Pântano","boost":["clay","slime","swamp","quake"],"signature":{"id":"ascendance_troll_bog","name":"Brejo devorador","short":"Devorar","element":"poison","reach":3,"factor":2.7,"level":30,"cost":40,"delay":26.0,"desc":"Um terreno tóxico devora o grupo e retarda a presa.","racial":true,"ascendance":true,"area":2,"slow":4.0}},
		"flesh":{"name":"Regenerante de Carne","boost":["shell","regen","innate"],"signature":{"id":"ascendance_troll_flesh","name":"Recomposição visceral","short":"Recompor","element":"earth","reach":0,"factor":0,"level":30,"cost":40,"delay":26.0,"desc":"Reconstrói a própria carne, restaurando 40% da vida.","racial":true,"ascendance":true,"heal":0.4}},
	},
	"undead":{
		"bone":{"name":"Mestre das Ossadas","boost":["bone","armor","skeleton","revenant"],"signature":{"id":"ascendance_undead_bone","name":"Erguer guardião fúnebre","short":"Guardião","element":"shadow","reach":0,"factor":0,"level":30,"cost":40,"delay":45.0,"desc":"Invoca um guardião fúnebre por 20s, mais poderoso. Um lacaio por vez.","racial":true,"ascendance":true,"summon":{"name":"Guardião fúnebre","duration":20.0,"factor":0.9}}},
		"soul":{"name":"Ceifador de Almas","boost":["plague","soul","innate"],"signature":{"id":"ascendance_undead_soul","name":"Colheita de almas","short":"Colheita","element":"shadow","reach":4,"factor":2.75,"level":30,"cost":40,"delay":26.0,"desc":"Fere inimigos e recupera 50% do dano real ao alvo principal.","racial":true,"ascendance":true,"area":2,"leech":0.5}},
	},
	"dragonkin":{
		"flame":{"name":"Herança da Chama","boost":["claw","breath","wrath","innate"],"signature":{"id":"ascendance_dragonkin_flame","name":"Dilúvio de brasas","short":"Dilúvio","element":"fire","reach":4,"factor":2.8,"level":30,"cost":40,"delay":26.0,"desc":"Sopro colossal incendeia uma região inteira.","racial":true,"ascendance":true,"area":2}},
		"storm":{"name":"Herança da Tormenta","boost":["scale","frost","thunder"],"signature":{"id":"ascendance_dragonkin_storm","name":"Tempestade de presas","short":"Tormenta","element":"lightning","reach":4,"factor":2.65,"level":30,"cost":40,"delay":26.0,"desc":"Raios e geada atingem uma grande área.","racial":true,"ascendance":true,"area":2,"slow":3.0}},
	},
	"demon":{
		"flame":{"name":"Flagelo Infernal","boost":["hellfire","inferno","innate"],"signature":{"id":"ascendance_demon_flame","name":"Forno abissal","short":"Forno","element":"fire","reach":4,"factor":2.85,"level":30,"cost":40,"delay":26.0,"desc":"Abre uma erupção de fogo sob um grupo de inimigos.","racial":true,"ascendance":true,"area":2}},
		"dominion":{"name":"Dominador da Carne","boost":["curse","claw","possess","carapace"],"signature":{"id":"ascendance_demon_dominion","name":"Domínio profano","short":"Domínio","element":"shadow","reach":4,"factor":0,"level":30,"cost":40,"delay":42.0,"desc":"Domina uma criatura comum por 9s. Chefes, elites, raros e eventos são imunes.","racial":true,"ascendance":true,"possess":9.0}},
	},
}

static func race_of(player:Dictionary)->String:
	return str(player.get("avatar",{}).get("race","human"))

static func options(race:String)->Dictionary:
	return PATHS.get(race,{})

static func normalize(player:Dictionary)->void:
	var race:String=race_of(player)
	var old:Variant=player.get("lineageMastery",{})
	var data:Dictionary=old if old is Dictionary and old.get("race")==race else {}
	var raw:Variant=data.get("practice",0)
	var count:int=clampi(int(clampf(float(raw),0,PRACTICE[2])),0,PRACTICE[2]) if (raw is int or raw is float) and is_finite(float(raw)) else 0
	var path:String=str(data.get("path",""))
	player.lineageMastery={"race":race,"practice":count,"path":path if options(race).has(path) else ""}
	if rank(player)<1:player.lineageMastery.path=""

static func practice(player:Dictionary)->int:
	var data:Dictionary=player.get("lineageMastery",{})
	return int(data.get("practice",0)) if data.get("race")==race_of(player) else 0

static func rank(player:Dictionary)->int:
	var result:int=0
	for i in range(LEVELS.size()):
		if int(player.get("level",1))>=LEVELS[i] and practice(player)>=PRACTICE[i]:result=i+1
	return result

static func selected(player:Dictionary)->String:
	var data:Dictionary=player.get("lineageMastery",{})
	var id:String=str(data.get("path",""))
	return id if data.get("race")==race_of(player) and options(race_of(player)).has(id) and rank(player)>=1 else ""

static func active(player:Dictionary)->Dictionary:
	return options(race_of(player)).get(selected(player),{})

static func train(player:Dictionary)->bool:
	if practice(player)>=PRACTICE[2]:return false
	player.lineageMastery.practice+=1
	return true

static func select_path(player:Dictionary,id:String)->bool:
	if rank(player)<1 or not options(race_of(player)).has(id) or selected(player)==id:return false
	player.lineageMastery.path=id
	return true

static func empowered(data:Dictionary,degree:int,scale:float)->Dictionary:
	var result:Dictionary=data.duplicate(true)
	var multiplier:float=1.0+scale
	if result.get("factor",0)>0:result.factor=float(result.factor)*multiplier
	for key in ["heal","leech","manaGain"]:
		if result.has(key):result[key]=minf(.65,float(result[key])*multiplier)
	for key in ["guard","evade","slow"]:
		if result.has(key):result[key]=float(result[key])*multiplier
	if result.has("stun"):result.stun=minf(2.0,float(result.stun)*multiplier)
	if result.has("possess"):result.possess=minf(10.0,float(result.possess)+degree*0.5)
	if result.has("summon"):
		result.summon.factor=float(result.summon.factor)*multiplier
		result.summon.duration=minf(23.0,float(result.summon.duration)+degree)
	var details:PackedStringArray=[]
	if result.get("factor",0)>0:details.append("dano x%.2f"%result.factor)
	for key in ["heal","leech","manaGain"]:
		if result.has(key):details.append("%s %.0f%%"%[{"heal":"cura","leech":"dreno","manaGain":"mana"}[key],float(result[key])*100])
	for key in ["guard","evade","slow","stun","possess"]:
		if result.has(key):details.append("%s %.1fs"%[{"guard":"guarda","evade":"evasão","slow":"lentidão","stun":"atordoamento","possess":"possessão"}[key],result[key]])
	if result.has("summon"):details.append("lacaio %.0fs · força x%.2f"%[result.summon.duration,result.summon.factor])
	result.desc+=" · Aprimorado: "+", ".join(details)+"."
	result["evolved"]=true
	return result

const HEAL_ID:="universal_heal"

static func staff_equipped(player:Dictionary)->bool:
	var weapon:String=str(player.get("equipment",{}).get("weapon",""))
	return Content.ITEMS.get(weapon,{}).get("branch","")=="staff"

static func magic_multiplier(player:Dictionary)->float:
	var arcane:float=clampf(float(player.get("passives",{}).get("arcane",0)),0,20)
	var staff:float=clampf(float(player.get("mastery",{}).get("staff",0)),0,60)
	# The staff bonus is only active while wielding a staff. Arcanismo is a
	# lasting skill gained naturally by spells/runes and staff strikes.
	return 1.0+arcane*.008+(staff*.007 if staff_equipped(player) else 0.0)

static func _channel(player:Dictionary,base:Dictionary)->Dictionary:
	if base.is_empty():return base
	var data:Dictionary=base.duplicate(true)
	var multiplier:float=magic_multiplier(player)
	if multiplier<=1.0:return data
	var magical:bool=data.get("element","physical")!="physical"
	if magical and float(data.get("factor",0))>0:data.factor=float(data.factor)*multiplier
	if data.has("heal"):data.heal=minf(.65,float(data.heal)*multiplier)
	if magical and data.has("leech"):data.leech=minf(.65,float(data.leech)*multiplier)
	if magical and data.has("summon"):data.summon.factor=float(data.summon.factor)*multiplier
	if magical or data.has("heal"):
		data.desc+=" · Arcanismo/cajado: +%d%% potência."%roundi((multiplier-1.0)*100)
	return data

static func universal_heal(player:Dictionary)->Dictionary:
	var fraction:float=.12+(minf(60,float(player.get("mastery",{}).get("staff",0)))*.0015 if staff_equipped(player) else 0.0)
	fraction=minf(.40,fraction*magic_multiplier(player))
	return {"id":HEAL_ID,"name":"Cura universal","short":"Cura","level":1,"cost":10,"delay":6.0,"reach":0,"element":"light","factor":0,"heal":fraction,"desc":"Restaura %.0f%% da vida. Evolui com Arcanismo e com maestria de cajado quando equipado."%(fraction*100.0)}

static func ability(player:Dictionary,id:String)->Dictionary:
	if id==HEAL_ID:return universal_heal(player)
	var race:String=race_of(player)
	var path:Dictionary=active(player)
	var degree:int=rank(player)
	if not path.is_empty() and degree>=2 and path.signature.id==id:
		var result:Dictionary=empowered(path.signature,1,.15) if degree>=3 else path.signature.duplicate(true)
		if awakened(player):
			result.cost=maxi(1,int(result.cost)-5)
			result.desc+=" · Despertar: −5 mana."
		return _channel(player,result)
	var base:Dictionary=Lineages.ability(race,id)
	if base.is_empty() or path.is_empty():return _channel(player,base)
	var suffix:String="innate" if id=="racial_"+race else id.trim_prefix("lineage_"+race+"_")
	return _channel(player,empowered(base,degree,.08*degree) if suffix in path.boost else base)

static func signature(player:Dictionary)->Dictionary:
	var path:Dictionary=active(player)
	if path.is_empty() or rank(player)<2:return {}
	return ability(player,path.signature.id)

static func boosted_names(race:String,path:Dictionary)->String:
	var names:PackedStringArray=[]
	for suffix in path.boost:
		var spec:Dictionary=Lineages.ability(race,"racial_"+race if suffix=="innate" else "lineage_"+race+"_"+suffix)
		if not spec.is_empty():names.append(spec.name)
	return ", ".join(names)

static func solved_mysteries(player:Dictionary)->int:
	var flags:Dictionary=player.get("exploration",{}).get("flags",{})
	var count:int=0
	for id in Mysteries.CASES:
		if flags.get(Mysteries.site_id(id,2),false):count+=1
	return count

static func awakened(player:Dictionary)->bool:
	return rank(player)>=3 and not selected(player).is_empty() and solved_mysteries(player)>=2

# An awakened lineage manifests a temporary physical form, not a permanent
# class restriction. Bonuses are multiplicative and limited to its elements.
const FORMS={
	"human":{"name":"Avatar Elemental","elements":["fire","ice","lightning","earth"],"power":1.22,"incoming":0.95,"motif":"elements"},
	"sylvan":{"name":"Ent Ancestral","elements":["earth","poison"],"power":1.17,"incoming":0.82,"motif":"branches"},
	"forgekin":{"name":"Titã de Basalto","elements":["earth","fire"],"power":1.15,"incoming":0.72,"move":1.12,"motif":"stone"},
	"veiled":{"name":"Espectro do Véu","elements":["shadow"],"power":1.25,"move":0.78,"motif":"mist"},
	"tideborn":{"name":"Leviatã das Marés","elements":["ice","light"],"power":1.22,"incoming":0.86,"motif":"waves"},
	"astral":{"name":"Entidade Celeste","elements":["lightning","light","earth"],"power":1.25,"incoming":0.93,"motif":"stars"},
	"orc":{"name":"Berserker Primordial","elements":["physical","earth"],"power":1.3,"incoming":0.92,"motif":"rage"},
	"goblin":{"name":"Mutante Alquímico","elements":["poison","fire"],"power":1.28,"move":0.86,"motif":"bubbles"},
	"troll":{"name":"Colosso do Brejo","elements":["earth","poison"],"power":1.15,"incoming":0.8,"leech":0.12,"motif":"moss"},
	"undead":{"name":"Lich Soberano","elements":["shadow","poison"],"power":1.23,"leech":0.18,"motif":"bones"},
	"dragonkin":{"name":"Aspecto do Dragão","elements":["fire","ice","lightning"],"power":1.26,"incoming":0.87,"motif":"wings"},
	"demon":{"name":"Ascensão Infernal","elements":["fire","shadow"],"power":1.3,"leech":0.12,"motif":"horns"},
}
static func form(player:Dictionary)->Dictionary:
	return FORMS.get(race_of(player),FORMS.human)
