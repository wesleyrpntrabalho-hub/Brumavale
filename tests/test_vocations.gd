extends SceneTree
const V=preload("res://game/vocation_rules.gd")
var failures:int=0
func check(ok:bool,message:String)->void:
	if not ok:
		failures+=1
		push_error(message)
func _initialize()->void:
	var ids:Dictionary={}
	check(V.RACE_ATTRIBUTES.size()==12,"all existing races retained")
	check(V.CATALOG.size()==12,"all twelve race catalogs")
	for race in V.CATALOG:
		check(V.attributes(race).size()==5,"attribute ratings")
		for class_id in V.CLASSES:
			var list:Array=V.skills(race,class_id)
			check(list.size()==5,"five skills "+race+"/"+class_id)
			check(V.unlocked(race,class_id,1).size()==1,"starter")
			check(V.unlocked(race,class_id,34).size()==4,"late skill gated")
			for s in list:
				check(not ids.has(s.id),"unique skill id")
				ids[s.id]=true
				check(s.shape in V.SHAPES and s.cost>0 and s.delay>0,"valid skill schema")
				check(V.ability(race,class_id,s.id)==s,"lookup")
				check(V.ability(race,"scout" if class_id!="scout" else "guardian",s.id).is_empty(),"class isolation")
				if s.behavior in ["summon_skeleton","summon_army"]:check(race=="undead" and class_id=="mystic","necromancer exclusivity")
				if str(s.behavior).begins_with("summon_"):check(class_id=="mystic","summons are class-specific")
				if s.behavior=="possess":check(race=="demon" and class_id=="mystic","possession exclusivity")
	check(ids.size()==180,"180 distinct skills")
	check(V.skills("invalid","guardian").is_empty(),"unknown race rejected")
	check(V.allows_weapon("guardian","greatsword") and V.allows_weapon("guardian","axe") and not V.allows_weapon("guardian","bow"),"warrior arms")
	check(V.allows_weapon("scout","crossbow") and not V.allows_weapon("scout","staff"),"archer arms")
	check(V.allows_weapon("mystic","wand") and not V.allows_weapon("mystic","dagger"),"mage arms")
	var o:=Vector2i(5,5)
	var a:=Vector2i(8,5)
	var line:Dictionary=V.skills("orc","scout")[2]
	check(V.covers(line,o,a,Vector2i(9,5)) and not V.covers(line,o,a,Vector2i(7,6)),"line width")
	var cone:Dictionary=V.skills("dragonkin","guardian")[3]
	check(V.covers(cone,o,a,Vector2i(7,6)) and not V.covers(cone,o,a,Vector2i(4,5)),"cone direction")
	var aoe:Dictionary=V.skills("human","mystic")[4]
	check(V.covers(aoe,o,a,Vector2i(8,7)) and not V.covers(aoe,o,a,Vector2i(8,8)),"area radius")
	var circle:Dictionary=V.skills("orc","guardian")[3]
	check(V.covers(circle,o,o,Vector2i(5,7)) and not V.covers(circle,o,o,o),"self area excludes caster")
	check(not V.covers(aoe,o,Vector2i(99,99),Vector2i(99,99)),"out of range")
	var cells:Array[Vector2i]=V.footprint(aoe,o,a,Rect2i(6,4,3,3))
	check(cells.has(a) and cells.all(func(c):return Rect2i(6,4,3,3).has_point(c)),"area footprint clipped to map")
	check(V.footprint(aoe,o,Vector2i(99,99),Rect2i(0,0,12,12)).is_empty(),"no footprint for invalid aim")
	check(V.ability("orc","mystic",V.skills("human","mystic")[0].id).is_empty(),"race isolation")
	print("VOCATION CATALOG: ",ids.size()," abilities; failures=",failures)
	quit(1 if failures else 0)
