extends SceneTree
const C=preload("res://game/content.gd")
const Model=preload("res://game/model.gd")
const D=preload("res://game/mastery_rules.gd")
var failures:=0

func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize()->void:
	call_deferred("_run")

func level_to(model,level:int)->void:
	while model.state.player.level<level:
		model._award_xp(model.state.player.nextXp-model.state.player.xp)

func near(model,enemy:Dictionary)->void:
	for step in Model.DIRECTIONS:
		var spot:=Vector2i(enemy.x,enemy.y)+Vector2i(step)
		if model._walkable(spot) and not model._occupied(spot):
			model.state.player.x=spot.x
			model.state.player.y=spot.y
			model.state.targetId=enemy.id
			return

func strike(model,enemy:Dictionary)->int:
	enemy.hp=enemy.maxHp
	enemy.alive=true
	model.state.cooldowns.attack=0.0
	seed(5432)
	model._basic_attack(enemy)
	return enemy.maxHp-enemy.hp

func cast(model,enemy:Dictionary)->int:
	enemy.hp=enemy.maxHp
	enemy.alive=true
	model.state.cooldowns.skill=0.0
	model.state.player.mana=model.state.player.maxMana
	model.state.targetId=enemy.id
	seed(1519)
	check(model.cast_skill("sword"),"successful named cast")
	return enemy.maxHp-enemy.hp

func _run()->void:
	var model:=Model.new()
	model.start({"name":"Mestre","classId":"guardian"})
	var p:Dictionary=model.state.player
	check(D.NAMES.size()==C.BRANCHES.size() and D.PATHS.size()==2,"all 18 disciplines")
	var old:Dictionary=model.save()
	old.player.erase("disciplines")
	old.player.erase("discipline")
	old.player.mastery.sword=8
	old.player.gold=235
	check(model.restore(JSON.stringify(old)),"v14 before disciplines")
	p=model.state.player
	check(p.gold==235 and p.mastery.sword==8 and p.discipline.is_empty() and D.count(p,"sword","strike")==0,"legacy ranks preserved")
	check(not model.select_discipline("sword","strike"),"locked stance rejected")
	model._destination("cave",C.MAPS.cave.start)
	var enemy:Dictionary=model.state.enemies.filter(func(e):return e.rank=="pawn" and e.type=="mushling")[0]
	near(model,enemy)
	strike(model,enemy)
	check(D.count(p,"sword","strike")==0,"level gate")
	level_to(model,12)
	p.skills.sword=2
	model._update_stats()
	for i in 100: strike(model,enemy)
	check(D.count(p,"sword","strike")==100 and D.rank(p,"sword","strike")==1,"100 actual hits unlock grade I")
	model._basic_attack(enemy)
	check(D.count(p,"sword","strike")==100,"cooldown does not train")
	for i in 20: cast(model,enemy)
	check(D.count(p,"sword","technique")==20 and D.rank(p,"sword","technique")==1,"20 named techniques unlock grade I")
	var before:int=D.count(p,"sword","technique")
	model.state.cooldowns.skill=0
	p.mana=0
	check(not model.cast_skill("sword") and D.count(p,"sword","technique")==before,"failed mana no practice")
	check(not model.select_discipline("sword","strike"),"can't switch near enemy")
	# Grade II uses higher progression gates as well as confirmed action counts.
	level_to(model,25)
	p.mastery.sword=18
	p.skills.sword=4
	model._update_stats()
	for i in 250: strike(model,enemy)
	for i in 40: cast(model,enemy)
	check(D.rank(p,"sword","strike")==2 and D.rank(p,"sword","technique")==2,"grade II")
	var neutral:Dictionary=model.skill_data("sword")
	var basic_damage:int=strike(model,enemy)
	var skill_damage:int=cast(model,enemy)
	model._destination("village",C.MAPS.village.start)
	for key in model.state.cooldowns: model.state.cooldowns[key]=0.0
	check(model.select_discipline("sword","strike") and p.hotbar.weapon.cost>neutral.cost,"active strike style and UI")
	check(not model.select_discipline("bow","strike"),"incompatible discipline")
	model._destination("cave",C.MAPS.cave.start)
	near(model,enemy)
	check(strike(model,enemy)>basic_damage and cast(model,enemy)<skill_damage,"strike tradeoff applied to combat")
	model._destination("village",C.MAPS.village.start)
	for key in model.state.cooldowns: model.state.cooldowns[key]=0.0
	check(model.select_discipline("sword","technique"),"switch in safety")
	check(model.skill_data("sword").delay<neutral.delay and model.skill_data("sword").cost>neutral.cost,"technique cooldown/mana")
	model._destination("cave",C.MAPS.cave.start)
	near(model,enemy)
	check(strike(model,enemy)<basic_damage and cast(model,enemy)>skill_damage,"technique tradeoff applied")
	check(model.restore(JSON.stringify(model.save())),"new save roundtrip")
	p=model.state.player
	check(p.discipline.path=="technique" and D.rank(p,"sword","strike")==2,"stance and mastery persisted")
	model._add_item("bow",1)
	check(model.use_item("bow") and p.discipline.is_empty(),"equipment swap clears incompatible stance")
	check(model.use_item("sword"),"return sword")
	model._add_item("woodshield",1)
	check(p.equipment.get("shield")=="woodshield" or model.use_item("woodshield"),"equip shield")
	p.mastery.shield=5
	p.hp=p.maxHp
	var foe:Dictionary=model.state.enemies[0]
	model.state.cooldowns.evade=1.0
	model._enemy_hit(foe,1)
	check(D.count(p,"shield","strike")==0,"evade no shield discipline")
	model.state.cooldowns.evade=0.0
	model._hurt(1)
	check(D.count(p,"shield","strike")==0,"trap damage not shield discipline")
	model._enemy_hit(foe,1)
	check(D.count(p,"shield","strike")==1,"actual incoming enemy hit trains shield")
	# Every weapon feeds its own counter via the shared hit/cast path.
	for branch in ["bow","staff","dagger","axe","spear","crossbow","greatsword"]:
		var weapon:String=branch if branch in ["bow","staff"] else branch+"_starter"
		model._add_item(weapon,1)
		check(model.use_item(weapon),"equip "+branch)
		p.mastery[branch]=8
		p.skills[branch]=2
		model._update_stats()
		near(model,foe)
		strike(model,foe)
		check(D.count(p,branch,"strike")==1,"independent hit "+branch)
		foe.hp=foe.maxHp
		foe.alive=true
		p.mana=p.maxMana
		model.state.cooldowns.skill=0.0
		check(model.cast_skill(branch) and D.count(p,branch,"technique")==1,"independent technique "+branch)
	# Advanced offensive technique also contributes once.
	p.advancedRanks.greatsword=1
	foe.hp=foe.maxHp
	foe.alive=true
	p.mana=p.maxMana
	model.state.cooldowns.advanced=0.0
	check(model.cast_advanced("greatsword") and D.count(p,"greatsword","technique")==2,"advanced technique contributes once")
	var malformed:Dictionary=model.save()
	malformed.player.disciplines.sword.strike=-300
	malformed.player.discipline={"branch":"nonsense","path":"fake"}
	check(model.restore(JSON.stringify(malformed)) and model.state.player.discipline.is_empty() and D.count(model.state.player,"sword","strike")==0,"normalize malformed fields")
	print("MASTERIES: ",failures," failures")
	quit(1 if failures else 0)
