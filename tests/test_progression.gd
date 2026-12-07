extends SceneTree
const Model=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const World=preload("res://game/world_view.gd")
var failures:=0

func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize()->void:
	call_deferred("_run")

# Exercise actual combat paths with a durable test opponent. Reset only the
# opponent and cooldown between actions, not any practice/skill counters.
func place_near(model,enemy:Dictionary)->bool:
	for offset in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
		var pos:Vector2i=Vector2i(enemy.x,enemy.y)+offset
		if model._walkable(pos) and not model._occupied(pos):
			model.state.player.x=pos.x
			model.state.player.y=pos.y
			model.state.targetId=enemy.id
			return true
	return false

func fresh_hit(model,enemy:Dictionary)->void:
	enemy.hp=enemy.maxHp
	enemy.alive=true
	model.state.cooldowns.attack=0.0
	model._basic_attack(enemy)

func fresh_cast(model,enemy:Dictionary,branch:String,advanced:bool=false)->bool:
	enemy.hp=enemy.maxHp
	enemy.alive=true
	model.state.targetId=enemy.id
	model.state.player.mana=model.state.player.maxMana
	model.state.cooldowns.advanced=0.0
	model.state.cooldowns.skill=0.0
	return model.cast_advanced(branch) if advanced else model.cast_skill(branch)

func reach_level(model,lvl:int)->void:
	while model.state.player.level<lvl:
		model._award_xp(model.state.player.nextXp-model.state.player.xp)

