extends SceneTree
const Main=preload("res://game/main.gd")
const H=preload("res://game/hero_art.gd")
const A=preload("res://game/vocation_art.gd")
class Gallery extends Node2D:
	var frames:Dictionary={}
	var direction:String="down"
	func _draw()->void:
		draw_rect(Rect2(0,0,1200,864),Color("#18202a"))
		for ri in A.RACES.size():
			for ci in A.CLASSES.size():
				for gi in 2:
					var gender:String=["male","female"][gi]
					var key:String=A.RACES[ri]+":"+A.CLASSES[ci]+":"+gender+":"+direction
					var pos:=Vector2((ci*2+gi)*200,ri*72)
					draw_rect(Rect2(pos+Vector2.ONE,Vector2(198,70)),Color("#303842"))
					draw_texture_rect(frames[key],Rect2(pos+Vector2(64,1),Vector2(70,70)),false)
					draw_string(ThemeDB.fallback_font,pos+Vector2(4,16),A.RACES[ri].left(9),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#d4c3a0"))
					draw_string(ThemeDB.fallback_font,pos+Vector2(4,34),A.CLASSES[ci].left(9),HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#b5c7d5"))
					draw_string(ThemeDB.fallback_font,pos+Vector2(4,54),"M" if gi==0 else "F",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#d4c3a0"))
func _initialize()->void:
	call_deferred("_run")
func _shot(path:String)->bool:
	for i in 4:
		await process_frame
		await RenderingServer.frame_post_draw
	var image:Image=root.get_texture().get_image()
	return image!=null and not image.is_empty() and image.save_png(path)==OK
func _run()->void:
	var output:String=OS.get_environment("AUDIT_OUT")
	if output.is_empty():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(output)
	root.size=Vector2i(1200,864)
	root.content_scale_size=Vector2i(1200,864)
	var g:=Gallery.new()
	for race in A.RACES:
		for cls in A.CLASSES:
			for gender in ["male","female"]:
				for facing in ["down","right","up","left"]:
					var look:Array=Main.GameUI.Ancestry.look(race)
					var a:Dictionary={"race":race,"classId":cls,"gender":gender,"vocationMode":true,"skin":look[1][0],"hair":look[3],"eyes":look[4],"tunic":"#4c8a77","accent":"#c69a62"}
					g.frames[race+":"+cls+":"+gender+":"+facing]=ImageTexture.create_from_image(H.avatar(a,facing,0))
	root.add_child(g)
	var ok:bool=true
	for facing in ["down","right","up","left"]:
		g.direction=facing
		g.queue_redraw()
		ok=(await _shot(output+"/bodies-"+facing+".png")) and ok
	g.queue_free()
	await process_frame
	root.size=Vector2i(420,800)
	root.content_scale_size=Vector2i(420,800)
	var game:=Main.new()
	game.save_path="user://render-dual-slots.json"
	root.add_child(game)
	game.set_process(false)
	game.audio.muted=true
	await process_frame
	game._start_game({"name":"Ari","race":"orc","classId":"guardian","gender":"male","vocationMode":true})
	game._return_menu()
	game.select_save_slot(1)
	ok=(await _shot(output+"/save-slots-mobile.png")) and ok
	game.ui._show_creator()
	game.ui._select_race("sylvan")
	game.ui._select_class("mystic")
	game.ui._select_color("gender","female")
	ok=(await _shot(output+"/creator-mobile.png")) and ok
	game.queue_free()
	await process_frame
	print("SAVE AND APPEARANCE VISUAL EVIDENCE: ","OK" if ok else "FAILED")
	quit(0 if ok else 1)
