extends SceneTree
const C = preload("res://game/content.gd")
const B = preload("res://game/biomes.gd")
const Model = preload("res://game/model.gd")
const Art = preload("res://game/visuals.gd")
const Main = preload("res://game/main.gd")
var failures:=0

func check(condition: bool,msg: String) -> void:
	if not condition:
		failures+=1
		push_error(msg)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var model=Model.new()
	model.start({"name":"Lendas","classId":"guardian"})
	model.set_auto_loot(false)
	var ranks: Dictionary={"pawn":0,"general":0,"commander":0,"boss":0,"elite":0}
	var species: Dictionary={}
	var elite_families: Dictionary={}
	var saved: Dictionary=model.save()
	check(C.ENEMY_TYPES.size()==90 and B.NEW_SPECIES.size()==20 and B.FAMILIES.size()==9 and B.REGIONS.size()==37,"20 species, 9 families, 37 maps")
	check(C.MAPS.cave.pawn_hp==400,"starting pawn PV")
	for id in C.MAPS:
		var map: Dictionary=C.MAPS[id]
		var spawns: Array=saved.worlds[id].enemies
		check(not map.history.is_empty(),"local history "+id)
		check(map.enemies.size()==spawns.size(),"stable shape "+id)
		if map.biome=="safe":
			check(map.encounters.is_empty() and spawns.is_empty(),"safe refuge "+id)
			continue
		var occupied: Dictionary={}
		for e in map.npcs+map.exits+map.resources+map.features+map.enemies.slice(0,map.legacy_enemy_count):
			occupied[B.point(e)]=true
		for e in spawns.slice(map.legacy_enemy_count,spawns.size()-int(map.get("race_spawn_count",0))):
			ranks[e.rank]+=1
			check(e.optional_encounter and not occupied.has(B.point(e)) and B.walkable(map,B.point(e)),"new spawn walkable, non-overlapping "+e.id)
			check(e.hp==map.pawn_hp*B.RANKS[e.rank].hp and e.maxHp==e.hp,"regional rank HP "+e.id)
			occupied[B.point(e)]=true
			if e.rank=="pawn":
				species[e.type]=true
				check(e.type in B.REGIONS[id].species,"natural habitat "+e.id)
			else:
				check(B.challenge(e) and B.neutral(e) and not e.encounter_name.is_empty() and not e.encounter_lore.is_empty(),"opt-in challenge "+e.id)
			if e.rank=="elite":
				check(not elite_families.has(map.biome) and C.ITEMS.has(e.trophy),"one unique elite in every biome")
				elite_families[map.biome]=true
		for e in spawns:
			if e.rank=="pawn": check(e.maxHp>=400,"all common enemies at least 400 PV")
		check(map.encounters.size()==(4 if id==B.FAMILIES[map.biome].host else 1),"full rank encounter coverage "+id)
	# Mandatory routes remain available without entering any of the new arenas.
	for id in C.MAPS:
		var map: Dictionary=C.MAPS[id]
		var blocked: Dictionary={}
		for e in map.encounters+map.npcs: blocked[B.point(e)]=true
		var queue: Array[Vector2i]=[B.point(map.start)]
		var seen: Dictionary={queue[0]:true}
		var index:=0
		while index<queue.size():
			var pnt: Vector2i=queue[index];index+=1
			for step in B.STEPS:
				var near: Vector2i=pnt+step
				if not seen.has(near) and not blocked.has(near) and B.walkable(map,near):
					seen[near]=true
					queue.append(near)
		for gate in map.exits: check(seen.has(B.point(gate)),"exit without challenging rank "+id)
		for feature in map.features:
			if feature.kind in ["survey","passage"]: check(seen.has(B.point(feature)),"optional encounters do not block landmark "+feature.id)
	for type_id in B.NEW_SPECIES:
		check(species.has(type_id) and Art.monster_row(type_id)>=53,"new species appears and has its own animation "+type_id)
	check(ranks.general==33 and ranks.commander==9 and ranks.boss==9 and ranks.elite==9 and elite_families.size()==9,"33 generals, 9 commanders, 9 bosses, 9 elites")
	check(ranks.pawn==218,"218 additional common spawns")
	print("BIOME COUNTS: ",ranks)
	# Real version 10 shape: original health, no rank or biome records.
	var former: Dictionary=saved.duplicate(true)
	former.version=10
	for id in C.MAPS:
		former.worlds[id].enemies=former.worlds[id].enemies.slice(0,C.MAPS[id].legacy_enemy_count)
		for e in former.worlds[id].enemies:
			var spec: Dictionary=C.ENEMY_TYPES[e.type]
			e.maxHp=roundi(spec.hp*1.65) if e.get("elite",false) else spec.hp
			e.hp=e.maxHp
			e.erase("rank")
	former.worlds.cave.enemies[0].hp=5
	var warden: Dictionary=former.worlds.cave.enemies[C.MAPS.cave.base_enemy_count-1]
	warden.hp=0
	warden.alive=false
	former.player.gold=883
	former.player.mastery.sword=7
	former.player.exploration.flags["test-old-flag"]=true
	check(model.restore(JSON.stringify(former)),"migrate actual old shape")
	var migrated: Dictionary=model.save()
	check(migrated.version==14 and migrated.player.gold==883 and migrated.player.mastery.sword==7 and migrated.player.exploration.flags.has("test-old-flag"),"preserve character and flags")
	var wounded: Dictionary=migrated.worlds.cave.enemies[0]
	check(wounded.hp==roundi(5.0/float(former.worlds.cave.enemies[0].maxHp)*wounded.maxHp),"old fractional health")
	check(not migrated.worlds.cave.enemies[C.MAPS.cave.base_enemy_count-1].alive and migrated.quest.bossDefeated,"old story defeat preserved")
	var wrong: Dictionary=migrated.duplicate(true)
	wrong.worlds.forest.enemies.filter(func(e):return e.rank=="elite")[0].rank="pawn"
	check(not model.restore(wrong),"immutable rank validated")
	# An elite standing next to a player does not start an involuntary fight.
	var loc: String=B.FAMILIES.forest.host
	model._destination(loc,C.MAPS[loc].start)
	var elite: Dictionary=model._find_id(model.state.enemies,"biome-"+loc+"-elite")
	var player: Dictionary=model.state.player
	player.x=elite.x+1;player.y=elite.y
	var hp: int=player.hp
	for n in 50: model._update_enemy(elite,0.12)
	check(player.hp==hp and B.neutral(elite),"neutral elite never attacks on approach")
	check(model._nearest_enemy(1).get("id","")!=elite.id,"quick attacks exclude neutral challenges")
	# Neutral elite only becomes aggressive after damage; retreat restores the encounter.
	model._damage_enemy(elite,5,"damage")
	check(not B.neutral(elite),"deliberate damage initiates challenge")
	player.x=C.MAPS[loc].start.x;player.y=C.MAPS[loc].start.y
	if model._distance(B.point(player),B.point(elite))<=12:
		player.x=0;player.y=0
	model._update_enemy(elite,0.1)
	check(elite.hp==elite.maxHp and B.neutral(elite),"retreat resets encounter")
	player.x=C.MAPS[loc].start.x;player.y=C.MAPS[loc].start.y
	# All nine tier encounters offer rewards but never change the campaign.
	for family in B.FAMILIES:
		var host: String=B.FAMILIES[family].host
		model._destination(host,C.MAPS[host].start)
		var quest: Dictionary=model.state.quest.duplicate(true)
		var e: Dictionary=model._find_id(model.state.enemies,"biome-"+host+"-elite")
		model._damage_enemy(e,e.hp,"damage")
		var loot: Dictionary=model.state.loot.back()
		check(loot.items.get(e.trophy,0)==1 and model.state.player.exploration.flags.get("defeat:"+e.id,false),"first elite trophy and mark")
		check(model.state.quest.stage==quest.stage and model.state.quest.huntHistory==quest.huntHistory and model.state.quest.expeditions==quest.expeditions,"optional victory cannot advance or gate campaign")
		var weapon:=false
		for item in loot.items:
			if C.ITEMS[item].get("slot","")=="weapon":
				weapon=true
				check(loot.rolls[item]==3,"elite equipment quality")
		check(weapon,"elite always drops weapon")
		e.alive=true;e.hp=e.maxHp
		model._damage_enemy(e,e.hp,"damage")
		check(not model.state.loot.back().items.has(e.trophy),"unique trophy cannot be farmed")
	check(model.restore(JSON.stringify(model.save())),"v13 round trip with elite victories")
	# Verify the new scrollable panel actually builds in game.
	var main=Main.new()
	main.save_path="user://brumavale-biomes-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	main._start_game({"name":"Crônicas","classId":"guardian"})
	main._process(0.0)
	main.ui.size=Vector2(360,640)
	main.ui._layout()
	main.ui.toggle_panel("chronicles")
	check(main.ui._active_panel=="chronicles" and main.ui._panel_body.get_child_count()>20,"chronicles render on phone")
	main.queue_free()
	await process_frame
	print("BIOME TESTS: ", "OK" if failures==0 else str(failures)+" failures")
	quit(0 if failures==0 else 1)
