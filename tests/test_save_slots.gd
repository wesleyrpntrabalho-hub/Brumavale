extends SceneTree
const Main=preload("res://game/main.gd")
const Model=preload("res://game/model.gd")
var failures:int=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var main:=Main.new()
	main.save_path="user://brumavale-dual-test.json"
	var one:String=main.save_path
	var two:String=one+"-slot2.json"
	for path in [one,two]:
		for suffix in ["",".tmp",".bak",".write"]:DirAccess.remove_absolute(path+suffix)
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	check(Main.SLOT_PATHS[0]=="user://brumavale-save.json","legacy slot filename unchanged")
	check(main.ui._slot_buttons.size()==2,"two visible slot selectors")
	main._start_game({"name":"Primeira","race":"orc","classId":"guardian","gender":"male","vocationMode":true})
	main.model.state.player.gold=777
	main.model.state.player.level=6
	main.model.state.player.nextXp=main.model._level_threshold(6)
	check(main._save_game(),"save first slot")
	check(not main.select_save_slot(1),"cannot switch while playing")
	main._return_menu()
	var first_hash:String=FileAccess.get_sha256(one)
	var first_backup:String=FileAccess.get_sha256(one+".bak")
	check(main.select_save_slot(1) and main.save_path==two and not main._has_save,"empty second slot")
	check(main.ui._slot_buttons[0].text.contains("Primeira"),"first slot metadata")
	main._start_game({"name":"Segunda","race":"sylvan","classId":"mystic","gender":"female","vocationMode":true})
	main.model.state.player.gold=222
	check(main._save_game(),"save second slot")
	main._return_menu()
	check(FileAccess.get_sha256(one)==first_hash and FileAccess.get_sha256(one+".bak")==first_backup,"second slot cannot change first primary or backup")
	check(main.ui._slot_buttons[1].text.contains("Segunda"),"second slot metadata")
	var second_hash:String=FileAccess.get_sha256(two)
	check(main.select_save_slot(0),"select first slot")
	main._continue_game()
	check(main.model.state.player.avatar.name=="Primeira" and main.model.state.player.gold==777,"first progress intact")
	check(main.model.state.player.avatar.gender=="male","first body saved")
	main._return_menu()
	check(FileAccess.get_sha256(two)==second_hash,"loading first slot never alters second")
	check(main.select_save_slot(1),"select second slot again")
	main._continue_game()
	check(main.model.state.player.avatar.name=="Segunda" and main.model.state.player.gold==222,"second progress intact")
	check(main.model.state.player.avatar.gender=="female","second body saved")
	main._return_menu()
	main.handle_action("start",{"name":"Replacement","race":"human","classId":"guardian"})
	check(main._confirm.visible and not main._playing,"occupied slot requires confirmation")
	check(not main.select_save_slot(0),"cannot switch target during replacement confirmation")
	var before_cancel:String=FileAccess.get_sha256(two)
	main._confirm.hide()
	main._clear_pending()
	check(FileAccess.get_sha256(two)==before_cancel,"cancel leaves slot untouched")
	# Corrupt only the active primary and verify that its own backup recovers.
	var broken:=FileAccess.open(two,FileAccess.WRITE)
	broken.store_string("bad json")
	broken.close()
	check(main.select_save_slot(1) and main._has_save,"slot-specific backup detected")
	main._continue_game()
	check(main.model.state.player.avatar.name=="Segunda","recover only second slot")
	main._return_menu()
	main.queue_free()
	await process_frame
	for path in [one,two]:
		for suffix in ["",".tmp",".bak",".write"]:DirAccess.remove_absolute(path+suffix)
	print("DUAL SAVE SLOTS: ",failures," failures")
	quit(1 if failures else 0)
