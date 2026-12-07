extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const L=preload("res://game/lineage_rules.gd")
const E=preload("res://game/lineage_advancement.gd")
var failures:=0
func check(ok:bool,label:String)->void:
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:
	call_deferred("_run")
func advance(m,level:int)->void:
	while m.state.player.level<level:m._award_xp(m.state.player.nextXp-m.state.player.xp)
func cooldown_reset(m)->void:
	for key in m.state.cooldowns:m.state.cooldowns[key]=0.0
	m.state.classCooldowns={}
func combat_setup(m)->Dictionary:
	m._destination("cave",C.MAPS.cave.start)
	m.terrain_override=func(_map,_x,_y):return true
	m.state.player.x=10;m.state.player.y=10
	var foe:Dictionary=m.state.enemies[0].duplicate(true)
	foe.x=11;foe.y=10;foe.rank="pawn";foe.elite=false;foe.rare=false
	foe.alive=true;foe.hp=foe.maxHp
	m.state.enemies=[foe]
	m.state.targetId=foe.id
	cooldown_reset(m)
	return foe
func _run()->void:
	var m:=M.new()
	m.start({"name":"Aprendiz","race":"human","starterWeapon":"sword"})
	var p:Dictionary=m.state.player
	check(E.practice(p)==0 and E.rank(p)==0 and E.selected(p)=="","fresh character has no path")
	p.hp-=20
	check(m.cast_class_skill("racial_human") and E.practice(p)==0,"city healing never trains")
	var foe:Dictionary=combat_setup(m)
	p.mana=p.maxMana
	check(m.cast_class_skill("lineage_human_spark") and E.practice(p)==1,"real damaging cast trains")
	check(not m.cast_class_skill("lineage_human_spark") and E.practice(p)==1,"rejected cast never trains")
	cooldown_reset(m)
	m.state.enemies=[];m.state.targetId=null;p.hp-=20
	check(m.cast_class_skill("racial_human") and E.practice(p)==1,"support without encounter never trains")
	foe=combat_setup(m)
	p.hp-=20;p.mana=p.maxMana
	check(m.cast_class_skill("racial_human") and E.practice(p)==2,"effective healing during encounter trains")
	p.lineageMastery.practice=80
	advance(m,19)
	check(E.rank(p)==0,"practice cannot skip level gate")
	advance(m,20)
	check(E.rank(p)==1 and not m.select_lineage("tempest"),"cannot select in wilderness")
	var home:String=C.HOMELANDS.city_for("human")
	m._destination(home,C.MAPS[home].start);cooldown_reset(m)
	check(m.select_lineage("tempest"),"choose at homeland")
	check(not m.select_lineage("gravity"),"foreign path not permitted")
	var improved:Dictionary=E.ability(p,"lineage_human_spark")
	check(improved.factor>L.SPELLS.human[0].factor and E.ability(p,"lineage_human_ice").factor==L.SPELLS.human[2].factor,"only chosen spells boosted")
	check(E.signature(p).is_empty() and not m.cast_class_skill("ascendance_human_tempest"),"supreme locked until degree II")
	advance(m,30)
	check(E.rank(p)==2 and E.signature(p).id=="ascendance_human_tempest","unlocks supreme after requirements")
	m.state.classCooldowns["ascendance_human_tempest"]=5.0
	check(not m.select_lineage("warden"),"cannot switch during cooldown")
	cooldown_reset(m)
	check(m.select_lineage("warden") and E.practice(p)==80 and E.signature(p).id=="ascendance_human_warden","switch retains practice")
	check(E.ability(p,"ascendance_human_tempest").is_empty(),"other path power disabled")
	p.lineageMastery.practice=160
	advance(m,40)
	check(E.rank(p)==3 and E.signature(p).factor>E.PATHS.human.warden.signature.factor,"degree III amplifies supreme")
	check(m.restore(JSON.stringify(m.save())) and E.selected(m.state.player)=="warden" and E.rank(m.state.player)==3,"path survives JSON round trip")
	var old:Dictionary=m.save().duplicate(true)
	old.player.erase("lineageMastery")
	check(m.restore(old) and E.practice(m.state.player)==0 and E.selected(m.state.player)=="","old save migrates safely")
	var malformed:Dictionary=m.save().duplicate(true)
	malformed.player.lineageMastery={"race":"demon","practice":9999999,"path":"dominion"}
	check(m.restore(malformed) and E.practice(m.state.player)==0,"foreign save data discarded")
	var ids:Dictionary={}
	for race in E.PATHS:
		var n:=M.new()
		n.start({"name":"Ancestral","race":race,"starterWeapon":"bow"})
		var hero:Dictionary=n.state.player
		advance(n,40)
		hero.lineageMastery.practice=160
		var region:String=C.HOMELANDS.city_for(race)
		check(E.options(race).size()==2,"two paths "+race)
		for path_id in E.options(race):
			n._destination(region,C.MAPS[region].start);cooldown_reset(n)
			check(n.select_lineage(path_id),"valid home path "+race+"/"+path_id)
			var path:Dictionary=E.active(hero)
			var signature:Dictionary=E.signature(hero)
			check(not signature.is_empty() and not ids.has(signature.id),"unique supreme "+race+"/"+path_id)
			ids[signature.id]=true
			for suffix in path.boost:
				var id:String="racial_"+race if suffix=="innate" else "lineage_"+race+"_"+suffix
				check(not L.ability(race,id).is_empty() and E.ability(hero,id).get("evolved",false),"boosted valid lineage "+id)
			var enemy:Dictionary=combat_setup(n)
			hero.hp=hero.maxHp-100;hero.mana=hero.maxMana
			if signature.has("possess"):
				enemy.rank="boss"
				var mana:int=hero.mana
				check(not n.cast_class_skill(signature.id) and hero.mana==mana,"advanced possession boss immune")
				enemy.rank="pawn"
			check(n.cast_class_skill(signature.id),"cast supreme "+signature.id)
			if signature.has("summon"):check(n.state.summons.has("host") and n.state.summons.host.left>=20,"advanced actual summon")
			if signature.has("possess"):check(n.state.possessions.has(enemy.id) and n.state.possessions[enemy.id].left>=9,"advanced actual possession")
			if signature.has("heal"):check(hero.hp>hero.maxHp-100,"actual supreme healing")
			check(not n.cast_class_skill(signature.id),"supreme cooldown "+signature.id)
	check(ids.size()==24,"24 supreme abilities")
	if failures==0:print("BRUMAVALE LINEAGE ADVANCEMENT TESTS: OK")
	quit(1 if failures else 0)
