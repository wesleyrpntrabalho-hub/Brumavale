extends RefCounted
## Territorial encounters are mechanical scaffolding, not a claim about the
## origin, politics, rulers or alliances of the peoples of Brumavale.
const SITES={
	"goblin":{"name":"Posto dos Goblins","family":"Goblins","map":"cave","zone":"Lago dos Ecos","x":55,"y":28,"color":"#b5b35b","style":"tent","roles":[["goblin_scout","Batedor goblin"],["goblin_alchemist","Alquimista goblin"],["goblin_scout","Capitão goblin"]],"rank":"general","trophy":"civ_goblin"},
	"orc":{"name":"Acampamento dos Orcs","family":"Orcs","map":"forest","zone":"Árvore Ancestral","x":88,"y":28,"color":"#8ca967","style":"palisade","roles":[["orc_warrior","Orc guerreiro"],["orc_archer","Orc arqueiro"],["orc_champion","Campeão orc"]],"rank":"general","trophy":"civ_orc"},
	"troll":{"name":"Reduto Troll","family":"Trolls","map":"marsh","zone":"Brejo das Garças","x":103,"y":34,"color":"#79b1a1","style":"stone","roles":[["troll_warrior","Troll guerreiro"],["troll_hunter","Troll caçador"],["troll_warrior","Ancião troll"]],"rank":"general","trophy":"civ_troll"},
	"undead":{"name":"Necrópole","family":"Mortos-vivos","map":"crypt","zone":"Mausoléu do Crepúsculo","x":103,"y":31,"color":"#c0b4d9","style":"crypt","roles":[["wandering_skeleton","Esqueleto sentinela"],["undead_necromancer","Necromante"],["undead_lich","Lich"]],"rank":"commander","trophy":"civ_undead"},
	"dragon":{"name":"Ninho Dracônico","family":"Dracônicos","map":"frosthold","zone":"Templo do Inverno","x":163,"y":58,"color":"#a1d9ed","style":"nest","roles":[["dragon_young","Dragão jovem"],["dragon_drake","Draco adulto"],["dragon_drake","Dragão ancião"]],"rank":"commander","trophy":"civ_dragon"},
	"demon":{"name":"Reduto Demoníaco","family":"Demônios","map":"eclipse","zone":"Fenda do Crepúsculo","x":220,"y":25,"color":"#d99a91","style":"altar","roles":[["demon_servant","Servo demoníaco"],["demon_herald","Arauto demoníaco"],["demon_herald","Lorde demoníaco"]],"rank":"commander","trophy":"civ_demon"}
}
const OFFSETS=[Vector2i(-2,1),Vector2i(2,1),Vector2i(0,3)]
static func marker(id:String)->Dictionary:
	var s:Dictionary=SITES[id]
	return {"id":"civ-site-"+id,"kind":"civilization","civilization":id,"name":s.name,"x":s.x,"y":s.y}
static func leader_id(id:String)->String:
	return "civ-"+id+"-2"
static func defeated(player:Dictionary,id:String)->bool:
	return bool(player.get("exploration",{}).get("flags",{}).get("defeat:"+leader_id(id),false))
static func discovered(player:Dictionary,id:String)->bool:
	return bool(player.get("exploration",{}).get("flags",{}).get("civ-site-"+id,false))

static func decorate(maps:Dictionary)->void:
	for id in SITES:
		var s:Dictionary=SITES[id]
		var map:Dictionary=maps[s.map]
		map.features.append(marker(id))
		map.civilization_spawn_count=3
		map.race_spawn_count=int(map.get("race_spawn_count",0))+3
		for i in s.roles.size():
			var offset:Vector2i=OFFSETS[i]
			var spawn:Dictionary={"id":"civ-"+id+"-"+str(i),"type":s.roles[i][0],"x":s.x+offset.x,"y":s.y+offset.y}
			if i==2:
				spawn.merge({"optional_encounter":true,"rank":s.rank,"encounter_name":s.roles[i][1],"encounter_lore":"Líder local. O desafio é opcional.","trophy":s.trophy})
			map.enemies.append(spawn)
