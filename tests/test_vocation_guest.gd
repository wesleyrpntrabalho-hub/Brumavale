extends SceneTree
const M=preload("res://game/model.gd")
const N=preload("res://game/network.gd")
const C=preload("res://game/content.gd")
const V=preload("res://game/vocation_rules.gd")
var failures:int=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var m:=M.new()
	m.start({"name":"Host","race":"human","classId":"guardian","vocationMode":true})
	m._destination("cave",C.MAPS.cave.start)
	m.dismiss_notice()
	var payload:Dictionary=N._wire_avatar({"name":"Host","classId":"guardian","vocationMode":true})
	check(payload.vocationMode=="true" and payload.values().all(func(v):return v is String),"relay-compatible vocation flag")
	check(N._wire_avatar({"name":"Legacy","vocationMode":false}).vocationMode=="false","legacy wire flag")
	check(N._vocation_flag("true") and not N._vocation_flag("false"),"decode real relay strings")
	check(N._vocation_flag(true) and not N._vocation_flag(false),"decode LAN booleans")
	check(not N._vocation_flag(1) and not N._vocation_flag(null),"reject invalid flag types")
	var n:=N.new()
	n._model=m
	var hero:Dictionary=m.state.player.duplicate(true)
	hero.avatar.race="human"
	hero.avatar.classId="mystic"
	hero.avatar.vocationMode=true
	hero.peer=2
	n._prepare_guest_vocation(hero)
	hero.mana=hero.maxMana
	var pos:Vector2i=m._point(hero)
	var foe:Dictionary={}
	for candidate in m.state.enemies:
		if m._racial_target(candidate):
			foe=candidate
			break
	var placed:bool=false
	for d in M.DIRECTIONS:
		if not foe.is_empty() and m._walkable(pos+d) and not m._occupied(pos+d) and m._line_of_sight(pos,pos+d):
			foe.x=pos.x+d.x
			foe.y=pos.y+d.y
			placed=true
			break
	check(placed,"cooperative combat fixture")
	if placed:
		var guest:Dictionary={"hero":hero,"skill":0.0,"guard":0.0,"evade":0.0,"classCooldowns":{},"target":foe.id,"path":[]}
		var before_hp:int=foe.hp
		var host_mana:int=m.state.player.mana
		var guest_mana:int=hero.mana
		var spell:Dictionary=V.skills("human","mystic")[0]
		n._guest_class_skill(guest,V.skills("human","guardian")[0].id)
		n._guest_class_skill(guest,V.skills("orc","mystic")[0].id)
		check(hero.mana==guest_mana and foe.hp==before_hp,"foreign spells rejected by authority")
		n._guest_class_skill(guest,spell.id)
		check(hero.mana==guest_mana-int(spell.cost) and foe.hp<before_hp,"guest uses class spell")
		check(m.state.player.mana==host_mana and m.state.classCooldowns.is_empty(),"host mana and cooldown isolated")
		check(float(guest.classCooldowns.get(spell.id,0))>0,"guest cooldown independent")
		var after_hp:int=foe.hp
		n._guest_class_skill(guest,spell.id)
		check(foe.hp==after_hp,"repeat rejected")
		m.state.vocationWalls=[{"owner":"2","x":pos.x,"y":pos.y,"left":3.0},{"owner":"host","x":pos.x+1,"y":pos.y,"left":3.0}]
		m.clear_vocation_owner("2")
		check(m.state.vocationWalls.size()==1 and m.state.vocationWalls[0].owner=="host","guest cleanup preserves host objects")
	n.free()
	print("VOCATION GUEST: ",failures," failures")
	quit(1 if failures else 0)
