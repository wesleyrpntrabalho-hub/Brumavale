extends RefCounted
## Fixed inhabitants: appearance and name are based on the map and person ID,
## not game time. Authored quest names and all entity IDs are preserved.
const A=preload("res://game/ancestry_rules.gd")
const L=preload("res://game/living_world.gd")
const FIRST={
	"human":["Alda","Beren","Cira","Doran","Elen","Faron","Gilda","Hugo","Isla","Joren","Kara","Leto"],
	"sylvan":["Ael","Lira","Eris","Thalen","Ilyra","Vael","Neris","Elwyn","Sael","Ryn","Maelis","Fael"],
	"forgekin":["Durg","Brunna","Keld","Torga","Harn","Orda","Toren","Dagna","Grom","Bera","Durn","Runa"],
	"veiled":["Nyx","Veyra","Syr","Mira","Oryn","Nhal","Sen","Velka","Tess","Iven","Esh","Ryl"],
	"tideborn":["Neris","Maera","Sail","Tarin","Vella","Naro","Eira","Rell","Orel","Maren","Tessa","Luar"],
	"astral":["Ael","Iren","Seth","Lyra","Sol","Astra","Niv","Eos","Cyra","Orin","Vega","Tiel"],
	"orc":["Gorak","Rokka","Brak","Ugra","Thok","Magra","Ghor","Varka","Drak","Urga","Krag","Tora"],
	"goblin":["Nib","Vix","Grek","Fenn","Zik","Pip","Ruk","Brix","Tik","Nakka","Snik","Kez"],
	"troll":["Mogha","Urr","Vog","Gurma","Rok","Mura","Thun","Borg","Ogna","Ruma","Groh","Vur"],
	"undead":["Sera","Vor","Neril","Ashen","Ira","Mort","Keth","Vel","Nema","Reth","Ivor","Sel"],
	"dragonkin":["Ishkar","Rhaela","Vark","Saryx","Khar","Thyra","Zarik","Varesh","Krya","Drax","Sethyr","Nyr"],
	"demon":["Eshra","Reth","Malth","Zara","Vesh","Azh","Nerath","Kora","Thara","Morn","Vrax","Iska"]
}
const BYNAME={
	"human":["do Vale","da Ponte","da Torre","da Trilha","Pedral","Cinzel","da Aurora","do Freixo"],
	"sylvan":["Folha","Raiz","Orvalho","Espinho","Semente","da Seiva","Vento","Líquen"],
	"forgekin":["Bigorna","Cobre","Basalto","Calcário","Granito","Martelo","Cinzel","Ferro"],
	"veiled":["Lanterna","Véu","Sombra","Eco","da Viela","Neblina","da Noite","do Pátio"],
	"tideborn":["Recife","Maré","das Redes","Coral","da Vela","da Espuma","do Cais","das Ondas"],
	"astral":["do Zênite","Lente","da Lua","do Meridiano","da Estrela","do Eclipse","do Relógio","do Horizonte"],
	"orc":["da Forja","do Clã","Presa","do Escudo","da Paliçada","da Pele","do Pátio","da Vigia"],
	"goblin":["Parafuso","Guincho","Catraca","Breu","Minério","Sucata","da Roda","Garra"],
	"troll":["do Brejo","Musgo","da Canoa","da Lama","das Garças","do Junco","do Poço","das Ilhas"],
	"undead":["da Memória","da Lâmpada","do Arquivo","do Silêncio","Ossário","da Inscrição","do Relicário","de Mármore"],
	"dragonkin":["da Escama","do Mirante","da Geada","do Ninho","da Crista","da Ponte","da Vigília","do Gelo"],
	"demon":["da Brasa","do Vidro","das Cinzas","da Máscara","do Basalto","do Filtro","da Galeria","do Ferro"]
}
# Heritage pigments, clothing and accessories are regional rather than uniform.
const CLOTH={
	"human":["#50656b","#8a6543","#465565","#7b474a","#5a6852","#343943"],
	"sylvan":["#45634a","#657d47","#876746","#375f59","#92956c","#4f4837"],
	"forgekin":["#635d58","#7c6044","#594b40","#72818a","#815b51","#3f434c"],
	"veiled":["#4a3a61","#675875","#8f7898","#35313e","#615e79","#59444c"],
	"tideborn":["#396b7b","#548b88","#426068","#a28b6c","#385269","#7c927a"],
	"astral":["#646b9b","#9a91b3","#4c536e","#b3a999","#786085","#45496a"],
	"orc":["#75523d","#5b6540","#8e7850","#605043","#424d3b","#76504b"],
	"goblin":["#7c7960","#867044","#4e5650","#98734e","#5c6350","#5d4a40"],
	"troll":["#4b7062","#597a51","#867450","#45645b","#6e8568","#534e3f"],
	"undead":["#555161","#8b8183","#514650","#706778","#434957","#65594b"],
	"dragonkin":["#466783","#8c7372","#668f8f","#586576","#ae9271","#705576"],
	"demon":["#753f4c","#5b4250","#9d6e58","#5e535f","#39323e","#854838"]
}
const HAIR=["#332a2a","#8b6a52","#aaa18e","#242934","#62506c","#554535"]
const ACCENT=["#c49b68","#9bacbc","#7f7972","#9f6972","#8baf89","#b9a575"]
const DETAILS=["none","scar","beard","circlet","cloak"]
const STYLES=["classic","cropped","long","braid","bald"]
const HABITS=["Prefiro trabalhar quando a cidade está silenciosa.","Minha oficina sempre precisa de uma mão extra.","Tenho orgulho do ofício que aprendi.","Viajo pouco; são os viajantes que trazem notícias.","Gosto de ouvir histórias de outras terras.","Guardo os melhores materiais para trabalhos cuidadosos."]

