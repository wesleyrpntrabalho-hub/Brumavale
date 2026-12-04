extends SceneTree
const C=preload("res://game/content.gd")
const Model=preload("res://game/model.gd")
const B=preload("res://game/biomes.gd")
const D=preload("res://game/depths.gd")
var failures:=0

func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func f(map_id:String,id:String)->Dictionary:
	for feature in C.MAPS[map_id].features:
		if feature.id==id: return feature
	return {}

func touch(model,feature:Dictionary)->bool:
	model.dismiss_notice()
	for d in B.STEPS:
		var p:Vector2i=B.point(feature)+d
		if model._walkable(p) and not model._occupied(p):
			model.state.player.x=p.x
			model.state.player.y=p.y
			return model.interact(B.point(feature))
	return false

func _initialize()->void:
	call_deferred("_run")

func _run()->void:
	var model:=Model.new()
	model.start({"name":"Cartógrafo","classId":"guardian"})
	var old:Dictionary=model.save()
	old.player.gold=137
	old.player.exploration.flags.amber_supplies=true
	for id in D.IDS: old.worlds.erase(id)
	check(model.restore(JSON.stringify(old)),"actual pre-depths v14 save migrates")
	check(model.state.player.gold==137 and model._explored_flag("amber_supplies") and model.save().worlds.size()==32,"old progress and new worlds")
	model._destination("root_lake",C.MAPS.root_lake.start)
	model.state.player.inventory.erase("rope")
	touch(model,f("root_lake","depths-rope"))
	check(model.state.mapId=="root_lake" and not model._explored_flag("depths-rope"),"rope required")
	model._add_item("rope",1)
	check(touch(model,f("root_lake","depths-rope")) and model.state.mapId==D.IDS[0],"entry with reusable rope")
	check(model.state.player.inventory.rope==1,"rope is reusable")
	check(model._take_step(Vector2i(3,7)) and model._take_step(Vector2i(2,7)) and model.state.mapId=="root_lake","ungated return")
	touch(model,f("root_lake","depths-shortcut"))
	check(model.state.mapId=="root_lake" and not model._explored_flag("depths-shortcut"),"locked shortcut")
	check(touch(model,f("root_lake","depths-rope")),"enter again")
	for i in D.IDS.size():
		var id:String=D.IDS[i]
		var m:Dictionary=C.MAPS[id]
		check(model.state.mapId==id and m.floor==-4-i and m.enemies.size()==13 and m.zones.size()==5,"expedition level "+id)
		var treasure:Dictionary=f(id,m.survey.treasure)
		var general:Dictionary=model._find_id(model.state.enemies,m.survey.elite)
		check(general.maxHp==m.pawn_hp*4 and B.neutral(general),"regional general")
		touch(model,treasure)
		check(not model._explored_flag(treasure.id),"relic locked by markers")
		for zone in m.zones:
			check(touch(model,f(id,zone.marker)),"register "+str(zone.marker))
		touch(model,treasure)
		check(not model._explored_flag(treasure.id),"relic still guarded")
		model.dismiss_notice()
		var hp:int=model.state.player.hp
		check(model._take_step(B.point(f(id,id+"-trap-0"))) and model.state.player.hp<hp,"active pressure plate hurts")
		check(touch(model,f(id,id+"-lever")) and model._explored_flag(id+"-safe"),"disarm plates")
		hp=model.state.player.hp
		check(model._take_step(B.point(f(id,id+"-trap-1"))) and model.state.player.hp==hp,"disarmed pressure plate safe")
		model._damage_enemy(general,general.hp,"skill")
		check(model._explored_flag("defeat:"+general.id),"defeat flag")
		check(touch(model,treasure) and model._explored_flag(treasure.id),"relic unlocked")
		var gold:int=model.state.player.gold
		touch(model,treasure)
		check(model.state.player.gold==gold,"one-time reward")
		if i<2:
			check(touch(model,f(id,id+"-descent")) and model.state.mapId==D.IDS[i+1],"next floor")
			check(model._take_step(Vector2i(3,7)) and model._take_step(Vector2i(2,7)) and model.state.mapId==id,"return from deeper floor")
			check(touch(model,f(id,id+"-descent")),"descend again")
	check(touch(model,f(D.IDS[2],"depths-return")) and model.state.mapId=="root_lake","secret return")
	check(touch(model,f("root_lake","depths-shortcut")) and model.state.mapId==D.IDS[2],"bidirectional shortcut")
	check(model.restore(JSON.stringify(model.save())) and model._explored_flag("silent_abyss-relic") and model._explored_flag("silent_abyss-safe"),"progress persists")
	print("DEPTHS: ",failures," failures")
	quit(1 if failures else 0)
