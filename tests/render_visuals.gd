extends SceneTree
## Optional OpenGL software-rendered smoke test on a runner with Xvfb.
const Main = preload("res://game/main.gd")
var main: Node

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(1152, 720)
	main = Main.new()
	main.save_path = "user://brumavale-render-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted = true
	await process_frame
	main._start_game({"name":"Ari","classId":"guardian"})
	main.model._destination("cave", {"x":18,"y":12})
	var p: Dictionary = main.model.state.player
	p.torchLit = true
	p.torchTime = 300.0
	p.worldMinutes = 480
	for frame in range(12):
		main._process(0.06)
		await process_frame
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.is_empty() or image.get_width() < 640:
		push_error("Cave render did not produce an image")
		quit(1)
		return
	var colors := {}
	for y in range(0,image.get_height(),8):
		for x in range(0,image.get_width(),8):
			colors[image.get_pixel(x,y).to_rgba32()] = true
	if colors.size() < 150:
		push_error("Cave render lacks terrain and atmosphere detail")
		quit(1)
		return
	var error := image.save_png("res://dist/Brumavale-Mina.png")
	DirAccess.remove_absolute(main.save_path)
	print("BRUMAVALE RENDER: ", "OK" if error==OK else "image save failed")
	quit(0 if error==OK else 1)
