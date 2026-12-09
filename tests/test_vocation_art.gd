extends SceneTree
const A=preload("res://game/vocation_art.gd")
const H=preload("res://game/hero_art.gd")
const V=preload("res://game/vocation_rules.gd")
var failures:int=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	check(A.ICONS.get_size()==Vector2(480,384),"180-icon atlas dimensions")
	check(A.AREAS.get_size()==Vector2(240,576),"60-frame area atlas dimensions")
	var ids:Dictionary={}
	for race in V.CATALOG:
		for class_id in V.CLASSES:
			for spec in V.skills(race,class_id):
				check(A.profile(spec.id)==spec,"visual profile matches spell "+spec.id)
				var icon:AtlasTexture=A.icon(spec.id)
				check(icon!=null and icon.region.size==Vector2(32,32),"skill icon "+spec.id)
				check(not ids.has(str(icon.region)),"unique icon region")
				ids[str(icon.region)]=true
		for direction in ["down","up","left","right"]:
			for phase in [0,1]:
				var images:Dictionary={}
				for class_id in V.CLASSES:
					var avatar:Dictionary={"race":race,"classId":class_id,"vocationMode":true}
					var im:Image=H.avatar(avatar,direction,phase)
					check(im!=null and im.get_used_rect().has_area(),"directional frame "+race+"/"+class_id+"/"+direction)
					if im!=null:
						var key:String=im.get_data().hex_encode().sha256_text()
						check(not images.has(key),"class clothing differs "+race+"/"+direction)
						images[key]=true
	check(ids.size()==180,"all icons addressed")
	print("VOCATION ART: ",failures," failures")
	quit(1 if failures else 0)
