extends SceneTree
const Model = preload("res://game/model.gd")
const C = preload("res://game/content.gd")
const Rules = preload("res://game/combat_rules.gd")
const World = preload("res://game/world_view.gd")
var failures := 0

func check(ok: bool, msg: String) -> void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize() -> void:
	call_deferred("_run")

func place(model, id: String, min_dist: int, max_dist: int) -> Dictionary:
	for enemy in model.state.enemies:
		if enemy.type!=id or not enemy.alive: continue
		var origin:=Vector2i(enemy.x,enemy.y)
		for dx in range(-max_dist,max_dist+1):
			for dy in range(-max_dist,max_dist+1):
				var pos:=origin+Vector2i(dx,dy)
				if absi(dx)+absi(dy)<min_dist or absi(dx)+absi(dy)>max_dist: continue
				if model._walkable(pos) and not model._occupied(pos) and model._within_range(origin,pos,max_dist):
					model.state.player.x=pos.x
					model.state.player.y=pos.y
					model.state.targetId=enemy.id
					return enemy
	return {}

func _run() -> void:
	seed(1616)
	var seen: Dictionary={}
	for group in Rules.GROUPS:
		for id in Rules.GROUPS[group]:
			check(C.ENEMY_TYPES.has(id) and not seen.has(id),"unique affinity "+id)
			seen[id]=true
			for element in Rules.ELEMENTS:
				var multiplier: float=Rules.multiplier(id,element)
				check(multiplier>=0.55 and multiplier<=1.40,"bounded affinity "+id)
	check(seen.size()==C.ENEMY_TYPES.size(),"every species mapped")
	check(Rules.adjusted_damage("frost_wolf",100,"fire")==140 and Rules.adjusted_damage("frost_wolf",100,"ice")==55,"frost vulnerability")
	check(Rules.adjusted_damage("shade",100,"light")==140 and Rules.adjusted_damage("shade",100,"shadow")==60,"undead vulnerability")
	check(Rules.adjusted_damage("leviathan",100,"lightning")==140,"water weakness")
	for id in ["rune_fire","rune_ice","rune_lightning","rune_shadow","rune_light","rune_poison","rune_ward","antidote"]:
		check(id in C.SHOP_ITEMS and C.RECIPES.has(id),"shop and recipe "+id)
	var world:=World.new()
	root.add_child(world)
	await process_frame
	var model:=Model.new()
	model.terrain_override=world.is_walkable
	model.start({"name":"Elemental","classId":"guardian"})
	var p: Dictionary=model.state.player
	check(not p.inventory.has("rune_fire"),"no free rune at level one")
	model._add_item("rune_fire",1)
	check(not model.cast_rune("rune_fire") and p.inventory.rune_fire==1,"level gate does not consume")
	while p.level<10: model._award_xp(p.nextXp-p.xp)
	check(p.runeStarterClaimed and p.inventory.rune_fire==3 and p.inventory.rune_ice==2 and p.inventory.antidote==1,"once-only level three kit")
	model._grant_rune_starter()
	check(p.inventory.rune_fire==3,"no duplicate kit")
	p.mana=p.maxMana
	check(not model.cast_rune("rune_fire") and p.inventory.rune_fire==3,"no valid target does not consume")
	var old:=model.save()
	old.version=6
	for key in ["afflictions","wardTime","selectedRune","runeStarterClaimed"]: old.player.erase(key)
	old.player.inventory.erase("rune_fire")
	old.player.inventory.erase("rune_ice")
	old.player.inventory.erase("antidote")
	check(model.restore(JSON.stringify(old)),"v6 migrated")
	p=model.state.player
	check(p.level==10 and p.inventory.rune_fire==2 and p.inventory.rune_ice==2 and model.save().version==14,"migrated level and starter contents")
	model._destination("frosthold",C.MAPS.frosthold.start)
	var foe:=place(model,"frost_wolf",1,2)
	check(not foe.is_empty(),"frost target accessible")
	if foe.is_empty():
		quit(1)
		return
	var before_hp:int=foe.hp
	model._element_hit(foe,10,"damage","fire",true)
	check(foe.hp==before_hp-14 and foe.afflictions.has("burn"),"real damage and fire status")
	var mastery:int=p.masteryPractice.sword
	before_hp=foe.hp
	for i in 30: model._tick_enemy_afflictions(foe,0.1)
	check(foe.hp==before_hp-9 and not foe.afflictions.has("burn"),"three periodic damage ticks")
	check(p.masteryPractice.sword==mastery,"periodic damage no weapon practice")
	foe.hp=foe.maxHp
	p.mana=p.maxMana
	var mana:int=p.mana
	var arcane:int=p.passivePractice.arcane
	check(model.select_rune("rune_fire") and model.cast_rune(),"selected rune cast")
	check(p.inventory.rune_fire==1 and p.mana==mana-C.ITEMS.rune_fire.mana_cost and model.state.cooldowns.rune==5.5,"rune cost and shared cooldown")
	check(foe.hp<foe.maxHp and foe.afflictions.has("burn"),"rune activates damage and burn")
	check(p.passivePractice.arcane==arcane+1 and p.masteryPractice.sword==mastery,"rune trains only arcanism")
	check(not model.cast_rune("rune_ice") and p.inventory.rune_ice==2,"shared cooldown")
	model.state.cooldowns.rune=0.0
	p.mana=0
	check(not model.cast_rune("rune_ice") and p.inventory.rune_ice==2,"mana gate")
	model._set_status(p,"shock",1.8)
	p.mana=p.maxMana
	check(not model.cast_rune("rune_ice") and p.inventory.rune_ice==2,"shock blocks rune")
	p.afflictions.clear()
	p.mana=p.maxMana
	model._add_item("rune_ward",1)
	check(model.cast_rune("rune_ward"),"ward rune without target requirement")
	check(is_equal_approx(Rules.resistance(p,"fire",C.ITEMS),0.30) and p.wardTime==12.0,"ward defense")
	model._set_status(p,"venom",5.0,5)
	model._set_status(p,"burn",4.0,5)
	model._set_status(p,"chill",3.0)
	var slowed:float=model._step_delay()
	var vigor:int=p.passivePractice.vigor
	var shield:int=p.masteryPractice.shield
	p.hp=p.maxHp
	before_hp=p.hp
	model._tick_player_afflictions(1.0)
	check(p.hp<before_hp and p.passivePractice.vigor==vigor and p.masteryPractice.shield==shield,"periodic hp loss without practice")
	check(model.use_item("antidote") and not p.afflictions.has("burn") and not p.afflictions.has("venom") and p.afflictions.has("chill"),"antidote selectively cleanses")
	check(model.state.cooldowns.antidote==8.0 and model.state.cooldowns.healthPotion==0.0,"independent antidote cooldown")
	p.afflictions.erase("chill")
	check(is_equal_approx(slowed,model._step_delay()*1.5),"chill slows walking")
	model._set_status(p,"venom",5.0,3)
	var saved:=JSON.stringify(model.save())
	check(model.restore(saved),"v8 JSON round trip")
	p=model.state.player
	check(p.afflictions.has("venom") and p.wardTime==11.0 and p.selectedRune=="rune_fire" and not p.inventory.has("rune_ward"),"persistent combat state")
	check(p.runeStarterClaimed and p.inventory.rune_fire==1,"no starter regeneration")
	p.afflictions.clear()
	p.wardTime=0.0
	model._destination("valdren_library",C.MAPS.valdren_library.start)
	var shooter:=place(model,"archive_wisp",2,3)
	check(not shooter.is_empty(),"ranged target accessible")
	if not shooter.is_empty():
		shooter.attackWait=0.0
		shooter.specialWait=100.0
		model._update_enemy(shooter,0.1)
		check(shooter.shotTimer>0,"ranged telegraph")
		before_hp=p.hp
		var marked:=Vector2i(p.x,p.y)
		for delta in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var safe:Vector2i=marked+delta
			if model._walkable(safe) and not model._occupied(safe):
				p.x=safe.x
				p.y=safe.y
				break
		check(Vector2i(p.x,p.y)!=marked,"escape tile")
		for i in 9: model._update_enemy(shooter,0.1)
		check(p.hp==before_hp and shooter.shotTimer==0.0,"evade by stepping off warning")
		p.x=marked.x
		p.y=marked.y
		shooter.attackWait=0.0
		model._update_enemy(shooter,0.1)
		for i in 9: model._update_enemy(shooter,0.1)
		check(p.hp<before_hp,"staying inside warning takes damage")
	model._set_status(p,"burn",4.0,5)
	p.wardTime=10.0
	model._lose_fight()
	check(p.afflictions.is_empty() and p.wardTime==0.0,"death clears combat states")
	world.queue_free()
	if failures==0: print("BRUMAVALE ELEMENTAL COMBAT: OK")
	quit(1 if failures else 0)
