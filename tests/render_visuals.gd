extends SceneTree
## Render the actual OpenGL framebuffer with the torch off/on, including
## a mobile-sized viewport and the Android light/shadow budget.
const Main = preload("res://game/main.gd")
const World = preload("res://game/world_view.gd")
var main: Node
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _capture() -> Image:
	# No game time or enemy movement between captures.
	main.world.update_world(main.model,0.0)
	main.ui.update_state(main.model.state)
	for i in 5:
		await process_frame
		await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func _terrain_luminance(image: Image) -> float:
	var world = main.world
	var p: Dictionary=main.model.state.player
	var flame: Vector2=world._foot(Vector2(p.x,p.y))+World.TORCH_OFFSET
	var area:Rect2=world._visible_playfield()
	var viewport:Rect2=root.get_visible_rect()
	var total:=0.0
	var count:=0
	# Exclude character/flame, UI and edge pixels; evaluate terrain in a
	# sizeable ring around the hero, not just the bright torch sprite.
	for y in range(-96,97,8):
		for x in range(-96,97,8):
			var delta:=Vector2(x,y)
			if delta.length()<32.0 or delta.length()>96.0: continue
			var pos:Vector2=world._overlay.to_global(flame+delta)
			if not area.grow(-8).has_point(pos) or pos.y<area.position.y+116.0: continue
			var pixel:=Vector2i((pos-viewport.position)/viewport.size*Vector2(image.get_size()))
			if pixel.x<0 or pixel.y<0 or pixel.x>=image.get_width() or pixel.y>=image.get_height(): continue
			var color:=image.get_pixelv(pixel)
			total+=color.r*0.2126+color.g*0.7152+color.b*0.0722
			count+=1
	check(count>=20,"enough unobstructed terrain samples")
	return total/maxi(count,1)

func _render_profile(mobile:bool) -> void:
	root.size = Vector2i(420,800) if mobile else Vector2i(1152,720)
	main = Main.new()
	main.world._mobile_rendering=mobile
	main.save_path = "user://brumavale-render-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted = true
	for frame in 3: await process_frame
	main._start_game({"name":"Ari","classId":"guardian"})
	main.model._destination("cave", {"x":18,"y":12})
	var p: Dictionary = main.model.state.player
	p.worldMinutes = 480
	main.world._time=0.75
	main.model._add_item("torch",1)
	var off:Image=await _capture()
	check(off!=null and not off.is_empty(),"unlit cave framebuffer")
	if off==null or off.is_empty():
		main.queue_free()
		await process_frame
		return
	var before:=_terrain_luminance(off)
	check(main.model.toggle_torch(),"turn torch on through gameplay")
	var on:Image=await _capture()
	var after:=_terrain_luminance(on)
	print("TORCH ", "mobile" if mobile else "desktop"," terrain luminance off=",before," on=",after," +",100.0*(after-before)/maxf(before,0.001),"%")
	check(after>=before*1.23 and after-before>=0.055,"torch must noticeably brighten actual terrain across the surrounding area")
	check(after<0.94,"terrain is not washed out white")
	var colors := {}
	for y in range(0,on.get_height(),8):
		for x in range(0,on.get_width(),8):
			colors[on.get_pixel(x,y).to_rgba32()] = true
	check(colors.size()>=150,"cave render retains terrain and atmosphere detail")
	if not mobile:
		check(off.save_png("res://dist/Brumavale-Mina-sem-tocha.png")==OK,"save unlit comparison")
		check(on.save_png("res://dist/Brumavale-Mina.png")==OK,"save lit comparison")
	else:
		check(on.save_png("res://dist/Brumavale-Tocha-Mobile.png")==OK,"save mobile preview")
	check(main.model.toggle_torch(),"turn torch off through gameplay")
	var relit_off:Image=await _capture()
	check(absf(_terrain_luminance(relit_off)-before)<0.025,"darkness returns when extinguished")
	check(main.model.toggle_torch(),"relight torch")
	p.torchTime=0.05
	main.model.tick(0.1)
	var expired:Image=await _capture()
	check(not p.torchLit and absf(_terrain_luminance(expired)-before)<0.025,"darkness returns when fuel expires")
	DirAccess.remove_absolute(main.save_path)
	main.queue_free()
	await process_frame

func _run() -> void:
	await _render_profile(false)
	await _render_profile(true)
	print("BRUMAVALE RENDER: ", "OK" if failures==0 else "%d failures" % failures)
	quit(0 if failures==0 else 1)
