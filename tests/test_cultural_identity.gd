extends SceneTree
const C=preload("res://game/content.gd")
const M=preload("res://game/model.gd")
const W=preload("res://game/world_view.gd")
const A=preload("res://game/ancestry_rules.gd")
const I=preload("res://game/city_identity.gd")
const T=preload("res://game/quest_tracker.gd")
const MAIN=preload("res://game/main.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:failures+=1;push_error(msg)
func _initialize():call_deferred("_run")
func touch(m,entity:Dictionary)->bool:
	m.dismiss_notice()
	if not m.interact(Vector2i(entity.x,entity.y)):return false
	for i in 3000:
		if m.state.notice!=null:return true
		m.tick(.12)
	return false
func _run():
	var world:=W.new()
	root.add_child(world)
	var m:=M.new()
	m.terrain_override=world.is_walkable
	var counts:Dictionary={}
	var geometries:Dictionary={}
	var powers:Dictionary={}
	var quests:=0
	var sites:=0
	var total:=0
	var inhabitants:=0
	var i:=0
	for race in C.LORE.RACES:
		var cls:String=["guardian","scout","mystic"][i%3]
		i+=1
		m.start({"name":"Viajor","classId":cls,"race":race})
		var map:Dictionary=C.MAPS[m.state.mapId]
		counts[map.npcs.size()]=true
		geometries[str(map.width)+"x"+str(map.height)]=true
		inhabitants+=map.npcs.size()
		check(map.city_quests.size() in [2,3,4] and map.local_sites.size()>=6,"cultural city "+map.id)
		sites+=map.local_sites.size()
		for q in map.city_quests:
			quests+=1
			var npc:Dictionary=m._find_id(map.npcs,q.npc)
			check(touch(m,npc) and m.state.notice.kind=="localquest","real walk to local quest "+q.id)
			if m.state.notice==null or m.state.notice.kind!="localquest":continue
			check(m.dialogue_choice("accept"),"accept "+q.id)
			check(m.track_quest("city:"+q.id),"track "+q.id)
			for step in q.steps:
				var entity:Dictionary=m._find_id(map.npcs if step.kind=="talk" else map.features,step.id)
				check(T.current(m.state).point==T.point(entity),"tracker points to local objective "+step.id)
				check(touch(m,entity),"walk to local target "+step.id)
				if step.kind=="puzzle":
					check(not m.dialogue_choice("answer:"+str((int(step.correct)+1)%3)),"puzzle rejects wrong answer")
					check(touch(m,entity) and m.dialogue_choice("answer:"+str(step.correct)),"solve local puzzle")
			check(touch(m,npc) and m.state.notice.kind=="localquest","return to local giver")
			if m.state.notice==null or m.state.notice.kind!="localquest":continue
			var gold:int=m.state.player.gold
			check(m.dialogue_choice("finish") and m.state.player.gold==gold+q.gold,"claim once "+q.id)
			check(not m.dialogue_choice("finish"),"no duplicate reward")
			check(m.state.player.cityQuests[q.id].stage=="complete","persisted quest "+q.id)
			m.dismiss_notice()
		check(m.state.player.localReputation[map.id]==3*map.city_quests.size(),"reputation from local quests "+race)
		check(m.restore(JSON.stringify(m.save())),"save local quests "+race)
		# Every cosmetic variant changes the actual raster, without changing stats.
		var avatar:Dictionary=m.state.player.avatar.duplicate()
		var hashes:Dictionary={}
		for j in 3:
			avatar.heritage=str(j)
			var tex:=world.avatar_texture(avatar)
			hashes[tex.get_image().get_data().hex_encode().sha256_text()]=true
			check(tex.get_size()==Vector2(48,56),"pixel frame")
		check(hashes.size()==3,"three racial cosmetic variants "+race)
		m.start({"name":"Viajor","classId":cls,"race":race,"heritage":"2"})
		var power:=A.power(race)
		powers[power.id]=true
		var p:Dictionary=m.state.player
		p.hp=maxi(1,p.maxHp/2)
		if power.has("manaGain"):p.mana=0
		if power.get("cleanse",false):m._set_status(p,"venom",5.0,1)
		if not power.has("heal") and not power.has("manaGain") and not power.has("guard") and not power.has("evade"):
			m._destination("cave",C.MAPS.cave.start)
			var foe:Dictionary=m.state.enemies[0]
			for d in M.DIRECTIONS:
				var point:Vector2i=Vector2i(foe.x,foe.y)+d
				if m._walkable(point) and not m._occupied(point):
					p.x=point.x;p.y=point.y;break
			m.state.targetId=foe.id
			var hp:int=foe.hp
			check(m.cast_class_skill(power.id) and foe.hp<hp,"racial attack "+race)
			if power.has("leech"):check(p.hp>p.maxHp/2,"life drain")
		else:
			check(m.cast_class_skill(power.id),"racial support "+race)
			if power.has("heal"):check(p.hp>p.maxHp/2,"racial healing")
			if power.has("manaGain"):check(p.mana>0,"astral mana")
			if power.has("guard"):check(m.state.cooldowns.guard>0,"stone guard")
			if power.has("evade"):check(m.state.cooldowns.evade>0,"shadow evade")
			if power.get("cleanse",false):check(not p.afflictions.has("venom"),"purification")
		check(not m.cast_class_skill(power.id),"racial cooldown "+race)
		check(not m.cast_class_skill("racial_"+("human" if race!="human" else "dragonkin")),"foreign power forbidden")
		total+=1
	check(counts.size()>=6 and geometries.size()==12 and powers.size()==12 and total==12,"varied cities and racial abilities")
	m.start({"name":"Legado","classId":"guardian","race":"forgekin"})
	var old:Dictionary=m.save()
	old.erase("cityLayoutRevision")
	old.player.x=30;old.player.y=21
	old.player.gold=999
	check(m.restore(old) and m.state.mapId=="khazren" and m.state.player.gold==999 and m._walkable(m._point(m.state.player)),"old city position migration")
	var main:=MAIN.new()
	main.save_path="user://brumavale-cultural-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	main.ui._show_creator()
	main.ui._select_race("dragonkin")
	check(main.ui._heritage_option.item_count==3 and main.ui._skin_option.item_count==A.look("dragonkin")[1].size() and main.ui._race_description.text.contains("Sopro de brasa"),"racial creator controls")
	main.ui._select_class("mystic")
	check(main.ui._class_description.text.contains("Chama dracônica"),"new racial class skills shown in creator")
	main._start_game(main.ui._avatar)
	main.ui.size=Vector2(360,640)
	main.ui._layout()
	await process_frame
	main._process(0.0)
	await process_frame
	check(main.ui._hotbar.racial.visible and main.ui._hotbar.racial.tooltip_text.contains("Sopro de brasa") and main.ui._extra_combat.position.x+main.ui._extra_combat.size.x<=361,"seven skills fit mobile")
	DirAccess.remove_absolute(main.save_path)
	main.queue_free();world.queue_free()
	print("CULTURAL IDENTITY: ",quests," quests, ",sites," landmarks, ",inhabitants," city NPCs, ",counts.size()," population counts, ",geometries.size()," geometry sizes")
	print("BRUMAVALE CULTURAL IDENTITY: ","OK" if failures==0 else "FAILED")
	quit(failures)
