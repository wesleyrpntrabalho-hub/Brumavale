extends SceneTree
# Actual CanvasItem drawing path at two animation times plus the directional
# avatar renderer. This is evidence, not a substitute for live encounter tests.
const A=preload("res://game/vocation_art.gd")
const H=preload("res://game/hero_art.gd")
const V=preload("res://game/vocation_rules.gd")
const R=preload("res://game/combat_rules.gd")
class Gallery extends Node2D:
	var mode:String="effects"
	var age:float=.28
	var frames:Dictionary={}
	func _draw()->void:
		draw_rect(Rect2(0,0,1200,864),Color("#191e26"))
		for ri in A.RACES.size():
			for ci in A.CLASSES.size():
				var race:String=A.RACES[ri]
				var cls:String=A.CLASSES[ci]
				if mode=="effects":
					for rank in range(5):
						var id:String="vocation_%s_%s_%d"%[race,cls,rank+1]
						var spec:Dictionary=A.profile(id)
						var pos:=Vector2((ci*5+rank)*80,ri*72)
						draw_rect(Rect2(pos+Vector2.ONE,Vector2(78,70)),Color("#2a3239"))
						var hue:=Color(R.ELEMENTS.get(spec.element,R.ELEMENTS.physical).color)
						A.draw_signature(self,id,pos+Vector2(19,36),pos+Vector2(51,33),age,hue,false)
						draw_string(ThemeDB.fallback_font,pos+Vector2(6,64),str(rank+1)+" "+str(spec.get("behavior","")).left(10),HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#c8d1dc"))
				else:
					var pos:=Vector2(ci*400,ri*72)
					for di in range(4):
						var direction:String=["down","up","left","right"][di]
						var key:String=race+":"+cls+":"+direction
						draw_rect(Rect2(pos+Vector2(di*100+1,1),Vector2(98,70)),Color("#303842"))
						draw_texture_rect(frames[key],Rect2(pos+Vector2(di*100+20,1),Vector2(56,64)),false)
func _initialize()->void:
	call_deferred("_run")
func _capture(g:Gallery,out:String)->bool:
	g.queue_redraw()
	for i in range(3):
		await process_frame
		await RenderingServer.frame_post_draw
	var image:Image=root.get_texture().get_image()
	return image!=null and not image.is_empty() and image.save_png(out)==OK
func _run()->void:
	var output:String=OS.get_environment("AUDIT_OUT")
	if output.is_empty():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(output)
	root.size=Vector2i(1200,864)
	root.content_scale_size=Vector2i(1200,864)
	var g:=Gallery.new()
	root.add_child(g)
	var ok:bool=await _capture(g,output+"/vocation-effects-early.png")
	g.age=.62
	ok=(await _capture(g,output+"/vocation-effects-late.png")) and ok
	g.mode="avatars"
	for race in A.RACES:
		for cls in A.CLASSES:
			for direction in ["down","up","left","right"]:
				var avatar:Dictionary={"race":race,"classId":cls,"vocationMode":true}
				g.frames[race+":"+cls+":"+direction]=ImageTexture.create_from_image(H.avatar(avatar,direction,0))
	ok=(await _capture(g,output+"/vocation-directional-avatars.png")) and ok
	print("VOCATION RENDER GALLERY: ","OK" if ok else "FAILED")
	quit(0 if ok else 1)