static func role_outfit(role:String,kind:String)->String:
	var r:=role.to_lower()
	if r.contains("vigia") or r.contains("guar") or r.contains("treina") or r.contains("bated"):return "guard"
	if r.contains("forj") or r.contains("lapida") or r.contains("cart") or r.contains("ofici") or r.contains("mecâ") or r.contains("artes") or r.contains("min") or r.contains("armeir") or r.contains("carpint"):return "artisan"
	if kind=="merchant" or r.contains("comer") or r.contains("avali") or r.contains("merc"):return "merchant"
	if r.contains("cura") or r.contains("herb") or r.contains("observ") or r.contains("cron") or r.contains("memori") or r.contains("escriv"):return "robe"
	if r.contains("pesc") or r.contains("barque") or r.contains("naveg") or r.contains("mergulh"):return "sailor"
	return "citizen"

static func identity(map:Dictionary,npc:Dictionary,index:int,used:Dictionary)->void:
	var race:String=npc.get("race",map.get("npc_races",{}).get(npc.id,map.get("dominant_race","human")))
	if L.QUESTS.has(npc.id):race=L.QUESTS[npc.id].race
	if not A.LOOKS.has(race):race="human"
	var look:Array=A.look(race)
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash("brumavale-person:"+map.id+":"+npc.id)
	var role:String=npc.get("city_role","Mercador" if npc.get("kind")=="merchant" else "Viajante")
	var outfit:=role_outfit(role,npc.get("kind","guide"))
	if npc.get("ambient_resident",false) or npc.id in [map.id+"-guide",map.id+"-guard"]:
		var first:Array=FIRST[race]
		var last:Array=BYNAME[race]
		var number:int=posmod(index+int(hash(map.id)),first.size()*last.size())
		var name:String=first[number%first.size()]+" "+last[number/first.size()]
		while used.has(name):
			number=(number+1)%(first.size()*last.size())
			name=first[number%first.size()]+" "+last[number/first.size()]
		npc.name=name
		used[name]=true
	var appearance:Dictionary={
		"race":race,"classId":"guardian" if outfit=="guard" else ("mystic" if outfit=="robe" else "scout"),
		"skin":look[1][rng.randi_range(0,look[1].size()-1)],"heritage":str(rng.randi_range(0,2)),
		"hair":HAIR[rng.randi_range(0,HAIR.size()-1)],"eyes":look[4],
		"tunic":CLOTH[race][rng.randi_range(0,CLOTH[race].size()-1)],"accent":ACCENT[rng.randi_range(0,ACCENT.size()-1)],
		"hairStyle":STYLES[rng.randi_range(0,STYLES.size()-1)],"detail":DETAILS[rng.randi_range(0,DETAILS.size()-1)],
		"bodyType":str(rng.randi_range(0,2)),"outfit":outfit
	}
	# Unique trim: use a deterministic small palette variation per named person.
	# A second key prevents even unlikely duplicates within the map.
	var tries:=0
	while used.has(str(appearance)):
		appearance.accent="#"+Color(appearance.accent).lightened(.05+tries*.01).to_html(false)
		tries+=1
		if tries>12:appearance.tunic="#"+Color.from_hsv(float(index%97)/97.0,.35,.48).to_html(false);break
	used[str(appearance)]=true
	npc.appearance=appearance
	npc.race=race
	npc.occupation=role
	npc.bio=role+" · "+L.RACES[race].name+" · "+map.name
	if npc.get("ambient_resident",false):
		npc.dialogue+="\n"+HABITS[rng.randi_range(0,HABITS.size()-1)]

static func decorate(map:Dictionary)->void:
	var used:Dictionary={}
	for npc in map.npcs:
		if not npc.get("ambient_resident",false):used[npc.name]=true
	for i in map.npcs.size():
		map.npcs[i]=map.npcs[i].duplicate(true)
		identity(map,map.npcs[i],i,used)
		map.npc_races[map.npcs[i].id]=map.npcs[i].race
