extends SceneTree
const Main=preload("res://game/main.gd")
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const B=preload("res://game/biomes.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize()->void:
	call_deferred("_run")

func battle(level:int,practice:int,potions:bool)->Dictionary:
	seed(731)
	var model:=M.new()
	model.start({"name":"Jornada","classId":"guardian"})
	var p:Dictionary=model.state.player
	while p.level<level: model._award_xp(p.nextXp-p.xp)
	for i in practice: model._practice_weapon_hit("sword")
	for id in ["sword_1","sword_2","sword_3","sword_4","mail","helm_1","legs_1","boots_1","ring_1","woodshield","shield_1"]:
		if model._can_equip(C.ITEMS[id]):
			model._add_item(id,1)
			model.use_item(id)
	if potions: model._add_item("health",8)
	model._destination("cave",C.MAPS.cave.start)
	var foe:Dictionary=model.state.enemies.filter(func(e):return e.rank=="general")[0]
	model.state.enemies=[foe]
	for direction in B.STEPS:
		var pos:Vector2i=B.point(foe)+direction
		if model._walkable(pos) and not model._occupied(pos):
			p.x=pos.x
			p.y=pos.y
			break
	check(B.neutral(foe),"general remains strictly optional")
	model._target_enemy(foe)
	var elapsed:=0.0
	while elapsed<120 and foe.alive and model.state.mapId=="cave":
		if model.state.cooldowns.skill<=0 and p.mana>=C.CLASSES.guardian.skillCost: model.cast_skill("sword" if p.skills.get("sword",0)>0 else "basic")
		if potions and p.hp<p.maxHp*0.65: model.use_item("health")
		model.tick(0.1)
		elapsed+=0.1
	return {"won":not foe.alive and model.state.mapId=="cave","hp":p.hp,"time":elapsed,"remaining":foe.hp}

func _run()->void:
	var m:=M.new()
	m.start({"name":"Velho","classId":"guardian"})
	var cumulative:=0
	var expected={1:0,5:520,10:3420,20:30970,30:112520,50:557620}
	for level in range(1,51):
		if expected.has(level): check(cumulative==expected[level],"XP acumulada nível "+str(level))
		cumulative+=m._level_threshold(level)
	for rank in [0,10,20,30,40,50]:
		check(M.mastery_required(rank)==ceili(20.0*pow(1.10,rank)),"curva de treino "+str(rank))
	for rank in ["pawn","general","commander","boss","elite"]:
		check(B.RANKS[rank].damage=={"pawn":1.0,"general":2.0,"commander":3.0,"boss":4.5,"elite":6.0}[rank],"rank attack "+rank)
		check(B.RANKS[rank].hp=={"pawn":1,"general":4,"commander":16,"boss":40,"elite":400}[rank],"rank health "+rank)
	var low:=battle(6,100,false)
	var prepared:=battle(6,100,true)
	var high:=battle(20,900,false)
	print("GENERAL: sem preparo ",low,"; com poções ",prepared,"; nível 20 ",high)
	check(not low.won,"unprepared recommended-level hero must not trivialize a general")
	check(prepared.won,"prepared recommended-level hero can defeat general")
	check(high.won,"older region becomes easier with progression")
	# Actual v13 save costs, 50% XP and 50% sword practice, not synthetic v14.
	var old:Dictionary=m.save()
	old.version=13
	old.player.level=10
	old.player.nextXp=44+24*9+floori(0.42*9*9)
	old.player.xp=old.player.nextXp/2
	old.player.mastery.sword=10
	old.player.masteryPractice.sword=18
	old.player.gold=123
	check(m.restore(JSON.stringify(old)),"v13 migration")
	var p:Dictionary=m.state.player
	check(p.level==10 and p.nextXp==1180 and p.xp==590 and p.mastery.sword==10 and p.masteryPractice.sword==26 and p.gold==123,"old progress ratios preserved")
	check(m.save().version==14,"new save schema")
	# New title and creator, including actual viewport sizes and portrait changes.
	root.size=Vector2i(360,640)
	var main:=Main.new()
	main.save_path="user://brumavale-journey-test.json"
	DirAccess.remove_absolute(main.save_path)
	DirAccess.remove_absolute(main.save_path+".bak")
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	var ui=main.ui
	check(ui._menu_stage=="title" and ui._splash.visible and ui._prompt.visible and ui._prompt.text=="Toque na tela para começar","title shown before gameplay")
	ui._splash.pressed.emit()
	check(ui._menu_stage=="front" and ui._front_actions.visible and not ui._editor_scroll.visible,"tap reveals menu")
	for dims in [Vector2(360,640),Vector2(640,360),Vector2(1152,720)]:
		ui.size=dims
		ui._layout()
		await process_frame
		print("FRONT ",dims," rect ",ui._front.get_rect()," min ",ui._front.get_combined_minimum_size()," title ",ui._front_title.get_combined_minimum_size())
		check(ui._front.get_rect().end.y<=dims.y+1 and ui._front.get_rect().end.x<=dims.x+1,"front fits "+str(dims))
	ui._show_creator()
	check(ui._editor_scroll.visible and not ui._front.visible,"separate creator")
	var first:Texture2D=main.world.avatar_texture(ui._avatar)
	ui._select_style(3,"hairStyle")
	ui._select_style(4,"detail")
	ui._select_color("accent","#d3d8d2")
	ui._select_color("eyes","#96b6dd")
	var second:Texture2D=main.world.avatar_texture(ui._avatar)
	check(first.get_image().get_data()!=second.get_image().get_data(),"cosmetics visibly change sprite")
	for direction in ["down","up","left","right"]:
		for phase in range(3):
			check(main.world._avatar_frame(ui._avatar,direction,phase).get_size()==Vector2(48,56),"cosmetic directional frame")
	main._start_game(ui._avatar)
	check(main.model.state.player.avatar.hairStyle=="braid" and main.model.state.player.avatar.detail=="cloak","appearance applied to player")
	var before:Dictionary=main.model.state.player.duplicate(true)
	main.handle_action("customize",{"key":"detail","value":"circlet"})
	check(main.model.state.player.avatar.detail=="circlet" and main.model.state.player.attack==before.attack and main.model.state.player.level==before.level,"existing character cosmetics safe")
	check(main.model.restore(JSON.stringify(main.model.save())) and main.model.state.player.avatar.detail=="circlet","appearance persisted")
	main._return_menu()
	check(ui._menu_stage=="front" and ui._front_continue.visible,"continue available")
	main._continue_game()
	check(main._playing and main.model.state.player.avatar.detail=="circlet","continue restores appearance")
	DirAccess.remove_absolute(main.save_path)
	DirAccess.remove_absolute(main.save_path+".bak")
	main.queue_free()
	print("JOURNEY TESTS: ","OK" if failures==0 else str(failures)+" failures")
	quit(0 if failures==0 else 1)
