extends SceneTree
const World = preload("res://game/world_view.gd")
const Model = preload("res://game/model.gd")
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _run() -> void:
	var world = World.new()
	root.add_child(world)
	var model = Model.new()
	model.start({"name":"Reluz","classId":"guardian"})
	world.update_world(model,0.0)
	check(world._relief[World.ENEMIES].diffuse_texture == World.ENEMIES,"original diffuse preserved")
	check(world._relief[World.ENEMIES].normal_texture.get_size() == World.ENEMIES.get_size(),"matching atlas")
	check(world._regional_horror("eclipse","ash") > world._regional_horror("village","clear"),"regional horror")
	check(world._motes.amount <= 36,"bounded atmospheric particles")
	model.state.effects.append({"kind":"hurt","x":model.state.player.x,"y":model.state.player.y,"text":"-4","ttl":0.84})
	model._mark_blood(0.5)
	world.update_world(model,0.1)
	check(world._blood.size()==1,"one hit leaves one decal")
	# Co-op creates fresh dictionaries every snapshot.
	model.state.effects = model.state.effects.duplicate(true)
	world.update_world(model,0.1)
	check(world._blood.size()==1,"snapshot does not duplicate decal")
	for i in 40:
		model.state.effects.append({"kind":"damage","x":model.state.player.x,"y":model.state.player.y,"text":"4","ttl":0.84})
		model._mark_blood(0.65)
	world.update_world(model,0.1)
	check(world._blood.size()==World.MAX_BLOOD,"bounded decals")
	model.state.effects.clear()
	world.update_world(model,41.0)
	check(world._blood.is_empty(),"decals expire")
	model._destination("cave",{"x":18,"y":12})
	world.update_world(model,0.1)
	check(world._horror > 0.5 and not world._sun.enabled,"cave lighting")
	check(world._fog.mouse_filter == Control.MOUSE_FILTER_IGNORE,"unblocked map input")
	world.queue_free()
	await process_frame
	print("BRUMAVALE ATMOSPHERE: ", "OK" if failures==0 else "FAILED")
	quit(failures)