func _run()->void:
	seed(20261203)
	var world:=World.new()
	root.add_child(world)
	await process_frame
	var model:=Model.new()
	model.terrain_override=world.is_walkable
	model.start({"name":"Maestria","classId":"guardian"})
	model.set_auto_loot(false)
	var p:Dictionary=model.state.player
	check(not p.has("points") and not model.has_method("train") and not model.has_method("upgrade_skill"),"no ability purchase")
	model._destination("volcano",C.MAPS.volcano.start)
	var enemy:Dictionary=model.state.enemies[0]
	check(place_near(model,enemy),"test target accessible")
	var initial_attack:int=p.attack
	for i in Model.mastery_required(0):
		fresh_hit(model,enemy)
	check(p.mastery.sword==1 and p.masteryPractice.sword==0 and p.attack==initial_attack+1+ceili(p.passives.ferocity*0.6),"actual strikes advance sword and damage")
	var previous:int=p.masteryPractice.sword
	model._basic_attack(enemy)
	check(p.masteryPractice.sword==previous,"attack cooldown prevents training")
	model.state.cooldowns.attack=0
	var old_pos:=Vector2i(p.x,p.y)
	p.x=C.MAPS.volcano.start.x
	p.y=C.MAPS.volcano.start.y
	if not model._within_range(Vector2i(p.x,p.y),Vector2i(enemy.x,enemy.y),p.range):
		model._basic_attack(enemy)
		check(p.masteryPractice.sword==previous,"out-of-range attack gives no practice")
	p.x=old_pos.x
	p.y=old_pos.y
	for i in 200:
		if p.mastery.sword>=5: break
		fresh_hit(model,enemy)
	check(p.mastery.sword>=5 and int(p.skills.get("sword",0))==0,"mastery alone does not bypass level gate")
	reach_level(model,10)
	check(p.skills.sword==1 and not p.hotbar.weapon.is_empty(),"technique automatically unlocked")
	check(not p.has("points"),"level does not buy training")
	var basic_before:int=p.techniquePractice.sword
	check(fresh_cast(model,enemy,"basic"),"basic power succeeds")
	check(p.techniquePractice.sword==basic_before,"basic not counted as learned technique")
	for i in Model.technique_required(1):
		check(fresh_cast(model,enemy,"sword"),"successful technique use")
	check(p.skills.sword==2,"technique upgrades through use")
	var rank_before:int=p.techniquePractice.sword
	check(not model.cast_skill("sword") and p.techniquePractice.sword==rank_before,"failed cooldown cast gives no practice")
	model.state.cooldowns.skill=0
	p.mana=0
	check(not model.cast_skill("sword") and p.techniquePractice.sword==rank_before,"no mana no practice")
	for i in Model.technique_required(2):
		check(fresh_cast(model,enemy,"sword"),"successful rank 2 technique")
	check(p.skills.sword==3,"rank 3 from repeated usage")
	for i in 300:
		if p.mastery.sword>=10:break
		fresh_hit(model,enemy)
	check(p.mastery.sword>=10 and p.advancedRanks.sword==0,"advanced level gate")
	reach_level(model,20)
	check(p.advancedRanks.sword==1 and not p.hotbar.advanced.is_empty(),"advanced unlock")
	for i in Model.advanced_required(1):
		check(fresh_cast(model,enemy,"sword",true),"successful advanced cast")
	check(p.advancedRanks.sword==2,"advanced rank through usage")
	var weapons={"bow":"bow","staff":"staff","dagger":"dagger_starter","axe":"axe_starter","spear":"spear_starter","crossbow":"crossbow_starter","greatsword":"greatsword_starter"}
	var sword_practice:int=p.masteryPractice.sword
	for branch in weapons:
		var id:String=weapons[branch]
		model._add_item(id,1)
		check(model.use_item(id),"equip "+branch)
		var before:int=p.masteryPractice[branch]
		fresh_hit(model,enemy)
		check(p.masteryPractice[branch]==before+1,"isolated practice "+branch)
	check(p.masteryPractice.sword==sword_practice,"other weapons don't train sword")
	model._add_item("woodshield",1)
	model.use_item("sword")
	model.use_item("woodshield")
	p.hp=p.maxHp
	model.state.cooldowns.evade=0
	var shield_before:int=p.masteryPractice.shield
	model._hurt(2)
	check(p.masteryPractice.shield==shield_before+1,"shield trains on received attack")
	model.state.cooldowns.evade=1
	model._hurt(2)
	check(p.masteryPractice.shield==shield_before+1,"dodged hit does not train shield")
	model.state.cooldowns.evade=0
	model.use_item("bow")
	model._hurt(2)
	check(p.masteryPractice.shield==shield_before+1,"inactive shield not trained")
	check(p.passives.ferocity>0 and p.passivePractice.precision>0 and p.passivePractice.arcane>0,"passives train from actions")
	# Equipment slots augment old stats, each slot supports swap and removal.
	model.use_item("sword")
	var old_attack:int=p.attack
	var old_def:int=p.defense
	for id in ["helm_1","legs_1","boots_1","ring_1"]:
		model._add_item(id,1)
		check(model.use_item(id),"equip "+id)
	check(p.attack==old_attack+1 and p.defense==old_def+3,"new stats from four independent slots")
	model._add_item("helm_4",1)
	check(not model.use_item("helm_4"),"equipment level restriction")
	check(model.unequip("ring") and p.inventory.has("ring_1") and p.attack==old_attack,"unequip preserves item")
	check(not model.unequip("weapon"),"core weapon remains equipped")
	check(model.use_item("ring_1"),"re-equip")
	# Hunt reporting separates kills, loot actually picked up, and supply costs.
	model._destination("cave",C.MAPS.cave.start)
	check(model.begin_hunt() and not model.begin_hunt(),"hunt starts once")
	var e:Dictionary=model.state.enemies[0]
	var species:String=e.type
	model._damage_enemy(e,e.hp,"damage")
	var loot:Dictionary=model.state.loot.back()
	check(loot.corpseType==species and p.huntReport.kills==1 and p.huntReport.xp>0 and p.huntReport.gold==0,"corpse and earned XP")
	var gold:int=loot.gold
	model._pickup(loot)
	check(p.huntReport.gold==gold and p.huntReport.species[species]==1,"actual loot accounted")
	p.hp=1
	check(model.use_item("health") and p.huntReport.supplies==C.ITEMS.health.buy,"supply costs")
	model._add_item("torch",1)
	check(model.toggle_torch() and p.huntReport.supplies==C.ITEMS.health.buy+C.ITEMS.torch.buy,"torch cost")
	model.tick(0.12)
	check(p.huntReport.seconds>0,"active play duration")
	check(model.end_hunt() and not p.huntReport.active,"stop hunt")
	var stopped:int=p.huntReport.kills
	var other:Dictionary=model.state.enemies[1]
	model._damage_enemy(other,other.hp,"damage")
	check(p.huntReport.kills==stopped,"ended hunt frozen")
	# Data-backed exclusive drop table and deterministic actual rare roll.
	for id in C.HUNT_DROPS:
		var drop:Dictionary=C.HUNT_DROPS[id]
		check(C.ENEMY_TYPES.has(id) and C.ITEMS.has(drop.item) and drop.chance>0 and drop.chance<0.10,"exclusive loot data "+id)
	var sentinel:Dictionary={}
	for mob in model.state.enemies:
		if mob.type=="sentinel":sentinel=mob;break
	check(not sentinel.is_empty(),"sentinel test enemy")
	var got_rare:=false
	if not sentinel.is_empty():
		for i in range(500):
			sentinel.hp=sentinel.maxHp
			sentinel.alive=true
			model._damage_enemy(sentinel,sentinel.hp,"damage")
			var won:Dictionary=model.state.loot.back()
			if won.items.has("sentinel_visor"):
				got_rare=true
				break
			model.state.loot.erase(won)
	check(got_rare,"exclusive loot actually drops")
	var saved:=model.save()
	var restored:=Model.new()
	restored.terrain_override=world.is_walkable
	check(restored.restore(JSON.stringify(saved)),"practice, slots, corpses and hunt save round trip")
	if not restored.state.is_empty():
		var r:Dictionary=restored.state.player
		check(r.masteryPractice==p.masteryPractice and r.techniquePractice==p.techniquePractice and r.advancedPractice==p.advancedPractice,"practice counters persisted")
		check(r.equipment==p.equipment and r.huntReport.kills==stopped,"new gear and report persisted")
		var legacy:Dictionary=saved.duplicate(true)
		legacy.version=4
		legacy.player.points=37
		for field in ["retiredPoints","masteryPractice","techniquePractice","advancedPractice","passivePractice","huntReport"]:legacy.player.erase(field)
		var old:=Model.new()
		old.terrain_override=world.is_walkable
		check(old.restore(JSON.stringify(legacy)),"legacy v4 migration")
		if not old.state.is_empty():
			check(old.state.player.retiredPoints==37 and not old.state.player.has("points"),"unused legacy points archived")
			check(old.state.player.mastery==p.mastery and old.state.player.skills==p.skills and old.state.player.advancedRanks==p.advancedRanks,"existing ranks preserved")
	world.queue_free()
	await process_frame
	print("BRUMAVALE PROGRESSION TESTS: ","OK" if failures==0 else str(failures)+" errors")
	quit(failures)
