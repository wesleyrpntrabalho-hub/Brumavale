extends SceneTree
const Model = preload("res://game/model.gd")
const World = preload("res://game/world_view.gd")
const Content = preload("res://game/content.gd")
const UI = preload("res://game/game_ui.gd")
const Launcher = preload("res://boot/launcher.gd")
var failure := 0
func check(condition: bool, message: String) -> void:
	if not condition:
		failure += 1
		push_error(message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var launcher = Launcher.new()
	check(launcher._valid_manifest({"protocol":1,"revision":3,"sha256":"a".repeat(64),"size":1000}),"valid update manifest")
	check(not launcher._valid_manifest({"protocol":1,"revision":2,"sha256":"a".repeat(64),"size":1000}),"reject old revision")
	check(not launcher._valid_manifest({"protocol":1,"revision":3,"sha256":"bad","size":1000}),"reject invalid hash")
	launcher.free()
	var world = World.new()
	root.add_child(world)
	await process_frame
	var model = Model.new()
	model.terrain_override = world.is_walkable
	model.start({"name":"Teste","classId":"guardian"})
	model.set_auto_loot(false)
	check(model.state.player.level == 1,"new game")
	check(not model.state.player.has("points"),"no spendable points")
	for id in Content.MAPS:
		var map: Dictionary = Content.MAPS[id]
		var layer = world._layer_for(id)
		check(layer != null,"map layer "+id)
		var visited: Dictionary = {}
		var first := Vector2i(map.start.x,map.start.y)
		var queue: Array[Vector2i] = [first]
		visited[first] = true
		var idx := 0
		while idx < queue.size():
			var point: Vector2i = queue[idx]
			idx += 1
			for offset in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				var next: Vector2i = point + offset
				if not visited.has(next) and world.is_walkable(id,next.x,next.y):
					visited[next] = true
					queue.append(next)
		for exit in map.exits:
			check(visited.has(Vector2i(exit.x,exit.y)),"exit reachable "+id)
			check(world.is_walkable(id,exit.x,exit.y),"exit walkable "+id)
			check(world.is_walkable(exit.to,exit.spawn.x,exit.spawn.y),"spawn walkable "+exit.to)
		for e in map.enemies:
			check(world.is_walkable(id,e.x,e.y),"enemy walkable "+e.id)
			check(visited.has(Vector2i(e.x,e.y)),"enemy reachable "+e.id)
		for resource in map.resources:
			check(world.is_walkable(id,resource.x,resource.y),"resource walkable "+resource.id)
			check(visited.has(Vector2i(resource.x,resource.y)),"resource reachable "+resource.id)
		for npc in map.npcs:
			check(world.is_walkable(id,npc.x,npc.y),"npc walkable "+npc.id)
	model._award_xp(model.state.player.nextXp)
	check(model.state.player.level == 2 and not model.state.player.has("points"),"level no longer grants points")
	var attack: int = model.state.player.attack
	model._practice_mastery("sword",model.mastery_required(0))
	check(model.state.player.attack==attack+1,"mastery increases attack")
	while model.state.player.mastery.sword<5:
		model._practice_mastery("sword",model.mastery_required(model.state.player.mastery.sword))
	check(int(model.state.player.skills.get("sword",0))==0,"level gate")
	while model.state.player.level<10: model._award_xp(model.state.player.nextXp-model.state.player.xp)
	check(model.state.player.level >= 10,"reach level 10")
	check(model.state.player.skills.sword==1,"automatic unlock at level 10")
	check(model.select_skill("sword"),"select unlocked sword technique")
	check(model.state.player.ability.name=="Golpe devastador","unlocked ability active")
	for i in model.technique_required(1): model._practice_technique("sword")
	check(model.state.player.ability.rank==2,"rank 2 by technique usage")
	model._add_item("bow",1)
	check(model.use_item("bow"),"cross-class weapon")
	check(model.state.player.range==5 and model.state.player.selectedSkill=="basic","bow grants ranged reach")
	for branch in ["bow","staff","shield"]:
		while model.state.player.mastery[branch]<5:
			model._practice_mastery(branch,model.mastery_required(model.state.player.mastery[branch]))
		check(model.state.player.skills[branch]==1,"automatic unlock "+branch)
	check(model.state.player.skills.bow == 1,"bow skill")
	check(model.state.player.skills.staff == 1,"staff skill")
	check(model.state.player.skills.shield == 1,"shield skill")
	model._add_item("woodshield",1)
	model.use_item("sword")
	check(model.state.player.equipment.get("shield")=="woodshield" or model.use_item("woodshield"),"equip shield")
	check(model.select_skill("shield"),"activate shield skill")
	model._add_item("sword_4",1)
	check(not model.use_item("sword_4"),"high-tier mastery restriction")
	model._destination("forest",{"x":3,"y":12})
	world.update_world(model)
	model._open_expedition(Content.MAPS.forest.npcs[0])
	check(model.state.quest.expeditions.forest.stage=="hunt","new quest accepted")
	model.dismiss_notice()
	for i in range(5):
		var e: Dictionary = model.state.enemies[i]
		model._damage_enemy(e,e.hp,"skill")
	check(model.state.quest.expeditions.forest.kills==5,"hunt progression")
	var boss: Dictionary=model.state.enemies[Content.MAPS.forest.base_enemy_count-1]
	model._damage_enemy(boss,boss.hp,"skill")
	var loot: Dictionary = model.state.loot.back()
	check(loot.items.has("forest_token") and loot.items.size() >= 2,"boss trophy plus gear")
	model._pickup(loot)
	model._open_expedition(Content.MAPS.forest.npcs[0])
	check(model.state.quest.expeditions.forest.stage=="complete","quest redeemed")
	model.dismiss_notice()
	var restored = Model.new()
	restored.terrain_override = world.is_walkable
	check(restored.restore(JSON.stringify(model.save())),"new save round trip")
	if restored.state.is_empty():
		quit(1)
		return
	check(restored.state.player.skills.sword==2,"skills persisted")
	var old = model.save()
	old.version=1
	old.mapId="village"
	old.player.x=14
	old.player.y=14
	old.player.equipment.weapon="sword"
	for k in ["points","mastery","skills","selectedSkill"]:old.player.erase(k)
	old.quest.erase("expeditions")
	for id in ["forest","ruins","crypt"]:old.worlds.erase(id)
	var migrated = Model.new()
	migrated.terrain_override = world.is_walkable
	check(migrated.restore(JSON.stringify(old)),"old save migration")
	check(not migrated.state.player.has("points") and migrated.state.player.retiredPoints == (migrated.state.player.level-1)*3,"old points archived")
	# v2 saves retain existing invested points and initialize new branches and zones.
	var v2 = model.save()
	v2.version = 2
	for branch in ["dagger","axe","spear","crossbow","greatsword"]: v2.player.mastery.erase(branch)
	for field in ["professions","passives","faction","factionReward","reputation","resourceCooldowns","discovered"]: v2.player.erase(field)
	for id in Content.MAPS:
		if not id in ["village","cave","forest","ruins","crypt"]: v2.worlds.erase(id)
	var v2_model = Model.new()
	v2_model.terrain_override = world.is_walkable
	check(v2_model.restore(JSON.stringify(v2)),"v2 save migration")
	check(v2_model.state.player.mastery.has("dagger") and v2_model.state.player.skills.sword == 2,"v2 skills retained")
	var resource: Dictionary = Content.MAPS.village.resources[0]
	model._destination("village",resource)
	var material: String = Content.PROFESSIONS[resource.kind].materials[resource.tier-1]
	check(model.gather(resource.id),"gather resource")
	check(model.state.player.inventory.has(material),"resource received")
	check(not model.gather(resource.id),"resource cooldown")
	model._add_item("herb",2)
	model.state.player.gold += 50
	check(model.craft("health"),"craft potion")
	check(model.state.player.professions.alchemy.xp > 0,"craft profession xp")
	var before_defense: int = model.state.player.defense
	model._practice_passive("vigor",model.passive_required(model.state.player.passives.vigor))
	check(model.state.player.defense == before_defense+1,"passive talent by practice")
	model._award_xp(100000)
	for branch in ["dagger","axe","spear","crossbow","greatsword"]:
		var id: String = branch+"_1"
		model._add_item(id,1)
		check(model.use_item(id),"equip "+branch)
		check(model.state.player.range == Content.BRANCHES[branch].range,"reach follows equipped weapon")
		while model.state.player.mastery[branch]<5:
			model._practice_mastery(branch,model.mastery_required(model.state.player.mastery[branch]))
		check(model.state.player.skills[branch]>=1,"new branch technique "+branch)
	model._destination("capital",Content.MAPS.capital.start)
	check(model.join_faction("wardens"),"join faction")
	model._reputation("wardens",50)
	check(model.claim_faction(),"faction reward")
	check(not model.claim_faction(),"claim once")
	check(model.state.player.discovered.has("capital"),"discovery")
	for id in Content.MAPS:
		model._destination(id,Content.MAPS[id].start)
		world.update_world(model,0.1)
		await process_frame
	# Migration from the published 1.0.0 format (version 3).
	var old_v3 = model.save()
	for field in ["advancedRanks","advancedBranch","quality","refinements","bestiary","pets","mounts","farm","contracts","worldMinutes","stamina","bank","house","pet","mount"]:
		old_v3.player.erase(field)
	old_v3.mapId="capital"
	old_v3.player.x=Content.MAPS.capital.start.x
	old_v3.player.y=Content.MAPS.capital.start.y
	for id in ["sanctuary","volcano","home"]: old_v3.worlds.erase(id)
	var migration = Model.new()
	migration.terrain_override = world.is_walkable
	check(migration.restore(JSON.stringify(old_v3)),"1.0 migration")
	check(migration.state.player.advancedRanks.has("sword"),"advanced defaults")
	model._destination("capital",Content.MAPS.capital.start)
	model.state.player.gold += 6000
	check(model.bank_move(1000) and model.state.player.bank == 1000,"bank deposit")
	check(model.bank_move(-100) and model.state.player.bank==900,"bank withdrawal")
	model._add_item("rune_fragment",3)
	var old_attack: int = model.state.player.attack
	var weapon: String = model.state.player.equipment.weapon
	# A prior random drop may already have improved the equipped weapon.
	var previous_quality: int = int(model.state.player.quality.get(weapon,0))
	check(model.refine(weapon),"refinement")
	check(model.state.player.attack == old_attack+2,"refined attack")
	var drop: Dictionary = {"id":"test-quality","x":model.state.player.x,"y":model.state.player.y,"items":{weapon:1},"gold":0,"rolls":{weapon:3}}
	model.state.loot.append(drop)
	model._pickup(drop)
	check(model.state.player.quality[weapon]==3 and model.state.player.attack==old_attack+2+(3-previous_quality)*2,"loot quality")
	model._add_item("herb",8)
	check(model.contract("herbs"),"daily contract")
	check(not model.contract("herbs"),"daily contract only once")
	check(model.companion("fox","pet") and model.state.player.pet=="fox","companion")
	check(model.companion("elk","mount") and model._step_delay()<0.15,"mount speed")
	check(model.dye_tunic("#8165a2"),"customization")
	check(model.buy_house() and model.visit_home(),"property")
	model._add_item("wood",1)
	check(model.plant(0,"wood") and not model.harvest(0),"plant and grow")
	model.state.player.farm["0"].ready=Time.get_unix_time_from_system()-1
	check(model.harvest(0),"harvest")
	# unlock active second ability and verify effect plus dodge.
	model._destination("sanctuary",Content.MAPS.sanctuary.start)
	model.use_item("sword")
	while model.state.player.mastery.sword<10: model._practice_mastery("sword",model.mastery_required(model.state.player.mastery.sword))
	while model.state.player.skills.sword<3: model._practice_technique("sword")
	check(model.state.player.advancedRanks.sword>=1,"automatic advanced ability")
	check(model.state.player.advancedAbility.name=="Ruptura do Guardião","active advanced")
	var target: Dictionary = model.state.enemies[0]
	model.state.player.x = target.x
	model.state.player.y = target.y+1
	model.state.targetId=target.id
	model.state.player.mana=model.state.player.maxMana
	var old_hp: int=target.hp
	check(model.advanced() and target.hp<old_hp,"advanced deals damage")
	check(not model.advanced(),"advanced cooldown")
	# An actual dodge needs a legal tile, unlike the former stationary immunity.
	model.state.player.facing="left"
	var legal:=false
	for delta in Model.DIRECTIONS:
		var next:Vector2i=model._point(model.state.player)+delta
		if model._walkable(next) and not model._occupied(next) and not model._terrain.exits.any(func(exit):return model._point(exit)==next):
			legal=true
			break
	if not legal:
		model.state.player.x=model._terrain.start.x
		model.state.player.y=model._terrain.start.y
	var stamina: float = model.state.player.stamina
	check(model.dodge() and model.state.player.stamina==stamina-25,"dodge stamina")
	var hp: int = model.state.player.hp
	model._hurt(15)
	check(model.state.player.hp==hp,"dodge immunity")
	model.state.cooldowns.evade=0
	check(model.state.player.worldMinutes >= 0,"persistent time")
	check(model.claim_achievement("adept") and not model.claim_achievement("adept"),"achievement reward only once")
	var final_save = Model.new()
	final_save.terrain_override=world.is_walkable
	check(final_save.restore(JSON.stringify(model.save())),"expanded save round trip")
	check(final_save.state.player.house and final_save.state.player.bank==900,"property and bank persisted")
	world.update_world(model,0.1)
	await process_frame
	var ui = UI.new()
	ui.avatar_texture_provider = world.avatar_texture
	root.add_child(ui)
	await process_frame
	ui.show_play()
	ui.update_state(model.state)
	ui.toggle_panel("skills")
	ui.update_state(model.state)
	ui.toggle_panel("journal")
	ui.update_state(model.state)
	for panel in ["inventory","map","professions","factions","commerce","companions","property","bestiary","hunt","coop","settings"]:
		ui.toggle_panel(panel)
		ui.update_state(model.state)
		await process_frame
	print("BRUMAVALE TESTS: ", "OK" if failure == 0 else str(failure)+" failures")
	quit(failure)
