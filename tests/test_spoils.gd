extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const B=preload("res://game/biomes.gd")
const L=preload("res://game/loot_rules.gd")
const R=preload("res://game/combat_rules.gd")
const Main=preload("res://game/main.gd")
var failures:=0

func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize()->void:
	call_deferred("_run")

func _kill(m,rank:String)->Dictionary:
	var e:Dictionary=m.state.enemies.filter(func(f):return f.rank==rank)[0]
	e.hp=e.maxHp
	e.alive=true
	m._damage_enemy(e,e.hp,"skill")
	return m.state.loot[-1]

func equip(m,family:String)->String:
	var id:String=L.id_for(family,"elite")
	check(m.use_item(id),"equip "+id)
	return id

func _run()->void:
	seed(1881)
	var m:=M.new()
	m.start({"name":"Relicário","classId":"guardian"})
	m.set_auto_loot(false)
	var p:Dictionary=m.state.player
	var ids:Dictionary={}
	var perks:Dictionary={}
	for family in B.FAMILIES:
		var host:String=B.FAMILIES[family].host
		for rank in ["general","commander","boss","elite"]:
			var id:String=L.id_for(family,rank)
			var item:Dictionary=C.ITEMS[id]
			check(not ids.has(id) and item.kind=="equipment" and item.spoils==family and item.spoils_rank==rank,"catalog "+id)
			ids[id]=true
			check(id not in C.SHOP_ITEMS and not item.has("buy") and not L.source(item).is_empty(),"not shop stock "+id)
			if rank=="elite":
				check(item.unique and item.slot=="accessory" and not item.has("sell") and not perks.has(item.artifact),"unique artifact "+id)
				perks[item.artifact]=true
			else:
				check(L.roll_id(family,rank,true,0.999)==id and L.roll_id(family,rank,false,0.999)=="","first guarantee not repeat "+rank)
				check(L.roll_id(family,rank,false,0.0)==id,"repeat chance "+rank)
		check(L.roll_id(family,"pawn",false,0.019)==L.id_for(family,"general") and L.roll_id(family,"pawn",false,0.0201)=="","rare 2% pawn chance")
		m._destination(host,C.MAPS[host].start)
		for rank in ["general","commander","boss","elite"]:
			var drop:Dictionary=_kill(m,rank)
			var id:String=L.id_for(family,rank)
			check(drop.items.has(id),"actual guaranteed corpse "+id)
			check(L.spoils_rarity(drop,C.ITEMS)==L.rarity(C.ITEMS[id]),"corpse rarity "+id)
			if rank=="elite":
				check(drop.items.has("seal_"+family) and not drop.rolls.has(id) and not drop.affixes.has(id),"trophy and fixed artifact")
				var repeat:Dictionary=_kill(m,"elite")
				check(not repeat.items.has(id),"pending artifact prevents reroll duplicate")
				m._pickup(drop)
				var again:Dictionary=_kill(m,"elite")
				check(not again.items.has(id),"owned artifact prevents duplicates")
				m._add_item(id,2)
				check(p.inventory[id]==1,"unique count")
			else:
				m._pickup(drop)
			check(p.lootDiscoveries.has(id) and p.inventory.has(id),"pickup recorded "+id)
	check(ids.size()==36 and perks.size()==9 and p.lootDiscoveries.size()==36,"all 36 and nine powers")
	# Real equip gate and perk mechanics. High-level save still has valid stats.
	while p.level<70: m._award_xp(p.nextXp-p.xp)
	m._destination("village",C.MAPS.village.start)
	var cave_id:=equip(m,"caverns")
	p.stamina=22
	check(m.dodge() and is_zero_approx(p.stamina),"Nharok dodge spends 22")
	m.state.cooldowns.dodge=0.0
	p.stamina=100
	equip(m,"desert")
	check(m.dodge() and is_equal_approx(m.state.cooldowns.dodge,2.75) and p.stamina==75,"Sahrak cooldown only")
	equip(m,"forest")
	p.hp=1
	m._add_item("health",1)
	m.state.cooldowns.healthPotion=0.0
	check(m.use_item("health") and p.hp==1+roundi(C.ITEMS.health.heal*1.08),"Vyrna boosts health potion")
	equip(m,"coast")
	p.mana=1
	m._add_item("mana",1)
	m.state.cooldowns.manaPotion=0.0
	check(m.use_item("mana") and p.mana==1+roundi(C.ITEMS.mana.mana*1.10),"Malthera boosts mana potion")
	equip(m,"ruins")
	m._add_item("rune_ward",1)
	p.mana=int(C.ITEMS.rune_ward.mana_cost)-2
	m.state.cooldowns.rune=0.0
	check(m.cast_rune("rune_ward") and p.mana==0,"Aurelion rune cost")
	p.wardTime=0.0
	equip(m,"marsh")
	p.hp=p.maxHp
	p.afflictions.clear()
	m._set_status(p,"venom",2.0,50)
	var expected:int=roundi(50*(1.0-R.resistance(p,"poison",C.ITEMS))*0.8)
	m._tick_player_afflictions(1.0)
	check(p.hp==p.maxHp-expected,"marsh periodic poison mitigation")
	equip(m,"volcano")
	p.hp=p.maxHp
	p.afflictions.clear()
	m._set_status(p,"burn",2.0,50)
	expected=roundi(50*(1.0-R.resistance(p,"fire",C.ITEMS))*0.8)
	m._tick_player_afflictions(1.0)
	check(p.hp==p.maxHp-expected,"volcano periodic burn mitigation")
	equip(m,"ice")
	p.hp=p.maxHp
	p.afflictions.clear()
	m.state.cooldowns.evade=0.0
	m.state.cooldowns.guard=0.0
	m._enemy_hit({"type":"frost_wolf","rank":"pawn"},10,true)
	check(is_equal_approx(float(p.afflictions.get("chill",{}).get("left",0)),2.25),"Iskarn shortens enemy chill")
	p.afflictions.clear()
	var prior:float=p.critBonus
	equip(m,"void")
	check(is_equal_approx(p.critBonus,minf(0.15,prior+0.025)) and m._artifact("chill")==0.0,"Nocthar bounded critical, no stacking")
	check(m.unequip("accessory") and m._artifact("crit")==0,"unequip removes perk")
	# Sale/refining cannot remove a unique piece. Ordinary discoveries persist.
	m._destination("village",C.MAPS.village.start)
	m._open_notice("shop","Mercador","Teste")
	var ordinary:String=L.id_for("forest","general")
	check(m.sell(ordinary) and not p.inventory.has(ordinary) and p.lootDiscoveries.has(ordinary),"sold discovery retained")
	check(not m.sell(cave_id) and not m.refine(cave_id),"artifact cannot sell or refine")
	m.dismiss_notice()
	var save:Dictionary=m.save()
	check(m.restore(JSON.stringify(save)) and m.state.player.lootDiscoveries.size()==36 and not m.state.player.inventory.has(ordinary),"v14 roundtrip with discoveries")
	# Legacy defeated elite migration, including one pending corpse, no extra reward.
	m.start({"name":"Antigo","classId":"guardian"})
	p=m.state.player
	var old:Dictionary=m.save()
	old.player.erase("lootDiscoveries")
	old.player.exploration.flags["defeat:biome-root_lake-elite"]=true
	old.player.exploration.flags["defeat:biome-forest-elite"]=true
	var pending:String=L.id_for("forest","elite")
	var spawn:Dictionary=C.MAPS.forest.start
	old.worlds.forest.loot.append({"id":"loot-legacy","x":spawn.x,"y":spawn.y,"items":{pending:1},"gold":0})
	check(m.restore(JSON.stringify(old)),"pre-expansion save")
	p=m.state.player
	check(p.inventory.get(cave_id,0)==1 and not p.inventory.has(pending) and p.lootDiscoveries.has(cave_id),"retroactive recovery respects pending corpse")
	m._destination("forest",spawn)
	m._pickup(m.state.loot[-1])
	check(p.inventory.get(pending,0)==1,"pending artifact remains collectable")
	check(m.restore(JSON.stringify(m.save())) and m.state.player.inventory.get(cave_id)==1,"repeated load no duplicate")
	# UI catalog occupies a safe, paused scrolling panel like journal and atlas.
	root.size=Vector2i(360,640)
	var main:=Main.new()
	main.save_path="user://bruma-spoils-test.json"
	DirAccess.remove_absolute(main.save_path)
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	main._start_game({"name":"Teste","classId":"guardian"})
	main.model._add_item(cave_id,1)
	main.ui.update_state(main.model.state)
	main.ui.toggle_panel("relics")
	var ui=main.ui
	ui.set_anchors_preset(Control.PRESET_TOP_LEFT)
	for dims in [Vector2(360,640),Vector2(640,360),Vector2(1152,720)]:
		ui.size=dims
		ui._layout()
		for frame in range(6): await process_frame
		check(ui._panel.get_rect().end.x<=dims.x+1 and ui._panel.get_rect().end.y<=dims.y+1 and ui._panel_body.size.x<=ui._panel_scroll.size.x+1,"relic catalog fits "+str(dims))
	check(ui.is_planner_open(),"relic catalog pauses world")
	var before:float=main.model.state.time
	main._process(.12)
	check(main.model.state.paused and main.model.state.time==before,"offline pause")
	var cards:int=0
	for card in ui._panel_body.get_children():
		if card.has_meta("item_id"): cards+=1
	check(cards==36,"every relic represented in UI")
	main.queue_free()
	DirAccess.remove_absolute(main.save_path)
	DirAccess.remove_absolute(main.save_path+".bak")
	print("SPOILS TESTS: ","OK" if failures==0 else str(failures)+" failures"," · 36 regional items and nine perks")
	quit(1 if failures else 0)
