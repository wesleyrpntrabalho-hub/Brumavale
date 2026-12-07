extends SceneTree
const Model = preload("res://game/model.gd")
const World = preload("res://game/world_view.gd")
const C = preload("res://game/content.gd")
var failures := 0

func check(ok: bool,label: String) -> void:
	if not ok:
		failures+=1
		push_error(label)

func _initialize() -> void:
	call_deferred("_run")

func _talk(model, id: String) -> bool:
	if not model.talk(id): return false
	for i in 2000:
		if model.state.notice!=null: return true
		if model._action.is_empty(): return model.state.notice!=null
		model.tick(0.12)
	return false

func _run() -> void:
	var world = World.new()
	root.add_child(world)
	await process_frame
	var model = Model.new()
	model.terrain_override=world.is_walkable
	model.start({"name":"Auditoria","classId":"guardian"})
	model.set_auto_loot(false)
	# Complete the original plot with kills and boss BEFORE accepting the quest.
	model._destination("cave",C.MAPS.cave.start)
	for i in 3:
		var enemy: Dictionary = model.state.enemies[i]
		model._damage_enemy(enemy,enemy.hp,"damage")
	var warden: Dictionary = model.state.enemies[C.MAPS.cave.base_enemy_count-1]
	check(warden.type=="warden","unique boss")
	model._damage_enemy(warden,warden.hp,"damage")
	var relic_loot: Dictionary = model.state.loot.back()
	check(relic_loot.items.has("relic"),"main trophy")
	model._pickup(relic_loot)
	model._destination("village",C.MAPS.village.start)
	check(_talk(model,"elder"),"elder reachable")
	model.dismiss_notice()
	check(model.state.quest.kills==3,"retroactive original hunt")
	check(_talk(model,"elder"),"elder hunt hand-in")
	model.dismiss_notice()
	check(model.state.quest.stage=="warden","main stage warden")
	check(_talk(model,"elder"),"elder relic hand-in")
	model.dismiss_notice()
	check(model.state.quest.stage=="complete","main complete")
	var gold: int = model.state.player.gold
	check(_talk(model,"elder"),"elder after complete")
	model.dismiss_notice()
	check(model.state.player.gold==gold,"main rewards once")
	model._award_xp(999999)
	for id in C.QUESTS:
		var task: Dictionary=C.QUESTS[id]
		var map: Dictionary=C.MAPS[id]
		var hunt_spawns:=0
		var boss_spawns:=0
		for sp in map.enemies:
			if sp.type==task.kill_type: hunt_spawns+=1
			if sp.type==task.boss: boss_spawns+=1
		check(hunt_spawns>=task.count and boss_spawns==1 and C.ENEMY_TYPES[task.boss].drop==task.token,"data "+id)
		model._destination(id,map.start)
		# one kill before acceptance; rest after.
		var first: Dictionary = {}
		for enemy in model.state.enemies:
			if enemy.type==task.kill_type:
				first=enemy
				break
		model._damage_enemy(first,first.hp,"damage")
		check(_talk(model,task.npc),"guide reachable "+id)
		model.dismiss_notice()
		var progress: Dictionary=model.state.quest.expeditions.get(id,{})
		check(progress.get("kills",0)>=1,"pre-accept credit "+id)
		if progress.is_empty(): continue
		var boss: Dictionary={}
		for enemy in model.state.enemies:
			if enemy.type==task.kill_type and enemy.alive:
				model._damage_enemy(enemy,enemy.hp,"damage")
			elif enemy.type==task.boss:
				boss=enemy
		check(progress.kills==task.count,"hunt complete "+id)
		model._damage_enemy(boss,boss.hp,"damage")
		var trophy: Dictionary=model.state.loot.back()
		check(trophy.items.has(task.token),"correct trophy "+id)
		# Reach the trophy with actual path/touch, then walk back to guide.
		model.interact(Vector2i(trophy.x,trophy.y))
		for i in 2500:
			if model.state.player.inventory.has(task.token): break
			if model.state.notice!=null: model.dismiss_notice()
			model.tick(0.12)
		check(model.state.player.inventory.has(task.token),"pickup reachable "+id)
		if not model.state.player.inventory.has(task.token): model._pickup(trophy)
		model._open_notice("shop","Test","Test")
		check(not model.sell(task.token),"protect trophy "+id)
		model.dismiss_notice()
		check(_talk(model,task.npc),"turn-in accessible "+id)
		model.dismiss_notice()
		check(progress.stage=="complete","quest complete "+id)
		check(not model.state.player.inventory.has(task.token),"trophy delivered "+id)
		gold=model.state.player.gold
		check(_talk(model,task.npc),"completed guide "+id)
		model.dismiss_notice()
		check(model.state.player.gold==gold,"reward only once "+id)
		print("MISSION ",id," OK" if progress.stage=="complete" else " FAILED")
	# Legacy six-kill save remains compatible and unique trophy is recovered.
	var legacy = model.save()
	legacy.version=3
	legacy.player.points=29
	legacy.player.erase("retiredPoints")
	legacy.quest.expeditions.crypt={"stage":"hunt","kills":6}
	legacy.quest.huntHistory={}
	legacy.quest.stage="warden"
	legacy.quest.bossDefeated=true
	legacy.player.inventory.erase("relic")
	legacy.worlds.cave.loot=[]
	legacy.player.nextXp=44+(int(legacy.player.level)-1)*22
	legacy.player.xp=floori(legacy.player.nextXp*0.45)
	var restored=Model.new()
	restored.terrain_override=world.is_walkable
	check(restored.restore(JSON.stringify(legacy)),"restore v3 and crypt migrated")
	if not restored.state.is_empty():
		check(restored.state.quest.expeditions.crypt.kills==5,"crypt corrected")
		var found:=false
		for loot in restored._worlds.cave.loot:
			if loot.items.has("relic"): found=true
		check(found,"recover missing unique seal")
		check(restored.state.player.level==legacy.player.level and restored.state.player.retiredPoints==legacy.player.points and not restored.state.player.has("points"),"preserve level and archive unused points")
		check(absf(float(restored.state.player.xp)/restored.state.player.nextXp-0.45)<0.01,"preserve XP progress fraction")
		print("All 14 missions audited.")
	print("BRUMAVALE QUEST TESTS: ","OK" if failures==0 else str(failures)+" errors")
	quit(failures)
