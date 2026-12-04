extends SceneTree
const C=preload("res://game/content.gd")
const Cal=preload("res://game/world_calendar.gd")
const Model=preload("res://game/model.gd")
const Main=preload("res://game/main.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		push_error(msg)
		failures+=1
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var main:=Main.new()
	main.save_path="user://brumavale-calendar-test.json"
	root.add_child(main)
	main.set_process(false)
	await process_frame
	main._start_game({"name":"Clima","classId":"guardian"})
	var model=main.model
	var p:Dictionary=model.state.player
	check(p.worldDay==1 and p.worldMinutes==480,"new calendar")
	check(Cal.weather(C.MAPS.village,p)=="clear","original opening")
	p.worldMinutes=1439.0
	var future:=Cal.weather(C.MAPS.village,p,1)
	Cal.advance(p,2)
	check(p.worldDay==2 and is_equal_approx(p.worldMinutes,1.0),"midnight")
	check(Cal.weather(C.MAPS.village,p)==future,"accurate forecast")
	for id in C.MAPS:
		var map:Dictionary=C.MAPS[id]
		var options:Dictionary={}
		for i in range(16):
			var weather:=Cal.weather(map,p,i)
			options[weather]=true
			if not Cal.CLIMATES.has(map.weather) or id=="home":
				check(weather==map.weather,"fixed biome "+id)
		if Cal.CLIMATES.has(map.weather) and id!="home":
			check(options.size()>=3,"variety "+id)
	var kind:=Cal.opportunity(C.MAPS.village,p)
	if kind.is_empty():
		Cal.advance(p,360)
		kind=Cal.opportunity(C.MAPS.village,p)
	check(not kind.is_empty(),"village opportunity")
	if not kind.is_empty():
		p.professions[kind].level=6
		check(Cal.yield_bonus(C.MAPS.village,p,kind)==0,"apprentice no bonus")
		p.professions[kind].level=7
		check(Cal.yield_bonus(C.MAPS.village,p,kind)==1,"qualified +1")
		for node in C.MAPS.village.resources:
			if node.kind!=kind or node.tier!=1: continue
			p.x=node.x
			p.y=node.y
			var material:String=C.PROFESSIONS[kind].materials[0]
			var before:int=p.inventory.get(material,0)
			check(model.gather(node.id) and p.inventory.get(material,0)==before+node.amount+1,"actual gather")
			break
	var snapshot:Dictionary=model.save()
	check(model.restore(JSON.stringify(snapshot)) and model.state.player.worldDay==snapshot.player.worldDay,"persistent day")
	snapshot.player.erase("worldDay")
	check(model.restore(JSON.stringify(snapshot)) and model.state.player.worldDay==1 and is_equal_approx(model.state.player.worldMinutes,snapshot.player.worldMinutes),"old v14 save")
	main.ui.update_state(model.state)
	main.ui.toggle_panel("world")
	check(main.ui.is_planner_open(),"paused calendar")
	for size_px in [Vector2(360,640),Vector2(640,360),Vector2(1152,720)]:
		main.ui.size=size_px
		main.ui._layout()
		await process_frame
		check(main.ui._panel_body.size.x<=main.ui._panel_scroll.size.x+1,"responsive calendar")
	main.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://brumavale-calendar-test.json"))
	print("CALENDAR TESTS: ","OK" if failures==0 else "%d failures"%failures)
	quit(failures)
