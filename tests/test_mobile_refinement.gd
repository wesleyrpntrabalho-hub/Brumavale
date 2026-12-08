extends SceneTree
const M=preload("res://game/model.gd")
const Main=preload("res://game/main.gd")
const C=preload("res://game/content.gd")
const E=preload("res://game/lineage_advancement.gd")
const T=preload("res://game/quest_tracker.gd")
const P=preload("res://game/population_identity.gd")
const A=preload("res://game/age_rules.gd")
const W=preload("res://game/world_view.gd")
const Atlas=preload("res://game/map_view.gd")
var failures:int=0
func check(ok:bool,label:String)->void:
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")

func tap(main,point:Vector2)->void:
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	e.position=point
	main._unhandled_input(e)

func _run()->void:
	var model:=M.new()
	for race in C.LORE.RACES:
		model.start({"name":"Cura","race":race,"starterWeapon":"sword"})
		var p:Dictionary=model.state.player
		var spec:Dictionary=E.ability(p,E.HEAL_ID)
		check(spec.level==1 and spec.cost>0,"universal heal "+race)
		p.hp=1
		var mana:int=p.mana
		check(model.cast_class_skill(E.HEAL_ID) and p.hp==1+roundi(p.maxHp*float(spec.heal)) and p.mana==mana-spec.cost,"effective heal "+race)
		mana=p.mana
		check(not model.cast_class_skill(E.HEAL_ID) and p.mana==mana,"no spam "+race)
		model.state.classCooldowns={}
		model.state.cooldowns.skill=0.0
		p.hp=p.maxHp
		check(not model.cast_class_skill(E.HEAL_ID) and p.mana==mana,"full HP does not spend mana")
		p.hp=1;p.mana=0
		check(not model.cast_class_skill(E.HEAL_ID) and p.hp==1,"mana restriction")
		p.mana=p.maxMana
		model._set_status(p,"shock",3.0)
		check(not model.cast_class_skill(E.HEAL_ID),"shock restriction")
	model.start({"name":"Cajado","race":"human","starterWeapon":"staff"})
	var hero:Dictionary=model.state.player
	var base:float=E.universal_heal(hero).heal
	var spark:float=E.ability(hero,"lineage_human_spark").factor
	hero.mastery.staff=30;hero.passives.arcane=8
	model._update_stats()
	var magic_heal:float=E.universal_heal(hero).heal
	check(magic_heal>base and E.ability(hero,"lineage_human_spark").factor>spark,"staff practice amplifies healing and elemental spell")
	for id in C.ITEMS:
		if C.ITEMS[id].get("branch")=="staff" and C.ITEMS[id].get("slot")=="weapon":
			hero.equipment.weapon=id
			check(E.staff_equipped(hero),"all staves, including regional and relics "+id)
	hero.equipment.weapon="sword"
	model._update_stats()
	check(not E.staff_equipped(hero) and E.universal_heal(hero).heal<magic_heal and E.universal_heal(hero).heal>base,"lasting arcanism, staff bonus only with staff")
	hero.equipment.weapon="staff"
	model._update_stats()
	check(model.restore(JSON.stringify(model.save())) and E.universal_heal(model.state.player).heal==magic_heal,"v14 saves preserve healing progression")
	# Direct touch uses the existing playable rectangle and action routing.
	var main:=Main.new()
	main.save_path="user://brumavale-mobile-refinement-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	main._start_game({"name":"Toque","classId":"guardian"})
	var ui=main.ui
	var m=main.model
	var world=main.world
	hero=m.state.player
	ui.update_state(m.state)
	check(ui._hotbar.has("heal") and not ui._hotbar.has("interact") and not ui._hotbar.has("dodge") and not ui._hotbar.has("charge"),"simplified footer")
	check(ui._tabs.has("map") and not ui._tabs.has("skills"),"map tab replaces talent tab")
	hero.hp=1
	ui.update_state(m.state)
	ui._hotbar.heal.pressed.emit()
	check(hero.hp>1,"fixed healing button casts")
	ui.toggle_panel("settings")
	var talent:bool=false
	for btn in ui._panel_body.find_children("*","Button",true,false):
		if btn.text=="Talentos e maestrias":talent=true
	check(talent,"talents inside menu")
	ui._close_panel()
	check(T.guidance(m.state).id=="campaign","suggest opening quest when not pinned")
	ui.toggle_panel("map")
	var first_atlas:bool=false
	for child in ui._panel_body.get_children():
		if child is Atlas and child._world:
			first_atlas=child._entry.id=="campaign"
			break
	check(first_atlas and ui.is_planner_open(),"direct world atlas and suggested quest")
	ui._close_panel()
	var npc:Dictionary=m._find_id(m.state.npcs,"elder")
	# Stand adjacent to quest giver and use real input (no interact button).
	for d in M.DIRECTIONS:
		var q:Vector2i=m._point(npc)+d
		if m._walkable(q) and not m._occupied(q):
			hero.x=q.x;hero.y=q.y;break
	world._movement.clear()
	world.update_world(m,0)
	tap(main,world._overlay.to_global(Vector2(m._point(npc)*W.TILE)+Vector2(8,8)))
	check(m.state.notice!=null and m.state.notice.npc_id==npc.id and m.state.quest.stage=="hunt","tap character opens and accepts quest")
	m.dismiss_notice()
	check(T.guidance(m.state).map=="cave","quest destination changes automatically")
	ui.update_state(m.state)
	ui.toggle_panel("map")
	check(T.plan(m.state,T.guidance(m.state)).steps.size()>0,"atlas plots road to quest")
	ui._close_panel()
	m._destination("cave",C.MAPS.cave.start)
	hero=m.state.player
	# Create a real heavy telegraph aimed at the hero; tapping a neighboring
	# empty square must leave the warning without breaking the combat target.
	var foe:Dictionary={}
	var dest:=M.NO_TILE
	for enemy in m.state.enemies:
		if not enemy.alive:continue
		for dir in M.DIRECTIONS:
			var start:Vector2i=m._point(enemy)+dir
			if not m._walkable(start) or m._occupied(start):continue
			for d in M.DIRECTIONS:
				var q:Vector2i=start+d
				if q==m._point(enemy) or not m._walkable(q) or m._occupied(q):continue
				var reserved:bool=false
				for entry in C.MAPS.cave.exits+C.MAPS.cave.features+C.MAPS.cave.resources:
					if m._point(entry)==q:reserved=true
				if reserved:continue
				hero.x=start.x;hero.y=start.y;foe=enemy;dest=q;break
			if not foe.is_empty():break
		if not foe.is_empty():break
	check(not foe.is_empty(),"find test combat tiles")
	m.state.targetId=foe.id
	m.state.cooldowns.combat=5.0
	m._movement_wait=0
	check(m._begin_enemy_warning(foe,"heavy",m._point(hero),0,.82),"real telegraph")
	world._movement.clear()
	world.update_world(m,0)
	var pixel:Vector2=world._overlay.to_global(Vector2(dest*W.TILE)+Vector2(8,8))
	check(world.interaction_tile(pixel)==dest,"adjacent ground is not mistaken for sprite")
	tap(main,pixel)
	check(m._point(hero)==dest and m.state.targetId==foe.id,"tap adjacent moves immediately and retains target")
	var hp:int=hero.hp
	m._resolve_enemy_warning(foe,C.ENEMY_TYPES[foe.type],m._point(hero))
	check(hero.hp==hp,"avoided warning by leaving tile")
	# Each city resident has stable authored cultural/occupational context;
	# their actual social reactions remain distinct and saved.
	m._destination("capital",C.MAPS.capital.start)
	hero=m.state.player
	var resident:Dictionary={}
	var topics:Dictionary={}
	for person in m.state.npcs:
		if not person.get("ambient_resident",false):continue
		check(person.has("life") and not person.life.site.is_empty(),"named NPC has a real local site")
		topics[str(person.life.memory)+str(person.life.work)+str(person.life.dream)]=true
		if resident.is_empty():resident=person
	check(topics.size()>5,"diverse resident histories and goals")
	for d in M.DIRECTIONS:
		var q:Vector2i=m._point(resident)+d
		if m._walkable(q) and not m._occupied(q):hero.x=q.x;hero.y=q.y;break
	m._open_npc(resident)
	check(m.state.notice.kind=="era_social" and m.state.notice.text.contains(resident.life.site),"contextual conversation")
	check(m.dialogue_choice("listen") and m.state.notice.text.contains(resident.life.dream) and A.bond(hero,m.state.mapId,resident.id).trust==1,"personal story and durable trust")
	m.dismiss_notice()
	var old:Dictionary=resident.life.duplicate(true)
	var save:Dictionary=m.save()
	check(m.restore(JSON.stringify(save)),"save roundtrip")
	var restored:Dictionary=m._find_id(m.state.npcs,resident.id)
	check(restored.life==old and A.bond(m.state.player,m.state.mapId,resident.id).trust==1,"same identity and remembered choice")
	check(P.activity(restored,0)!=P.activity(restored,1),"daytime-specific schedules")
	main.queue_free()
	await process_frame
	for suffix in ["",".bak",".tmp"]:DirAccess.remove_absolute("user://brumavale-mobile-refinement-test.json"+suffix)
	print("MOBILE REFINEMENT TESTS: ","OK" if failures==0 else "%d failures"%failures)
	quit(failures)
