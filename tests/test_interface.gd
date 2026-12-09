extends SceneTree
const Main = preload("res://game/main.gd")
const C = preload("res://game/content.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("_run")

func cards(ui) -> int:
	var result := 0
	for child in ui._panel_body.get_children():
		if child is PanelContainer:
			result += 1
	return result

func _run() -> void:
	var main := Main.new()
	main.save_path = "user://brumavale-interface-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	main._start_game({"name":"Interface","classId":"guardian"})
	var model = main.model
	var ui = main.ui
	var p: Dictionary = model.state.player
	model._add_item("torch",2)
	model._add_item("woodshield",1)
	model._add_item("relic",1)
	model.use_item("woodshield")
	check(model.toggle_torch(),"light torch")
	check(p.torchLit and int(p.inventory.torch)==1,"one torch consumed")
	main._process(0.12)
	var time: float = model.state.time
	var fuel: float = p.torchTime
	ui.toggle_panel("inventory")
	main._process(0.12)
	check(ui.is_inventory_open() and ui._inventory_shade.visible,"inventory overlay")
	check(model.state.paused and model.state.time==time and p.torchTime==fuel,"solo inventory pauses simulation and torch")
	check(ui._inventory_buttons.size()==10,"ten categories")
	var expected := {"weapon":1,"armor":1,"shield":1,"potion":2,"rune":0,"tool":1,"quest":1,"material":0,"all":7,"equipped":4}
	for category in expected:
		ui._select_inventory_category(category)
		check(cards(ui)==expected[category],"filter "+category)
	var portrait:Node=ui._panel_body.find_child("EquipmentPortrait",true,false)
	check(portrait!=null,"equipment portrait present")
	if portrait!=null:
		for slot in C.GEAR_SLOTS:check(portrait.find_child("Gear_"+slot,true,false)!=null,"equipment slot "+slot)
		check(portrait.find_children("*","Button",true,false).is_empty(),"equipment portrait adds no buttons")
	for dimensions in [Vector2(360,640),Vector2(640,360),Vector2(1152,720)]:
		ui.size=dimensions
		ui._layout()
		await process_frame
		await process_frame
		for row in [ui._extra_combat,ui._combat]:
			check(row.position.x>=0 and row.position.x+row.size.x<=dimensions.x+1,"hotbar horizontal bounds "+str(dimensions))
			check(row.position.y>=0 and row.position.y+row.size.y<=dimensions.y+1,"hotbar vertical bounds "+str(dimensions))
		check(ui._extra_combat.position.y+ui._extra_combat.size.y<=ui._combat.position.y,"hotbar rows don't overlap")
		check(ui._panel.position.x>=0 and ui._panel.position.x+ui._panel.size.x<=dimensions.x+1,"inventory horizontal bounds "+str(dimensions))
		check(ui._panel.position.y>=0 and ui._panel.position.y+ui._panel.size.y<=dimensions.y+1,"inventory vertical bounds "+str(dimensions))
	check(ui._hotbar.size()==13 and ui._hotbar.has("racial") and ui._hotbar.has("ascendance") and ui._hotbar.ascendance.disabled and not ui._hotbar.has("attack") and ui._hotbar.has("heal") and not ui._hotbar.has("dodge") and not ui._hotbar.has("interact") and not ui._hotbar.has("charge") and not ui._hotbar.has("guard"),"class, innate racial power and utility slots")
	check(ui._hotbar.class0.visible and ui._hotbar.class5.visible,"six racial spell slots")
	check(not ui._hotbar.class0.disabled and ui._hotbar.class1.disabled,"first racial spell available at level 1")
	ui._close_panel()
	main._process(0.12)
	check(not model.state.paused and model.state.time>time and p.torchTime<fuel,"close inventory resumes")
	fuel=p.torchTime
	check(model.toggle_torch() and not p.torchLit,"put torch out")
	main._process(0.12)
	check(p.torchTime==fuel,"unlit torch conserves fuel")
	check(model.toggle_torch() and int(p.inventory.torch)==1,"relight same torch")
	p.torchTime=0.06
	main._process(0.12)
	check(not p.torchLit and p.torchTime==0,"torch burns out")
	model._open_notice("shop","Teste","Comércio")
	var gold: int = p.gold
	check(model.buy("torch") and p.gold==gold-8 and p.inventory.torch==2,"purchase torch")
	model.dismiss_notice()
	model._add_item("wood",1)
	model._add_item("herb",1)
	check(model.craft("torch") and p.inventory.torch==4,"craft torches")
	model._destination("cave",{"x":3,"y":3})
	main.world.update_world(model,0)
	var dark_energy: float = main.world._hero_light.energy
	model.toggle_torch()
	main.world.update_world(model,0)
	check(main.world._hero_light.enabled and main.world._hero_light.energy>dark_energy,"torch brightens cave")
	model._destination("village",{"x":14,"y":14})
	p.hp=1
	check(model.quick_potion(true) and p.hp>1,"use quick potion")
	var count: int = p.inventory.health
	check(not model.quick_potion(true) and p.inventory.health==count,"potion cooldown prevents spam")
	p.defense=300
	check(model._mitigated_damage(100)>=25 and model._mitigated_damage(100,true)>=34,"damage floor")
	check(model._level_threshold(30)>44+29*24,"level progression grows")
	p.hp=1
	model._award_xp(p.nextXp)
	check(p.level==2 and p.hp<p.maxHp,"level-up restores partially")
	while p.level<10: model._award_xp(p.nextXp-p.xp)
	while p.mastery.sword<5:
		model._practice_mastery("sword",model.mastery_required(p.mastery.sword))
	check(p.skills.sword>=1,"unlock sword technique")
	ui.toggle_panel("legendary")
	var found_event:bool=false
	for label in ui._panel_body.find_children("*","Label",true,false):
		if label.text.contains("A Sombra do Breu"): found_event=true
	check(found_event,"seasonal event calendar rendered")
	ui._close_panel()
	ui.toggle_panel("trials")
	var trial_cards:int=0
	for label in ui._panel_body.find_children("*","Label",true,false):
		if label.text.contains(" · Provação "): trial_cards+=1
	check(trial_cards==3,"three trial cards")
	ui._close_panel()
	ui.toggle_panel("companions")
	var recruits:int=0
	for button in ui._panel_body.find_children("*","Button",true,false):
		if button.text=="Recrutar": recruits+=1
	check(recruits==3,"all three ally recruitment cards")
	ui._close_panel()
	ui.toggle_panel("skills")
	var choices:int=0
	for button in ui._panel_body.find_children("*","Button",true,false):
		if button.text=="Adotar especialização":
			choices+=1
			check(button.disabled,"locked specialization disabled")
	check(choices==18,"all 18 disciplines rendered")
	ui._close_panel()
	p.mana=p.maxMana
	main._process(0.12)
	check(not ui._hotbar.class0.disabled and not ui._hotbar.class1.disabled,"racial spells available on bottom bar")
	check(p.inventory.rune_fire==2 and p.inventory.rune_ice==2,"learner kit available")
	ui.toggle_panel("inventory")
	ui._select_inventory_category("rune")
	check(cards(ui)==2,"rune-only inventory category")
	main.handle_action("select_rune","rune_ice")
	main._process(0.12)
	check(p.selectedRune=="rune_ice" and ui._hotbar.rune.text.contains("Gelo"),"prepared rune shown in hotbar")
	ui._close_panel()
	ui.toggle_panel("combat")
	check(cards(ui)>=13,"elemental guide and protection cards")
	ui._close_panel()
	model._set_status(p,"chill",3.0)
	main._process(0.12)
	check(ui._status.visible and ui._status_label.text.contains("Congelamento"),"affliction shown in HUD")
	# An unlocked supreme must also fit a narrow mobile HUD.
	while p.level<30:model._award_xp(p.nextXp-p.xp)
	p.lineageMastery.practice=80
	var home:String=C.HOMELANDS.city_for(p.avatar.race)
	model._destination(home,C.MAPS[home].start)
	for key in model.state.cooldowns:model.state.cooldowns[key]=0.0
	model.state.classCooldowns={}
	ui.update_state(model.state)
	ui.toggle_panel("skills")
	var paths:int=0
	for button in ui._panel_body.find_children("*","Button",true,false):
		if button.text=="Escolher caminho":paths+=1
	check(paths==2,"two racial evolution paths available in the homeland")
	ui._close_panel()
	check(model.select_lineage("tempest"),"choose path from model")
	p.mana=p.maxMana
	ui.update_state(model.state)
	ui.size=Vector2(360,640)
	ui._layout()
	await process_frame
	await process_frame
	check(not ui._hotbar.ascendance.disabled and ui._hotbar.ascendance.tooltip_text.contains("Cataclismo"),"supreme hotbar available")
	check(ui._combat.position.x+ui._combat.size.x<=361,"unlocked supreme fits portrait mobile")
	main.queue_free()
	await process_frame
	for suffix in ["",".bak",".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://brumavale-interface-test.json"+suffix))
	if failures==0:
		print("BRUMAVALE INTERFACE TESTS: OK")
	quit(1 if failures else 0)
