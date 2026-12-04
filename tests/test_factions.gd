extends SceneTree
const C=preload("res://game/content.gd")
const F=preload("res://game/faction_rules.gd")
const Model=preload("res://game/model.gd")
const Main=preload("res://game/main.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		push_error(msg)
		failures+=1
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var main:=Main.new()
	main.save_path="user://brumavale-factions-test.json"
	root.add_child(main)
	main.set_process(false)
	await process_frame
	for id in C.FACTIONS:
		main._start_game({"name":"Vigia","classId":"guardian"})
		var model=main.model
		var p:Dictionary=model.state.player
		check(not model.join_faction(id) and not model.accept_faction_service(),"not in capital")
		model._destination("capital",C.MAPS.capital.start)
		check(model.join_faction(id),"join "+id)
		check(not model.join_faction(id),"permanent affiliation")
		var initial_rep:int=p.reputation
		var initial_xp:int=p.xp
		for index in F.MISSIONS[id].size():
			var mission:Dictionary=F.MISSIONS[id][index]
			var before:int=p.reputation
			if before<F.REQUIREMENTS[index]:
				check(not model.accept_faction_service(),"rep prerequisite")
				model._reputation(id,F.REQUIREMENTS[index]-before)
			check(model.accept_faction_service() and not model.accept_faction_service(),"accept once")
			check(not model.claim_faction_service(),"incomplete")
			match mission.kind:
				"deliver":
					for material in mission.materials:
						check(C.ITEMS.has(material),"valid material")
						model._add_item(material,mission.materials[material])
				"survey":
					var markers:Array=[]
					for zone in C.MAPS[mission.map].zones: markers.append(zone.marker)
					for marker in mission.markers:
						check(marker in markers,"valid survey marker")
						p.exploration.flags[marker]=true
				"hunt","rank":
					var candidates:Array=[]
					for enemy in model._worlds[mission.map].enemies:
						if F.matches(mission,mission.map,enemy,enemy.get("optional_encounter",false)): candidates.append(enemy)
					check(not candidates.is_empty(),"valid targets "+mission.title)
					if not candidates.is_empty():
						var e:Dictionary=candidates[0]
						model._faction_hunt(e,mission.kind=="rank")
						check(p.factionService.kills==0,"wrong map")
						model._destination(mission.map,C.MAPS[mission.map].start)
						for i in mission.count:
							model._faction_hunt(e,mission.kind=="rank")
						model._faction_hunt(e,mission.kind=="rank")
						check(p.factionService.kills==mission.count,"bounded hunt")
						check(not model.claim_faction_service(),"return to capital")
						model._destination("capital",C.MAPS.capital.start)
			var save:Dictionary=model.save()
			check(model.restore(JSON.stringify(save)),"restore active service")
			p=model.state.player
			var rep:int=p.reputation
			var stock:int=p.inventory.get(mission.gift,0)
			check(model.claim_faction_service(),"claim "+mission.title)
			check(p.reputation==rep+mission.rep and p.inventory.get(mission.gift,0)==stock+mission.quantity,"reward exact")
			check(not model.claim_faction_service(),"claim once")
		check(p.factionService.completed==4 and not model.accept_faction_service(),"finite service chain")
		check(p.xp==initial_xp and p.reputation>initial_rep,"no bonus XP")
		model._reputation(id,400)
		check(F.rank(p.reputation)==5,"max rank")
		check(model.claim_faction(),"legacy reward")
		var save:Dictionary=model.save()
		save.player.erase("factionService")
		check(model.restore(JSON.stringify(save)) and model.state.player.faction==id and model.state.player.factionReward and model.state.player.factionService.completed==0,"old v14 affiliation")
		main.ui.update_state(model.state)
		main.ui.toggle_panel("factions")
		check(main.ui.is_planner_open(),"pause panel")
		for pixels in [Vector2(360,640),Vector2(640,360),Vector2(1152,720)]:
			main.ui.size=pixels
			main.ui._layout()
			await process_frame
			check(main.ui._panel_body.size.x<=main.ui._panel_scroll.size.x+1,"responsive "+id)
		main.ui._close_panel()
	# Real enemy defeat uses the same hook (not simulated progress).
	main._start_game({"name":"Caçador","classId":"guardian"})
	var model=main.model
	model._destination("capital",C.MAPS.capital.start)
	model.join_faction("wardens")
	model.accept_faction_service()
	model._destination("forest",C.MAPS.forest.start)
	for enemy in model.state.enemies:
		if enemy.type=="wolf" and not enemy.get("optional_encounter",false):
			enemy.hp=0
			model._defeat_enemy(enemy)
			break
	check(model.state.player.factionService.kills==1,"real defeat credited")
	main.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://brumavale-factions-test.json"))
	print("FACTION TESTS: ","OK" if failures==0 else "%d failures"%failures)
	quit(failures)
