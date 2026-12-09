extends SceneTree
# Identical fixture copied into every audited checkout. No mock textures.
const Main=preload("res://game/main.gd")
const C=preload("res://game/content.gd")
var main:Node
var failed:=false
var output:String
func _initialize()->void:
	call_deferred("_run")
func _shot(name:String)->void:
	main.world.update_world(main.model,0.0)
	main.ui.update_state(main.model.state)
	for i in 4:
		await process_frame
		await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	if image==null or image.is_empty():
		failed=true
		return
	if image.save_png(output+"/"+name+".png")!=OK:failed=true
	var view:Rect2=root.get_visible_rect()
	var play:Rect2=main.world._visible_playfield()
	var ratio:=Vector2(image.get_size())/view.size
	var crop:=Rect2i(Vector2i((play.position-view.position)*ratio),Vector2i(play.size*ratio)).intersection(Rect2i(Vector2i.ZERO,image.get_size()))
	if not crop.has_area():
		failed=true
		return
	if image.get_region(crop).save_png(output+"/"+name+"-world.png")!=OK:failed=true
func _scene(id:String,position:Dictionary,minutes:int)->void:
	main.model.dismiss_notice()
	main.model._destination(id,position)
	var p:Dictionary=main.model.state.player
	p.worldMinutes=minutes
	p.torchLit=false
	main.world._movement.clear()
	main.world._time=1.25
func _profile(mobile:bool)->void:
	seed(17304)
	root.size=Vector2i(420,800) if mobile else Vector2i(1152,720)
	main=Main.new()
	main.world._mobile_rendering=mobile
	main.world._safe_rendering=mobile
	main.save_path="user://visual-audit-fixture.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	for i in 3:await process_frame
	main._start_game({"name":"Ari","classId":"guardian","race":"human"})
	main.world.set_art_mode("modern")
	main.world.set_zoom_index(1)
	var prefix:="mobile-" if mobile else "desktop-"
	_scene("village",{"x":14,"y":14},660)
	await _shot(prefix+"village")
	_scene("cave",{"x":18,"y":12},480)
	main.model._add_item("torch",1)
	if not main.model.toggle_torch():failed=true
	await _shot(prefix+"cave")
	var p:Dictionary=main.model.state.player
	var foe:Dictionary=main.model.state.enemies.filter(func(e):return e.get("rank","")=="general")[0]
	var hero:=Vector2i(p.x,p.y)
	var found:=false
	for d in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
		var q:Vector2i=hero+d
		if main.model._walkable(q) and not main.model._occupied(q):
			foe.x=q.x
			foe.y=q.y
			found=true
			break
	if found:
		main.model.state.enemies=[foe]
		main.model.state.targetId=foe.id
		main.model.state.effects=[]
		main.model.state.cooldowns.attack=0
		main.model._basic_attack(foe)
		if not main.model.state.effects.any(func(e):return e.get("motionActor")=="hero"):failed=true
		for i in 3:
			if i>0:
				for e in main.model.state.effects:e.ttl-=.075
				main.world.update_world(main.model,.075)
			await _shot(prefix+"combat-"+str(i))
	else:failed=true
	_scene("forest",C.MAPS.forest.start,660)
	var nearby:=false
	for enemy in main.model.state.enemies:
		for d in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
			var q:Vector2i=Vector2i(enemy.x,enemy.y)+d
			if main.model._walkable(q) and not main.model._occupied(q):
				p.x=q.x
				p.y=q.y
				nearby=true
				break
		if nearby:break
	if not nearby:failed=true
	await _shot(prefix+"forest")
	# Same canonical species, terrain, positions and action cues in each
	# checkout. All captures use the actual world renderer.
	for species in ["wolf","rat","mine_bat","cave_centipede"]:
		_scene("cave",{"x":18,"y":12},480)
		main.model._add_item("torch",1)
		if not main.model.toggle_torch():failed=true
		var creature:Dictionary=main.model.state.enemies[0].duplicate(true)
		var spec:Dictionary=C.ENEMY_TYPES[species]
		var close:=Vector2i(p.x,p.y)
		var point:=close
		for delta in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
			var q:Vector2i=close+delta
			if main.model._walkable(q) and not main.model._occupied(q):
				point=q
				break
		if point==close:
			failed=true
			continue
		creature.merge({"id":"audit-"+species,"type":species,"art_type":species,"x":point.x,"y":point.y,"rank":"pawn","hp":spec.hp,"maxHp":spec.hp,"alive":true,"facing":"left","elite":false,"rare":false,"warning":0.0,"shotTimer":0.0,"aiCastTime":0.0},true)
		main.model.state.enemies=[creature]
		main.model.state.targetId=""
		main.model.state.effects=[]
		await _shot(prefix+"creature-"+species+"-idle")
		main.model._motion_effect("enemy:"+str(creature.id),"pounce",creature,p,.60)
		for effect in main.model.state.effects:effect.ttl=.30
		await _shot(prefix+"creature-"+species+"-attack")
		main.model.state.effects=[]
		main.model.state.cooldowns.attack=0
		main.model._basic_attack(creature)
		for effect in main.model.state.effects:effect.ttl-=.05
		await _shot(prefix+"creature-"+species+"-hurt")
		main.model.state.effects=[]
	_scene("arvendal",C.MAPS.arvendal.start,660)
	var resident:=false
	for npc in main.model._active_npcs():
		for d in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
			var q:Vector2i=Vector2i(npc.x,npc.y)+d
			if main.model._walkable(q) and not main.model._occupied(q):
				p.x=q.x
				p.y=q.y
				resident=true
				break
		if resident:break
	if not resident:failed=true
	await _shot(prefix+"npc")
	_scene("village",{"x":14,"y":14},660)
	main.model.state.effects=[{"kind":"skill","x":p.x,"y":p.y,"ttl":.47,"text":"","visualSpell":"fire"}]
	await _shot(prefix+"magic")
	for element in ["fire","ice","lightning","necromancy","possess","light","poison","shadow","earth"]:
		for moment in range(3):
			main.model.state.effects=[{"kind":"skill","x":p.x,"y":p.y,"ttl":[.66,.47,.26][moment],"text":"","visualSpell":element}]
			await _shot(prefix+"magic-"+element+"-"+str(moment))
	main.model.state.effects=[]
	main.ui.toggle_panel("inventory")
	await _shot(prefix+"equipment")
	main.ui._close_panel()
	print("AUDIT PROFILE ",prefix," memory=",Performance.get_monitor(Performance.MEMORY_STATIC)," bytes (software render, not device benchmark)")
	main.queue_free()
	await process_frame
func _run()->void:
	output=OS.get_environment("AUDIT_OUT")
	if output.is_empty():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(output)
	await _profile(false)
	await _profile(true)
	quit(1 if failed else 0)
