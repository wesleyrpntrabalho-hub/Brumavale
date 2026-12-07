extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const Age=preload("res://game/age_rules.gd")
const Cal=preload("res://game/world_calendar.gd")
const Rules=preload("res://game/combat_rules.gd")
const A=preload("res://game/audio.gd")
const T=preload("res://game/quest_tracker.gd")
const AI=preload("res://game/enemy_ai.gd")
const Lore=preload("res://game/living_rules.gd")
var failures:int=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var m:=M.new()
	m.start({"name":"Viajante","race":"human","starterWeapon":"sword"})
	var p:Dictionary=m.state.player
	m._destination("harbor",C.MAPS.harbor.start)
	var gate:Dictionary=m._find_id(C.MAPS.harbor.features,"era-voyage-auroral")
	check(Age.chapter(p)==0 and not m._activate_feature(gate),"new voyage locked at low level")
	check(T.route("harbor","auroral_reach",p).is_empty(),"planner respects level gate")
	while p.level<45:m._award_xp(p.nextXp-p.xp)
	check(Age.chapter(p)==1 and not T.route("harbor","auroral_reach",p).is_empty(),"new voyage and planner unlock")
	check(m._activate_feature(gate) and m.state.mapId=="auroral_reach","real voyage")
	var resident:Dictionary=m.state.npcs[0]
	for d in M.DIRECTIONS:
		var q:Vector2i=m._point(resident)+d
		if m._walkable(q) and not m._occupied(q):p.x=q.x;p.y=q.y;break
	m._open_npc(resident)
	check(m.state.notice.kind=="era_social","unique social dialogue")
	var count:int=p.inventory.get("health",0)
	check(count>0 and m.dialogue_choice("aid") and p.inventory.get("health",0)==count-1,"aid consumes an item")
	check(Age.bond(p,m.state.mapId,resident.id).trust==2,"persistent trust")
	m.dismiss_notice()
	m._open_npc(resident)
	check(m.state.notice.kind=="dialog" and not m.dialogue_choice("aid"),"social choice limited per day")
	m.dismiss_notice()
	Cal.advance(p,1440)
	m._open_npc(resident)
	check(m.dialogue_choice("listen") and Age.bond(p,m.state.mapId,resident.id).trust==3,"new day develops bond")
	m.dismiss_notice()
	for spec in C.AGE_WORLD.DATA.slice(0,2):
		m._destination("harbor",C.MAPS.harbor.start)
		gate=m._find_id(C.MAPS.harbor.features,"era-voyage-"+spec.short)
		check(m._activate_feature(gate),"travel to "+spec.short)
		for f in C.MAPS[spec.id].features:
			if f.kind=="survey":check(m._activate_feature(f),"landmark "+f.id);m.dismiss_notice()
		var guardian:Dictionary=m._find_id(m.state.enemies,"era-"+spec.short+"-general")
		m._damage_enemy(guardian,guardian.hp,"damage")
		var relic:Dictionary=m._find_id(C.MAPS[spec.id].features,spec.id+"-relic")
		check(m._activate_feature(relic),"reward "+spec.short)
		m.dismiss_notice()
		check(not m._activate_feature(relic),"one-time reward")
	check(Age.chapter(p)==2,"both continents unlock conclave")
	m._destination("harbor",C.MAPS.harbor.start)
	gate=m._find_id(C.MAPS.harbor.features,"era-voyage-conclave")
	check(m._activate_feature(gate),"conclave voyage")
	var boss:Dictionary=m._find_id(m.state.enemies,"era-conclave-general")
	var table:Dictionary=m._find_id(C.MAPS.conclave.features,"era-ending")
	check(not m._activate_feature(table),"ending locked before boss")
	var hp:int=boss.hp
	m._element_hit(boss,100,"damage","lightning",false)
	check(hp-boss.hp==Rules.adjusted_damage(boss.type,120,"lightning"),"first anchor weakness")
	boss.hp=roundi(boss.maxHp*.45)
	hp=boss.hp
	m._element_hit(boss,100,"damage","light",false)
	check(hp-boss.hp==Rules.adjusted_damage(boss.type,120,"light"),"second anchor weakness")
	boss.hp=roundi(boss.maxHp*.2)
	hp=boss.hp
	m._element_hit(boss,100,"damage","earth",false)
	check(hp-boss.hp==Rules.adjusted_damage(boss.type,120,"earth"),"third anchor weakness")
	check(AI.boss_pattern(boss.type,"general",1)!=AI.boss_pattern(boss.type,"general",3),"phase patterns")
	m._damage_enemy(boss,boss.hp,"damage")
	check(Age.chapter(p)==3,"boss unlocks finale")
	for d in M.DIRECTIONS:
		var q:Vector2i=m._point(table)+d
		if m._walkable(q) and not m._occupied(q):p.x=q.x;p.y=q.y;break
	var baseline:Dictionary=m.save()
	for choice in Age.ENDINGS:
		check(m.restore(JSON.stringify(baseline)),"restore pre-finale")
		p=m.state.player
		var gold:int=p.gold
		check(m._activate_feature(table) and m.dialogue_choice(choice),"branch "+choice)
		check(p.era.ending==choice and p.gold==gold+500 and Age.chapter(p)==4,"unique ending and reward")
		check(not m.dialogue_choice(choice),"no replay")
		check(m.restore(JSON.stringify(m.save())) and m.state.player.era.ending==choice,"persist ending")
	var old:Dictionary=baseline.duplicate(true)
	old.player.erase("era")
	old.mapId="harbor";old.player.x=C.MAPS.harbor.start.x;old.player.y=C.MAPS.harbor.start.y
	for spec in C.AGE_WORLD.DATA:old.worlds.erase(spec.id)
	check(m.restore(JSON.stringify(old)) and m.state.player.era.ending=="" and m.save().worlds.has("conclave"),"old saves acquire maps and default era")
	var audio:=A.new()
	root.add_child(audio)
	audio.muted=false
	await process_frame
	var first:AudioStreamWAV=audio._region_music("ice")
	var second:AudioStreamWAV=audio._region_music("desert")
	check(first.data!=second.data and first.loop_mode==AudioStreamWAV.LOOP_FORWARD,"unique looped regional music")
	check(audio._weather_sound("rain").data!=audio._weather_sound("clear").data,"weather ambience")
	check(audio._sounds.sword.data!=audio._sounds.axe.data and audio._sounds.stone.data!=audio._sounds.grass.data,"weapon and terrain sounds")
	audio.queue_free()
	print("ERA TESTS: ","OK" if failures==0 else failures)
	quit(failures)
