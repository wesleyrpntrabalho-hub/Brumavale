extends SceneTree
const V=preload("res://game/vocation_rules.gd")
const R=preload("res://game/vocation_combat.gd")
var failures:int=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:
	var o:=Vector2i(5,5)
	var aim:=Vector2i(8,5)
	var foes:Array=[{"id":"a","x":8,"y":5,"alive":true},{"id":"b","x":9,"y":5,"alive":true},{"id":"c","x":8,"y":6,"alive":true},{"id":"friend","x":7,"y":5,"alive":true},{"id":"dead","x":8,"y":4,"alive":false},{"id":"wall","x":9,"y":6,"alive":true}]
	var eligible:=func(a):return a.id!="friend"
	var visible:=func(_a,b):return b!=Vector2i(9,6)
	var line:Dictionary=V.skills("orc","scout")[2]
	var hits:Array=R.targets(line,o,aim,foes,eligible,visible,"a")
	check(hits.map(func(a):return a.id)==["a","b"],"line excludes allies and off-line targets")
	var circle:Dictionary=V.skills("human","mystic")[4]
	hits=R.targets(circle,o,aim,foes,eligible,visible,"a")
	check(hits.map(func(a):return a.id)==["a","b","c"],"circle excludes dead, allies and walls")
	check(R.targets(circle,o,Vector2i(99,99),foes,eligible,visible).is_empty(),"invalid aim")
	var chain:Dictionary=V.skills("human","mystic")[2]
	hits=R.targets(chain,o,aim,foes,eligible,visible,"a")
	check(hits.map(func(a):return a.id)==["a","b","c"],"deterministic bounded chain")
	check(R.damage_factor(chain,2)<R.damage_factor(chain,1),"chain falloff")
	check(R.damage_factor(circle,1)<R.damage_factor(circle,0),"collateral falloff")
	check(R.modifiers(V.skills("undead","guardian")[1]).has("leech"),"leech modifier")
	check(R.MAX_HITS==5 and R.MAX_CHAIN==3,"bounded area and chain")
	check(R.damage_factor(circle,1)<=R.damage_factor(circle,0)*.5,"collateral damage reduced")
	check(R.boss_factor(2.0,.2)<2.0 and R.boss_factor(2.0,1.0)==2.0,"boss burst resistance")
	check(V.skills("orc","mystic")[0].cost>V.skills("astral","mystic")[0].cost,"racial magical affinity affects mana")
	for race in V.CATALOG:
		for cls in V.CLASSES:
			for spec in V.skills(race,cls):
				if spec.behavior in ["guard","heal","evade"]:check(spec.delay>=12,"support cooldown "+spec.id)
	print("VOCATION COMBAT: ",failures," failures")
	quit(1 if failures else 0)
