extends SceneTree
const C=preload("res://game/content.gd")
const M=preload("res://game/mystery_rules.gd")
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
func feature(id:String,index:int)->Dictionary:
	var map:Dictionary=C.MAPS[M.CASES[id].sites[index][0]]
	for f in map.features:
		if f.id==M.site_id(id,index): return f
	return {}
func visit(model:Model,id:String,index:int)->void:
	model.dismiss_notice()
	var map_id:String=M.CASES[id].sites[index][0]
	var f:Dictionary=feature(id,index)
	model._destination(map_id,C.MAPS[map_id].start)
	var p:Dictionary=model.state.player
	p.x=f.x
	p.y=f.y
	check(model.interact(Vector2i(f.x,f.y)) and model.state.notice!=null,"real interaction "+f.id)
func _run()->void:
	var main:=Main.new()
	main.save_path="user://brumavale-mystery-test.json"
	root.add_child(main)
	main.set_process(false)
	await process_frame
	main._start_game({"name":"Cronista","classId":"guardian"})
	var model=main.model
	var p:Dictionary=model.state.player
	var xp:int=p.xp
	for id in M.CASES:
		var spec:Dictionary=M.CASES[id]
		check(not M.known(id,p.exploration.flags),"no spoilers initially")
		for i in range(3):
			var f:=feature(id,i)
			check(not f.is_empty() and f.mystery==id,"physical site "+id)
			for item in spec.items: check(C.ITEMS.has(item),"valid gift")
		visit(model,id,2)
		check(model.state.notice.kind=="dialog" and not model.dialogue_choice(str(spec.correct)),"locked without clues")
		visit(model,id,1)
		check(M.clue_count(id,p.exploration.flags)==1,"out-of-order clue")
		visit(model,id,0)
		check(M.clue_count(id,p.exploration.flags)==2,"both clues")
		visit(model,id,2)
		check(model.state.notice.kind=="mystery" and model.state.notice.choices.size()==3,"question")
		var gold:int=p.gold
		check(not model.dialogue_choice(str((int(spec.correct)+1)%3)),"wrong answer")
		check(p.gold==gold and p.mysteryLocks.has(id),"no wrong award")
		var saved:Dictionary=model.save()
		check(model.restore(JSON.stringify(saved)),"lock persists")
		p=model.state.player
		visit(model,id,2)
		check(model.state.notice.kind=="dialog" and not model.dialogue_choice(str(spec.correct)),"blocked after restore")
		Cal.advance(p,60.0)
		visit(model,id,2)
		check(model.state.notice.kind=="mystery","retry after hour")
		var prior:Dictionary=p.inventory.duplicate()
		check(model.dialogue_choice(str(spec.correct)),"solve "+id)
		check(p.gold==gold+spec.gold and p.exploration.flags.get(M.site_id(id,2),false),"unique reward")
		for item in spec.items: check(p.inventory.get(item,0)==prior.get(item,0)+spec.items[item],"exact item")
		visit(model,id,2)
		check(not model.dialogue_choice(str(spec.correct)) and p.gold==gold+spec.gold,"no repeat")
	check(p.xp==xp,"no extra xp")
	model.dismiss_notice()
	var save:Dictionary=model.save()
	check(model.restore(JSON.stringify(save)),"all flags persistent")
	p=model.state.player
	for id in M.CASES: check(p.exploration.flags.get(M.site_id(id,2),false),"reward state persisted")
	save.player.erase("mysteryLocks")
	check(model.restore(JSON.stringify(save)) and model.state.player.mysteryLocks.is_empty(),"old v14")
	main.ui.update_state(model.state)
	main.ui.toggle_panel("mysteries")
	check(main.ui.is_planner_open(),"pause notebook")
	for pixels in [Vector2(360,640),Vector2(640,360),Vector2(1152,720)]:
		main.ui.size=pixels
		main.ui._layout()
		await process_frame
		check(main.ui._panel_body.size.x<=main.ui._panel_scroll.size.x+1,"responsive notebook")
	main.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://brumavale-mystery-test.json"))
	print("MYSTERY TESTS: ","OK" if failures==0 else "%d failures"%failures)
	quit(failures)
