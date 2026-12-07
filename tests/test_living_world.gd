extends SceneTree
const C=preload("res://game/content.gd")
const Model=preload("res://game/model.gd")
const Main=preload("res://game/main.gd")
const World=preload("res://game/world_view.gd")
const Living=preload("res://game/living_world.gd")
const Lore=preload("res://game/living_rules.gd")
const Rules=preload("res://game/combat_rules.gd")
var failures:=0

func check(ok: bool,msg: String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize()->void:
	call_deferred("_run")

func go(model,id:String)->void:
	model.dismiss_notice()
	model._destination(id,C.MAPS[id].start)
	model.dismiss_notice()

func touch(model,entity:Dictionary)->bool:
	model.dismiss_notice()
	for d in Model.DIRECTIONS:
		var p:Vector2i=Vector2i(entity.x,entity.y)+d
		if model._walkable(p) and not model._occupied(p):
			model.state.player.x=p.x
			model.state.player.y=p.y
			return model.interact(Vector2i(entity.x,entity.y))
	return false

func _run()->void:
	seed(1818)
	var world:=World.new()
	root.add_child(world)
	await process_frame
	var model:=Model.new()
	model.terrain_override=world.is_walkable
	model.start({"name":"Errante","classId":"guardian"})
	model.set_auto_loot(false)
	var p:Dictionary=model.state.player
	var defense:int=p.defense
	var old:=model.save()
	old.version=8
	for k in ["raceChosen","sideQuests","localReputation","affixes","rareDefeats"]: old.player.erase(k)
	old.player.avatar.erase("race")
	check(model.restore(JSON.stringify(old)),"real v8 migration")
	p=model.state.player
	check(p.avatar.race=="human" and not p.raceChosen and p.defense==defense,"legacy attributes")
	go(model,"cave")
	check(not model.choose_ancestry("forgekin"),"cannot pick ancestry in hostile area")
	go(model,"village")
	check(model.choose_ancestry("forgekin") and p.defense==defense+2 and not model.choose_ancestry("human"),"one-time ancestry without reset")
	check(is_equal_approx(Rules.resistance(p,"fire",C.ITEMS),0.15),"race resistance")
	var sprites:Dictionary={}
	for id in Living.RACES:
		var avatar:Dictionary=p.avatar.duplicate()
		avatar.race=id
		var tex:Texture2D=world.avatar_texture(avatar)
		var hash:String=tex.get_image().get_data().hex_encode().sha256_text()
		check(not sprites.has(hash),"race art unique "+id)
		sprites[hash]=true
		avatar=avatar.duplicate()
		avatar.race=id
		var probe:Dictionary={"avatar":avatar,"equipment":{},"affixes":{},"bonusResists":{}}
		for el in Living.RACES[id].resists:
			check(is_equal_approx(Rules.resistance(probe,el,C.ITEMS),float(Living.RACES[id].resists[el])),"racial elemental profile "+id+" "+el)
	check(sprites.size()==12,"twelve ancestries")
	while p.level<65: model._award_xp(p.nextXp-p.xp)
	var base:=model.save()
	var visited:int=0
	for option in ["aid","action"]:
		check(model.restore(base),"new branch test")
		p=model.state.player
		for id in Living.QUESTS:
			var q:Dictionary=Living.QUESTS[id]
			go(model,q.map)
			var npc:Dictionary=model._find_id(C.MAPS[q.map].npcs,id)
			if npc.is_empty() or not touch(model,npc):
				check(false,"reachable quest NPC "+id)
				continue
			check(model.state.notice.kind=="story","quest offer "+id)
			check(not model.dialogue_choice("finish"),"no early finish")
			if not model.dialogue_choice(option):
				check(false,"accept "+id)
				continue
			var progress:Dictionary=p.sideQuests[id]
			check(progress.stage=="active" and progress.branch==option,"branch persisted")
			check(not model.dialogue_choice("aid"),"cannot reroll")
			if option=="aid":
				var roll:Dictionary=progress.roll
				check(roll.die>=1 and roll.die<=20 and roll.success==(roll.die+roll.bonus>=q.dc),"real d20")
			var branch:Dictionary=q[option]
			var task:Dictionary=branch.task
			model.dismiss_notice()
			if task.kind=="deliver":
				model._add_item(task.item,int(task.count))
			elif task.kind=="survey":
				go(model,task.map)
				var marker:Dictionary=model._find_id(C.MAPS[task.map].features,task.marker)
				check(touch(model,marker),"actual marker "+id)
			else:
				go(model,task.map)
				for enemy in model.state.enemies:
					if progress.kills>=task.count: break
					if enemy.alive and enemy.type==task.species:
						model._damage_enemy(enemy,int(enemy.hp)+100000,"damage")
				check(int(progress.kills)==int(task.count),"actual kills "+id)
			go(model,q.map)
			check(touch(model,npc),"return NPC "+id)
			var gold:int=p.gold
			var items:int=int(p.inventory.get(branch.reward,0))
			var delivered:int=int(p.inventory.get(task.get("item",""),0))
			var rep:int=p.localReputation[q.region]
			if not model.dialogue_choice("finish"):
				check(false,"finish "+id+" "+option)
				continue
			check(progress.stage=="complete" and p.gold==gold+branch.gold and int(p.inventory.get(branch.reward,0))==items+2-(int(task.count) if task.kind=="deliver" and task.item==branch.reward else 0),"reward "+id)
			if task.kind=="deliver": check(int(p.inventory.get(task.item,0))==delivered-task.count+(2 if task.item==branch.reward else 0),"delivery consumed once "+id)
			check(p.localReputation[q.region]==rep+branch.rep+(2 if progress.get("roll",{}).get("success",false) else 0),"regional rep "+id)
			check(not model.dialogue_choice("finish"),"no duplicate reward")
			visited+=1
			print("STORY ",id," ",option," OK")
		var story_snapshot:Dictionary=p.sideQuests.duplicate(true)
		check(model.restore(JSON.stringify(model.save())) and model.state.player.sideQuests==story_snapshot,"choices and rolls survive save")
	check(visited==34,"all 34 paths")
	p=model.state.player
	go(model,"village")
	var merchant:Dictionary=model._find_id(C.MAPS.village.npcs,"merchant")
	check(touch(model,merchant),"village merchant")
	p.gold=100000
	var price:int=Lore.buy_price("merchant","living_ring",C.ITEMS.living_ring,p)
	var money:int=p.gold
	check(model.buy("living_ring") and p.gold==money-price and not model.buy("living_boots"),"exclusive stock and charged price")
	check(model.use_item("living_ring") and p.setCounts.wanderer==1,"one set piece")
	go(model,"harbor")
	check(touch(model,model._find_id(C.MAPS.harbor.npcs,"harbor_merchant")) and model.buy("living_boots"),"port stock")
	check(model.use_item("living_boots") and p.setCounts.wanderer==2,"two pieces")
	go(model,"capital")
	check(touch(model,model._find_id(C.MAPS.capital.npcs,"capital_merchant")) and model.buy("living_helm"),"capital stock")
	check(model.use_item("living_helm") and p.setCounts.wanderer==3 and Rules.resistance(p,"ice",C.ITEMS)>=0.08,"three pieces")
	var pre_attack:int=p.attack
	var loot:Dictionary={"id":"test-affix","x":p.x,"y":p.y,"items":{"living_ring":1},"gold":0,"affixes":{"living_ring":[{"key":"strong","rank":3},{"key":"keen","rank":2}]},"rolls":{}}
	model.state.loot.append(loot)
	model._pickup(loot)
	check(p.attack==pre_attack+6 and is_equal_approx(p.critBonus,0.025),"affix applied on pickup")
	check(Lore.normalize_affixes([{"key":"strong","rank":4},{"key":"keen","rank":2},{"key":"keen","rank":3} ],C.ITEMS.living_ring).size()==1,"sanitization and duplicate affix")
	go(model,"cave")
	var key:String="frontier-cave-mob-5-1"
	var foe:Dictionary=model._find_id(model.state.enemies,key)
	for i in 100:
		foe.alive=false
		foe.hp=0
		foe.respawn=0.01
		model._update_enemy(foe,0.12)
		if foe.get("rare",false) and foe.alive: break
	check(foe.alive and foe.get("rare",false),"rare respawn")
	model._damage_enemy(foe,100000,"damage")
	check(p.rareDefeats.get(key,0)==1 and model.state.loot.back().rareCorpse,"actual rare defeat")
	check(not model.state.loot.back().affixes.is_empty(),"rare drops enchanted equipment")
	for affixes in model.state.loot.back().affixes.values():
		check(affixes.size()==2,"two rare affixes")
	check(not p.inventory.has("shovel") or int(p.inventory.shovel)>=1,"valid tool stack")
	# Each secret can be solved only in range, requires a reusable shovel and pays once.
	for id in Living.SECRETS:
		go(model,id)
		var secret:Dictionary=Living.SECRETS[id]
		if id=="village":
			p.inventory.erase("shovel")
			touch(model,secret)
			check(model.state.notice==null and not p.exploration.flags.get(secret.id,false),"shovel requirement")
			model._add_item("shovel",1)
		check(touch(model,secret),"riddle "+id)
		var cash:int=p.gold
		check(not model.dialogue_choice(str((int(secret.correct)+1)%3)) and p.gold==cash,"wrong riddle no reward "+id)
		check(touch(model,secret) and model.dialogue_choice(str(secret.correct)),"solve "+id)
		check(p.gold==cash+secret.gold and p.inventory.shovel==1,"secret rewards and reusable shovel "+id)
		touch(model,secret)
		check(model.state.notice==null and p.gold==cash+secret.gold,"no duplicate secret "+id)
	check(model.restore(JSON.stringify(model.save())),"full save v9 roundtrip")
	var main:=Main.new()
	main.save_path="user://brumavale-living-world-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	check(main.ui._race_buttons.size()==12,"twelve creator options")
	main.ui._select_race("sylvan")
	check(main.ui._avatar.race=="sylvan" and main.ui._race_buttons.sylvan.button_pressed,"creator selection")
	main._start_game(main.ui._avatar)
	check(main.model.state.mapId==C.HOMELANDS.city_for("sylvan"),"creator homeland spawn")
	main.ui.toggle_panel("identity")
	main._process(0.0)
	check(main.ui._active_panel=="identity","identity accessible")
	main.ui._close_panel()
	go(main.model,"village")
	check(touch(main.model,main.model._find_id(C.MAPS.village.npcs,"story_village")),"story UI")
	main._process(0.01)
	check(main.ui._notice.get("choices",[]).size()==2,"dialog choices visible")
	DirAccess.remove_absolute(main.save_path)
	main.queue_free()
	world.queue_free()
	print("BRUMAVALE LIVING WORLD: ", "OK" if failures==0 else "%d failures" % failures)
	quit(0 if failures==0 else 1)
