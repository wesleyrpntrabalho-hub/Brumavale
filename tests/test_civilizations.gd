extends SceneTree
const C=preload("res://game/content.gd")
const M=preload("res://game/model.gd")
const B=preload("res://game/biomes.gd")
const R=preload("res://game/combat_rules.gd")
const Civ=preload("res://game/civilization_rules.gd")
const L=preload("res://game/legendary_rules.gd")
const W=preload("res://game/world_view.gd")
const Main=preload("res://game/main.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var m:=M.new()
	m.legendary_clock=func():return L.EVENTS.breu_202612.start
	m.start({"name":"Cartógrafo","classId":"guardian"})
	var previous:Dictionary=m.save()
	previous.player.gold=487
	for id in Civ.SITES:
		var spec:Dictionary=Civ.SITES[id]
		previous.worlds[spec.map].enemies=previous.worlds[spec.map].enemies.slice(0,-3)
		previous.worlds[spec.map].enemies[0].hp-=1
	check(m.restore(JSON.stringify(previous)) and m.state.player.gold==487,"previous 1.25 save")
	for id in Civ.SITES:
		var spec:Dictionary=Civ.SITES[id]
		var map:Dictionary=C.MAPS[spec.map]
		check(m.save().worlds[spec.map].enemies[0].hp==previous.worlds[spec.map].enemies[0].hp,"wounded old enemies remain")
		var marker:Dictionary=Civ.marker(id)
		var taken:Dictionary={}
		for actor in map.npcs+map.resources+map.exits+map.features.filter(func(e):return e.id!=marker.id)+map.enemies.slice(0,-3):
			taken[B.point(actor)]=true
		for actor in [marker]+map.enemies.slice(-3):
			check(B.walkable(map,B.point(actor)) and not taken.has(B.point(actor)),"clear tile "+actor.id)
			taken[B.point(actor)]=true
		m.dismiss_notice()
		m._destination(spec.map,map.start)
		for d in B.STEPS:
			var point:Vector2i=B.point(marker)+d
			if m._walkable(point) and not m._occupied(point):
				m.state.player.x=point.x
				m.state.player.y=point.y
				m.interact(B.point(marker))
				break
		check(Civ.discovered(m.state.player,id) and m.state.notice!=null,"read actual territorial marker "+id)
		m.dismiss_notice()
		var leader:Dictionary=m._find_id(m.state.enemies,Civ.leader_id(id))
		check(not leader.is_empty() and B.neutral(leader) and leader.rank==spec.rank and leader.hp==map.pawn_hp*B.RANKS[spec.rank].hp,"opt-in regional leader "+id)
		if leader.is_empty():continue
		check(R.family_name(leader.type)==spec.family,"family "+id)
		var quest:Dictionary=m.state.quest.duplicate(true)
		m._damage_enemy(leader,leader.hp,"skill")
		check(Civ.defeated(m.state.player,id) and m.state.player.inventory.get(spec.trophy,0)==1,"direct unique trophy "+id)
		check(m.state.quest==quest,"no main story progress "+id)
		leader.alive=true;leader.hp=leader.maxHp
		m._damage_enemy(leader,leader.hp,"skill")
		check(m.state.player.inventory.get(spec.trophy,0)==1,"no duplicates "+id)
	check(m.restore(JSON.stringify(m.save())),"new save roundtrip")
	for id in Civ.SITES:
		check(Civ.discovered(m.state.player,id) and Civ.defeated(m.state.player,id),"records preserved "+id)
	m._destination("cave",C.MAPS.cave.start)
	check(m.state.legendarySites.size()==1,"legendary event independent")
	var main=Main.new()
	main.save_path="user://brumavale-civilization-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	main._start_game({"name":"Territórios","classId":"guardian"})
	main._process(0.0)
	main.ui.toggle_panel("civilizations")
	var found:=0
	for label in main.ui._panel_body.find_children("*","Label",true,false):
		for spec in Civ.SITES.values():
			if label.text.begins_with(spec.name+" · "):found+=1
	check(found==6,"six territory cards")
	main.queue_free()
	await process_frame
	for suffix in ["",".bak",".tmp"]:DirAccess.remove_absolute(ProjectSettings.globalize_path("user://brumavale-civilization-test.json"+suffix))
	if failures==0:print("BRUMAVALE CIVILIZATION TESTS: OK")
	quit(1 if failures else 0)
