extends SceneTree
const Main=preload("res://game/main.gd")
const H=preload("res://game/hero_art.gd")
const V=preload("res://game/vocation_rules.gd")
const N=preload("res://game/network.gd")
var failures:int=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func digest(im:Image)->String:
	if im==null:return ""
	return im.get_data().hex_encode().sha256_text()
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var poses:int=0
	for race in V.CATALOG:
		for cls in V.CLASSES:
			for facing in ["down","up","left","right"]:
				for phase in [0,1,2]:
					var a:Dictionary={"race":race,"classId":cls,"gender":"male","vocationMode":true,"silhouette":"rugged"}
					var b:Dictionary=a.duplicate()
					b.gender="female"
					var male:Image=H.avatar(a,facing,phase)
					var female:Image=H.avatar(b,facing,phase)
					check(male!=null and female!=null and male.get_used_rect().has_area() and female.get_used_rect().has_area(),"body art "+race+"/"+cls+"/"+facing)
					check(digest(male)!=digest(female),"distinct body raster "+race+"/"+cls+"/"+facing)
					poses+=2
			var a:Dictionary={"race":race,"classId":cls,"gender":"female","vocationMode":true,"silhouette":"rugged"}
			var b:Dictionary=a.duplicate()
			b.silhouette="graceful"
			check(H.body_model(a)==H.body_model(b),"clothing independent of body")
			check(digest(H.avatar(a,"down",0))!=digest(H.avatar(b,"down",0)),"visible garment cut "+race+"/"+cls)
	var main:=Main.new()
	main.save_path="user://brumavale-customization-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	var ui=main.ui
	ui._show_creator()
	ui._select_race("human")
	ui._select_class("mystic")
	ui._select_color("gender","male")
	var before:String=digest(ui._hero_preview.texture.get_image())
	ui._select_color("gender","female")
	check(digest(ui._hero_preview.texture.get_image())!=before,"gender selection updates live preview")
	ui._select_color("bodyType","2")
	var after:String=digest(ui._hero_preview.texture.get_image())
	ui._select_color("bodyType","0")
	check(digest(ui._hero_preview.texture.get_image())!=after,"body slider updates preview")
	ui._select_color("hair","#e0b65a")
	check(ui._avatar.hair=="#e0b65a","hair color stored")
	ui._select_style(3,"hairStyle")
	check(ui._avatar.hairStyle=="braid","hair selection stored")
	ui._turn_portrait(1)
	check(ui._preview_facing=="right","portrait rotation")
	check(N._wire_avatar(ui._avatar).gender=="female","online appearance field preserved")
	var avatar:Dictionary=ui._avatar.duplicate()
	avatar.vocationMode=true
	main._start_game(avatar)
	check(main.model.state.player.avatar.gender=="female","creation persists gender")
	check(main.model.state.player.avatar.hairStyle=="braid","creation persists hairstyle")
	check(main.model.state.player.avatar.bodyType=="0","creation persists body")
	var legacy:Dictionary=main.model.save()
	legacy.player.avatar.erase("gender")
	check(main.model.restore(legacy) and main.model.state.player.avatar.gender=="legacy","legacy saves keep original silhouette")
	main.queue_free()
	await process_frame
	for suffix in ["",".tmp",".bak",".write"]:DirAccess.remove_absolute("user://brumavale-customization-test.json"+suffix)
	print("CUSTOMIZATION: ",poses," rendered frames; ",failures," failures")
	quit(1 if failures else 0)
