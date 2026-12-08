extends SceneTree
const Main=preload("res://game/main.gd")
const Health=preload("res://game/runtime_health.gd")
const C=preload("res://game/content.gd")
var failures:=0

func check(ok:bool,label:String)->void:
	if not ok:
		failures+=1
		push_error(label)

func _initialize()->void:
	call_deferred("_run")

func _run()->void:
	seed(1502)
	# Use isolated XDG_DATA_HOME for all files and simulate the Android profile.
	var previous:=Health.new()
	previous.begin()
	previous.sample("map_transition",{"map":"cave","memory_mb":12.5})
	var report:=Health.new()
	check(report.recover() and report.last_report.get("stage")=="map_transition","interrupted session restored")
	check(not report.recover(),"recovery is not repeated when menu is reopened")
	check("memory_mb" in report.report() and "map_transition" in report.report(),"diagnostic copy is actionable")
	report.begin()
	report.finish("backgrounded")
	check(not Health.new().recover(),"ordinary backgrounding not treated as interruption")
	# Leave another interrupted marker so Main exercises its Android recovery.
	previous.begin()
	previous.sample("playing",{"map":"village"})
	ProjectSettings.set_setting("brumavale/safe_mode",true)
	var main:=Main.new()
	main._android_runtime=true
	main.save_path="user://brumavale-runtime-test-save.json"
	root.add_child(main)
	await process_frame
	main.set_process(false)
	check(main._recovered_session and main.audio.session_silent,"next Android session starts quietly following interruption")
	main.audio.toggle()
	check(not main.audio.session_silent and not main.audio.muted,"user can re-enable sound")
	main._start_game({"name":"Teste","classId":"guardian"})
	var world=main.world
	var m=main.model
	check(Engine.max_fps==30,"mobile frame rate capped")
	if OS.has_feature("android"):check(root.content_scale_size==Vector2i(480,768),"denser but bounded Android viewport")
	check(main.ui._hotbar.has("heal") and main.ui._tabs.has("map") and not main.ui._hotbar.has("dodge") and not main.ui._hotbar.has("charge") and not main.ui._hotbar.has("interact"),"simplified mobile controls")
	m.state.player.hp=1
	main.ui.update_state(m.state)
	main.ui._hotbar.heal.pressed.emit()
	check(m.state.player.hp>1,"heal works through native HUD")
	main.ui.toggle_panel("map")
	for i in 4:await process_frame
	check(main.ui.is_planner_open(),"world atlas opens on mobile")
	main.ui._close_panel()
	check(world._safe_rendering and world._fog.material==null and world._fog_material==null,"no screen-copy post-processing")
	check(world._gate_lights.is_empty() and world._scene_lights.is_empty() and world._spell_lights.is_empty() and world._motes==null,"one dynamic torch light only")
	var stream:AudioStream=main.audio._music.stream
	# Exercise sustained gameplay updates, enemy deaths, map transfers and saves.
	var maps:Array=["village","cave","forest","capital","root_lake","marsh","ruins","crypt","desert","frosthold","volcano","coast"]
	var battles:=0
	var samples:=0
	for id in maps:
		if not C.MAPS.has(id):continue
		var map:Dictionary=C.MAPS[id]
		m._destination(id,map.start)
		m._add_item("torch",1)
		if not m.state.player.torchLit:m.toggle_torch()
		for n in 24:
			if n%6==0:
				for enemy in m.state.enemies:
					if enemy.alive and not enemy.get("optional_encounter",false) and not enemy.get("aiSummoned",false):
						m._damage_enemy(enemy,enemy.hp,"skill")
						battles+=1
						break
			# Move through the local walkable grid and update actual frame work.
			for d in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]:
				var point:Vector2i=Vector2i(m.state.player.x,m.state.player.y)+d
				if m._walkable(point) and not m._occupied(point):
					m.state.player.x=point.x
					m.state.player.y=point.y
					break
			m.state.player.hp=m.state.player.maxHp
			main._process(.12)
			await process_frame
			samples+=1
			if n%6==0:
				check(world._ground_cache.size()<=maxi(8,world._visible_chunks.size()),"bounded chunk cache "+id)
				check(world._hero_textures.size()<=128,"bounded avatar cache")
				check(world._blood.size()<=world.MAX_BLOOD,"bounded blood")
				for blood in world._blood: check(not blood.has("node"),"no shader decal churn on Android")
				for key in world._chunk_nodes:
					var data:Dictionary=world._chunk_data[key]
					check(data.texture.get_size()==Vector2(data.rect.size*16) and world._chunk_nodes[key].scale==Vector2(2,2),"lightweight terrain retains coordinates")
		check(main.audio._music.stream==stream and main.audio._ambiences.is_empty() and main.audio._tracks.is_empty(),"fixed soundtrack across maps")
		check(main._save_game(),"persistent progress save")
		var saved:Variant=main._read_save(main.save_path)
		check(saved is Dictionary and saved.player.autoLoot and saved.mapId==m.state.mapId,"save retains auto loot and current map")
	check(samples>=192 and battles>=20,"sustained gameplay exercised")
	check(main._health._read(main._health.live_path).get("active",false),"live diagnostics persist")
	main._return_menu()
	check(not Health.new().recover(),"clean return does not mark crash")
	main._continue_game()
	check(main._playing and m.state.player.autoLoot,"continued save still works")
	main._runtime_end("finished_test")
	main.audio.muted=true
	main.audio._music.stop()
	main.queue_free()
	await process_frame
	ProjectSettings.set_setting("brumavale/safe_mode",false)
	Engine.max_fps=0
	print("ANDROID RUNTIME TEST: ",samples," frames, ",battles," victories · ","OK" if failures==0 else "%d failures"%failures)
	quit(failures)
