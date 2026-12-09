extends SceneTree
const Hero=preload("res://game/hero_art.gd")
const Art=preload("res://game/art_direction.gd")
const C=preload("res://game/content.gd")
const Model=preload("res://game/model.gd")
const Ancestry=preload("res://game/ancestry_rules.gd")
const World=preload("res://game/world_view.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:failures+=1;push_error(msg)
func digest(im:Image)->String:return im.get_data().hex_encode().sha256_text()
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var all:Dictionary={}
	for race in Hero.RACES:
		for silhouette in ["rugged","graceful"]:
			var a:Dictionary={"race":race,"silhouette":silhouette,"skin":Ancestry.look(race)[1][0],"hair":"#382a29","tunic":"#4c8a77","accent":"#c69a62","eyes":"#b5c9b5","hairStyle":"classic","detail":"none","heritage":"0","bodyType":"1","trimStyle":"plain"}
			for facing in ["down","right","up"]:
				for phase in 2:
					var raw:=Hero.raw(race,silhouette,facing,phase)
					check(raw!=null and raw.get_size()==Vector2i(112,112) and raw.get_used_rect().size.y>=72,"original pose "+race+silhouette+facing+str(phase))
					if raw==null:continue
					var h:=digest(raw)
					check(not all.has(h),"unique original pose")
					all[h]=true
			var base:=digest(Hero.avatar(a,"down",0))
			for change in [{"skin":Ancestry.look(race)[1][1]},{"hair":"#d4bb80"},{"tunic":"#ad4458"},{"accent":"#90b7dd"},{"eyes":"#f9dc68"},{"bodyType":"2"},{"heritage":"2"},{"hairStyle":"braid"},{"detail":"brooch"},{"trimStyle":"contrast"}]:
				var changed:=a.duplicate()
				changed.merge(change,true)
				check(digest(Hero.avatar(changed,"down",0))!=base,"visual option "+race+" "+str(change))
			for choice in {"hairStyle":["classic","cropped","long","braid","bald","tied","crest","shaved"],"detail":["none","beard","scar","circlet","cloak","earring","mark","brooch"],"trimStyle":["plain","embroidered","contrast"]}:
				var appearances:Dictionary={}
				for value in {"hairStyle":["classic","cropped","long","braid","bald","tied","crest","shaved"],"detail":["none","beard","scar","circlet","cloak","earring","mark","brooch"],"trimStyle":["plain","embroidered","contrast"]}[choice]:
					var changed:=a.duplicate()
					changed[choice]=value
					var h:=digest(Hero.avatar(changed,"down",0))
					check(not appearances.has(h),"unique choice "+race+" "+silhouette+" "+choice+" "+value+" duplicates "+str(appearances.get(h,"")))
					appearances[h]=value
	check(all.size()==144,"144 original poses")
	for race in Hero.RACES:
		for silhouette in ["rugged","graceful"]:
			var appearance:Dictionary={"race":race,"silhouette":silhouette}
			for facing in ["down","up","left","right"]:
				for phase in 3:
					var raw:=Hero.raw(race,silhouette,facing,phase)
					for off in [false,true]:
						var anchor:=Hero.hand_pixel(appearance,facing,phase,off)
						check(Rect2(0,0,112,112).has_point(anchor),"hand anchor within cell "+race+facing)
	var original:=Hero.raw("human","rugged","down",0)
	var sharp:=Hero.refine_readability(original)
	check(sharp.get_used_rect()==original.get_used_rect(),"readability preserves silhouette bounds")
	check(digest(original)!=digest(sharp),"readability adjusts opaque detail")
	for y in original.get_height():
		for x in original.get_width():
			check(is_equal_approx(original.get_pixel(x,y).a,sharp.get_pixel(x,y).a),"readability preserves alpha")
	check(Hero.weapon_pivot("bow")!=Hero.weapon_pivot("dagger"),"distinct weapon grips")
	var sample:Dictionary={"race":"human","silhouette":"rugged"}
	var pose:Dictionary={"torso":Vector2(.4,-.5),"grip":Vector2(3,-2),"off_grip":Vector2(-1,-1)}
	for facing in ["down","up","left","right"]:
		for phase in 3:
			var a:=Hero.hand_pixel(sample,facing,phase)/112.0
			var b:=Hero.hand_pixel(sample,facing,phase,true)/112.0
			check(Hero.articulated_offset(sample,facing,phase,a,pose).is_equal_approx(pose.grip),"primary hand matches mesh")
			check(Hero.articulated_offset(sample,facing,phase,b,pose).is_equal_approx(pose.off_grip),"off hand matches mesh")
			check(Hero.articulated_offset(sample,facing,phase,Vector2(.5,1),pose).length()<.01,"feet remain anchored")
	var m:=Model.new()
	m.start({"name":"Aparência","race":"human","classId":"guardian","silhouette":"graceful","trimStyle":"embroidered","hairStyle":"tied","detail":"earring"})
	var p:Dictionary=m.state.player
	var saved:=m.save()
	var stats:=[p.maxHp,p.maxMana,p.attack,p.defense]
	check(p.avatar.silhouette=="graceful" and p.avatar.trimStyle=="embroidered" and p.avatar.hairStyle=="tied","new appearance persists")
	check(m.customize_appearance("silhouette","rugged") and m.customize_appearance("trimStyle","contrast"),"town customization")
	check([p.maxHp,p.maxMana,p.attack,p.defense]==stats,"appearance does not change stats")
	check(m.restore(saved) and m.state.player.avatar.silhouette=="graceful","save migration retains new cosmetics")
	var world:=World.new()
	world._safe_rendering=true
	root.add_child(world)
	await process_frame
	for facing in ["down","up","left","right"]:
		var no_gear:=world._art_frame(m.state.player.avatar,facing,0,{}).get_image()
		var gear:=world._art_frame(m.state.player.avatar,facing,0,{"armor":"mail","head":"helmet","boots":"boots"}).get_image()
		check(digest(no_gear)==digest(gear),"body equipment invisible")
	for id in C.MAPS:
		var map:Dictionary=C.MAPS[id]
		var cover:Dictionary={}
		for site in Art.buildings(map):
			for tile in site.cells:
				check(not cover.has(tile),"no duplicated facade "+id)
				cover[tile]=true
			if site.get("flat",false):check(id!="village","original village art preserved")
		var count:=0
		for row in map.tiles:
			for token in row:
				if token in ["H","W","D"]:count+=1
		check(cover.size()==count,"complete wall and house footprints "+id)
	print("HERO ART: ",all.size()," original poses; 24 racial models; 48 maps; ",failures," failures")
	world.queue_free()
	await process_frame
	quit(failures)
