extends RefCounted
const Lineages=preload("res://game/lineage_rules.gd")
## Legacy visual profiles remain compatible; weapons determine basic attacks.
const BASIC={"guardian":{"name":"Golpe de espada","element":"physical","range":1},"scout":{"name":"Flecha","element":"physical","range":5},"mystic":{"name":"Faísca","element":"lightning","range":3}}
static func ability(_class_id:String,id:String,race:String="human")->Dictionary:
	return Lineages.ability(race,id)
static func attack_element(player:Dictionary)->String:
	var gear:String=str(player.get("element",""))
	return BASIC.get(player.get("combatClass",player.avatar.classId),BASIC.guardian).element if gear.is_empty() else ("light" if gear=="heal" else gear)
