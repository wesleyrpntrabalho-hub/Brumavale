extends SceneTree
const R=preload("res://game/resident_life.gd")
const Main=preload("res://game/main.gd")
const Health=preload("res://game/runtime_health.gd")
const C=preload("res://game/content.gd")
const V=preload("res://game/visuals.gd")
const Net=preload("res://game/network.gd")
const Model=preload("res://game/model.gd")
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
	# Actual native healing frame, not just a headless pose calculation.
	main._process(.18)
	await process_frame
	var healing:Dictionary=world._pose(m.state.player,"hero",0)
	check(healing.action=="heal" and healing.gesture>.2,"native healing animation")
	main.ui.toggle_panel("map")
	for i in 4:await process_frame
	check(main.ui.is_planner_open(),"world atlas opens on mobile")
	main.ui._close_panel()
	check(main.ui._panel_body.get_child_count()==0,"closed mobile panel releases its controls")
	# Recreate and dispose the large atlas several times, including a
	# background/resume and actual low-memory notification.
	for i in 3:
		main.ui.toggle_panel("map")
		check(main.ui.is_planner_open(),"atlas reopens after releasing controls")
		main.ui._close_panel()
		await process_frame
	# Real menu commands modify local visual settings without touching progress.
	var progress:Dictionary=m.save()
	main.ui.toggle_panel("settings")
	await process_frame
	main.handle_action("graphics_art","economy")
	check(world.art_mode=="economy" and world.terrain_resolution()==16,"economical art profile")
	main.handle_action("graphics_art","classic")
	check(world.art_mode=="classic" and world.terrain_resolution()==16,"legacy presentation fallback")
	main.handle_action("graphics_art","modern")
	check(world.art_mode=="modern" and world.terrain_resolution()==32 and world.chunk_span()==12,"dense bounded new art")
	main.handle_action("graphics_zoom",2)
	check(world.zoom_index==2,"local camera option")
	main.handle_action("graphics_zoom",1)
	check(m.save()==progress,"presentation settings preserve progress")
	main.ui._close_panel()
	var count_before:int=main._save_count
	var time_before:float=m.state.time
	main._notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	main._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	main._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	main._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	check(main._app_suspended and main.audio._backgrounded and main._save_count==count_before+1,"one save for repeated Android pause notifications")
	check(not main._health.active and not Health.new().recover(),"backgrounding is not misreported as crash")
	main._process(5.0)
	check(m.state.time==time_before,"no hidden world simulation while suspended")
	main._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(not main._app_suspended and not main.audio._backgrounded and main._health.active,"resume restores gameplay and diagnostics")
	main._notification(Node.NOTIFICATION_OS_MEMORY_WARNING)
	check(main._memory_warnings==1 and world._hero_textures.is_empty() and world._ground_cache.size()==world._visible_chunks.size(),"memory warning trims expendable caches only")
	check(world._safe_rendering and world._fog.material==null and world._fog_material==null,"no screen-copy post-processing")
	check(world._gate_lights.is_empty() and world._scene_lights.is_empty() and world._spell_lights.is_empty() and world._motes==null,"one dynamic torch light only")
	# Exercise the newly rendered equipped item and the existing inventory panel.
	m._add_item("ironblade",1)
	check(V.item_texture("ironblade",C.ITEMS.ironblade).atlas==V.EQUIPMENT,"individual gear texture on Android")
	main.ui.toggle_panel("inventory")
	await process_frame
	main.ui._close_panel()
	check(world._scenery_anim_count<=10,"bounded Android scenery animations")
	var stream:AudioStream=main.audio._music.stream
	# Personal requests are presented by the existing dialogue and journal UI.
	m._destination("village",C.MAPS.village.start)
	var offer:=R.offer_ids(C.MAPS.village,int(m.state.player.worldDay))
	check(not offer.is_empty(),"personal requests in the opening village")
	var resident:Dictionary=m._find_id(m.state.npcs,offer[0])
	var reached:=false
	for d in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
		var q:Vector2i=R.point(resident)+d
		if m._walkable(q) and not m._occupied(q):
			m.state.player.x=q.x;m.state.player.y=q.y;reached=true;break
	check(reached and m.talk(resident.id) and m.state.notice!=null,"native request dialogue")
	main._process(.12)
	await process_frame
	check(main.ui.is_modal_open(),"resident dialogue visible")
	if m.state.notice.kind=="era_social":main.ui._command("dialogue_choice","request_view")
	check(m.state.notice.kind=="resident_request","resident request panel")
	main.ui._command("dialogue_choice","request_accept")
	check(not R.active(m.state.player,C.MAPS).is_empty() and m.state.player.trackedQuest=="resident","native request action")
	main.ui._command("dialogue_choice","request_leave")
	main._process(.12)
	await process_frame
	main.ui.toggle_panel("map")
	await process_frame
	check(main.ui.is_planner_open(),"native request atlas")
	main.ui._close_panel()
	m.talk(resident.id)
	if m.state.notice.kind=="era_social":main.ui._command("dialogue_choice","request_view")
	main.ui._command("dialogue_choice","request_abandon")
	check(R.active(m.state.player,C.MAPS).is_empty(),"abandon from existing dialog")
	main._process(.12)
	await process_frame
	# Exercise an actual strike and warning release on the native renderer.
	m._destination("cave",C.MAPS.cave.start)
	var p:Dictionary=m.state.player
	var foe:Dictionary={}
	for candidate in m.state.enemies:
		if candidate.alive and candidate.get("rank","pawn")=="pawn" and candidate.hp>p.attack*2+6:
			foe=candidate
			break
	check(not foe.is_empty(),"native animation foe")
	if not foe.is_empty():
		var cell:=Vector2i(p.x,p.y)
		var adjacent:=cell
		for d in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
			var point:Vector2i=cell+d
			if m._walkable(point) and not m._occupied(point):
				adjacent=point
				break
		check(adjacent!=cell,"native adjacent combat tile")
		if adjacent!=cell:
			foe.x=adjacent.x;foe.y=adjacent.y
			m.state.enemies=[foe]
			m.state.effects=[]
			p.hp=p.maxHp
			m.state.cooldowns.attack=0
			m._basic_attack(foe)
			for effect in m.state.effects:effect.ttl-=.08
			world.update_world(m,.08)
			await process_frame
			check(world._pose(p,"hero",0).gesture>.2,"native melee follow-through")
			check(world._pose(foe,"enemy:"+str(foe.id),0,true).flash>0,"native enemy recoil")
			check(m._begin_enemy_warning(foe,"heavy",cell,0,.82),"native warning begins")
			foe.warning=.25
			world.update_world(m,.05)
			await process_frame
			check(world._pose(foe,"enemy:"+str(foe.id),0,true).charge>.5,"native anticipation")
			m._resolve_enemy_warning(foe,C.ENEMY_TYPES[foe.type],cell)
			for effect in m.state.effects:effect.ttl-=.09
			world.update_world(m,.09)
			await process_frame
			check(world._pose(foe,"enemy:"+str(foe.id),0,true).gesture>.1,"native enemy attack")
			m._damage_enemy(foe,foe.hp,"skill")
			world.update_world(m,.03)
			await process_frame
			check(world._actors.any(func(actor):return actor.kind=="fallen"),"native fall animation")
			check(world._spell_lights.is_empty(),"animations need no new mobile lights")
			p.hp=p.maxHp
			m.state.effects=[]
	# Exercise sustained gameplay updates, enemy deaths, map transfers and saves.
	var maps:Array=["village","cave","forest","capital","root_lake","marsh","ruins","crypt","desert","frosthold","volcano","coast"]
	# Two full circuits through all regions, including returns to previously
	# visited maps and repeated texture allocations.
	maps.append_array(maps.duplicate())
	var battles:=0
	var samples:=0
	var baseline_memory:=int(Performance.get_monitor(Performance.MEMORY_STATIC))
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
				check(world._map_layers.size()==1,"no inactive Android grid nodes")
				for key in world._ground_cache:check(str(key).begins_with(id+":"),"no old region textures retained")
				check(world._hero_textures.size()<=128,"bounded avatar cache")
				check(world._blood.size()<=world.MAX_BLOOD,"bounded blood")
				for blood in world._blood: check(not blood.has("node"),"no shader decal churn on Android")
				for key in world._chunk_nodes:
					var data:Dictionary=world._chunk_data[key]
					var density:int=world.terrain_resolution()
					check(data.texture.get_size()==Vector2(data.rect.size*density) and world._chunk_nodes[key].scale==Vector2.ONE*(32.0/density),"lightweight terrain retains coordinates")
					check(data.texture.get_width()<=384 and data.texture.get_height()<=384,"bounded Android texture allocation")
		check(main.audio._music.stream==stream and main.audio._ambiences.is_empty() and main.audio._tracks.is_empty(),"fixed soundtrack across maps")
		check(main._save_game(),"persistent progress save")
		var saved:Variant=main._read_save(main.save_path)
		check(saved is Dictionary and saved.player.autoLoot and saved.mapId==m.state.mapId,"save retains auto loot and current map")
	check(samples>=480 and battles>=20,"extended gameplay exercised")
	# Compare original full-chunk downsampling to the bounded-strip approach
	# on real maps with different terrain, roofs, banks, roads and shadows.
	for id in ["village","cave","forest","capital","desert","frosthold","volcano","coast"]:
		if not C.MAPS.has(id):continue
		var map:Dictionary=C.MAPS[id]
		var area:=Rect2i(Vector2i.ZERO,Vector2i(mini(24,map.width),mini(24,map.height)))
		var original:=V.terrain_image(map,area)
		original.resize(area.size.x*16,area.size.y*16,Image.INTERPOLATE_NEAREST)
		var compact:=V.terrain_image(map,area,16)
		check(original.get_data()==compact.get_data(),"pixel-exact strip rendering "+id)
	# A malformed primary must not overwrite the known-good backup when the
	# game opens and automatically saves the recovered adventure.
	var good_gold:int=m.state.player.gold
	check(main._save_game() and main._save_game(),"two valid save generations")
	var backup_hash:=FileAccess.get_sha256(main.save_path+".bak")
	var corrupt:=FileAccess.open(main.save_path,FileAccess.WRITE)
	corrupt.store_string("{broken")
	corrupt.close()
	main._playing=false
	main._continue_game()
	check(main._playing and m.state.player.gold==good_gold,"recover valid backup after corrupt primary")
	check(FileAccess.get_sha256(main.save_path+".bak")==backup_hash,"recovery preserves known-good backup")
	var next_save:Dictionary=m.save()
	next_save.player.gold+=173
	check(main._write_json(main.save_path+".tmp",next_save),"stage completed interrupted save")
	DirAccess.remove_absolute(main.save_path)
	main._playing=false
	main._continue_game()
	check(main._playing and m.state.player.gold==good_gold+173,"recover completed temporary after interrupted promotion")
	check(FileAccess.get_sha256(main.save_path+".bak")==backup_hash,"temporary recovery preserves backup")
	check(main._last_save_bytes>0 and main._last_save_ms>=0 and main._peak_memory_mb>=0,"save and memory instrumentation")
	print("STABILITY PROFILE: memory start=",baseline_memory," final=",int(Performance.get_monitor(Performance.MEMORY_STATIC))," peak MB=",main._peak_memory_mb," saves=",main._save_count)
	check(main._health._read(main._health.live_path).get("active",false),"live diagnostics persist")
	main._return_menu()
	check(not Health.new().recover(),"clean return does not mark crash")
	main._continue_game()
	check(main._playing and m.state.player.autoLoot,"continued save still works")
	# Exercise the actual Android WebSocket driver, rendering a visitor
	# snapshot through the normal Main and HUD. CI forwards loopback via adb.
	if OS.has_feature("android") or not OS.get_environment("BRUMAVALE_RELAY_TEST").is_empty():
		var url:=OS.get_environment("BRUMAVALE_RELAY_TEST")
		if url.is_empty():url="ws://127.0.0.1:18263/ws"
		var host_model=Model.new()
		host_model.start({"name":"Servidor","classId":"guardian"})
		host_model.state.player.x=14;host_model.state.player.y=14
		var host=Net.new()
		root.add_child(host)
		check(host.host_online(host_model,url),"native WebSocket host starts")
		var timeout:=Time.get_ticks_msec()+10000
		while not host.info().ready and Time.get_ticks_msec()<timeout:
			host.tick(host_model,.033)
			await process_frame
		check(host.info().ready and host.room_code.length()==10,"native Android private invitation")
		var preserved:Dictionary=m.save()
		if host.info().ready:
			main.handle_action("join_online",{"relay":url,"code":host.room_code})
			timeout=Time.get_ticks_msec()+10000
			while main.network.snapshot.is_empty() and Time.get_ticks_msec()<timeout:
				host.tick(host_model,.033)
				main._process(.033)
				await process_frame
			check(main.network.mode=="client" and not main.network.snapshot.is_empty(),"native visitor displays host world")
			if not main.network.snapshot.is_empty():
				var original:=Vector2i(main.network.snapshot.player.x,main.network.snapshot.player.y)
				main.network.send("move",Vector2i.RIGHT)
				timeout=Time.get_ticks_msec()+5000
				while Vector2i(main.network.snapshot.player.x,main.network.snapshot.player.y)==original and Time.get_ticks_msec()<timeout:
					host.tick(host_model,.033)
					main._process(.033)
					await process_frame
				check(Vector2i(main.network.snapshot.player.x,main.network.snapshot.player.y)!=original,"native online movement reflected on screen")
				check(world._actors.any(func(actor):return actor.kind=="guest"),"native online guest actor rendered")
			main.handle_action("disconnect")
			check(m.save()==preserved,"native visitor did not replace solo progress")
		host.stop();host.queue_free()
		await process_frame
		print("ANDROID ONLINE SOCKET: private room, live world, movement and save isolation · ", "OK" if failures==0 else "failure")
	main._runtime_end("finished_test")
	main.audio.muted=true
	main.audio._music.stop()
	main.queue_free()
	await process_frame
	ProjectSettings.set_setting("brumavale/safe_mode",false)
	Engine.max_fps=0
	print("ANDROID RUNTIME TEST: ",samples," frames, ",battles," victories · ","OK" if failures==0 else "%d failures"%failures)
	quit(failures)
