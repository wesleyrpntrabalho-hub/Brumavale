extends SceneTree
const C=preload("res://game/content.gd")
const City=preload("res://game/city.gd")
const Lore=preload("res://game/living_rules.gd")
const Main=preload("res://game/main.gd")
const Model=preload("res://game/model.gd")
var failures:=0

func check(ok: bool,msg: String) -> void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize() -> void:
	call_deferred("_run")

func point(e: Dictionary) -> Vector2i:
	return Vector2i(e.x,e.y)

func go(model, id: String) -> bool:
	model.dismiss_notice()
	if not model.talk(id): return false
	for i in 2000:
		if model.state.notice!=null: return true
		model.tick(0.15)
	return false

func _run() -> void:
	var main:=Main.new()
	main.save_path="user://brumavale-city-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	main._start_game({"name":"Teste Cidade","classId":"guardian"})
	var model=main.model
	var ui=main.ui
	var player: Dictionary=model.state.player
	var map: Dictionary=C.MAPS.village
	var original: Dictionary=C.FRONTIER.REGIONS.village
	check(map.npcs.size()==C.BASE_MAPS.village.npcs.size()+C.LORE.NPCS.village.size()+9+18,"original services and eighteen residents")
	check(map.enemies.is_empty(),"safe city")
	for y in 26:
		check(map.tiles[y].substr(0,36)==original.tiles[y].substr(0,36),"old center preserved")
	check(map.width==108 and map.height==52,"continuous expanded world")
	var blocked: Dictionary={}
	for e in map.exits+map.npcs: blocked[point(e)]=true
	var reached: Dictionary={point(map.start):true}
	var queue: Array[Vector2i]=[point(map.start)]
	var index:=0
	while index<queue.size():
		var pos: Vector2i=queue[index]
		index+=1
		for d in Model.DIRECTIONS:
			var q: Vector2i=pos+d
			if not reached.has(q) and not blocked.has(q) and City.walkable(map,q):
				reached[q]=true
				queue.append(q)
	for e in map.npcs+map.exits+map.resources+map.features:
		check(City.walkable(map,point(e)),"preserved walkable "+str(e.get("id",e.get("to",""))))
		check(reached.has(point(e)) or Model.DIRECTIONS.any(func(d):return reached.has(point(e)+d)),"reachable "+str(e.get("id",e.get("to",""))))
	for id in City.SHOPS:
		var shop: Dictionary=City.SHOPS[id]
		for item_id in shop.stock:
			check(C.ITEMS.has(item_id),"valid stock "+item_id)
			if not C.ITEMS.has(item_id): continue
			var item: Dictionary=C.ITEMS[item_id]
			check(City.matches(id,item_id,item),"specialist accepts stock "+item_id)
			check(Lore.buy_price(id,item_id,item,player)>int(item.sell),"positive non-arbitrage price "+item_id)
		check(go(model,id),"actual walk to "+id)
		check(model.state.notice.get("merchant")==id,"real shop opened "+id)
		ui.update_state(model.state)
		ui.show_notice(model.state.notice)
		for dims in [Vector2(360,640),Vector2(640,360)]:
			ui.size=dims
			ui._layout()
			ui._select_city_shop_tab("sell")
			ui._select_city_shop_tab("buy")
			check(ui.is_modal_open(),"shop visible on mobile "+id)
		ui.show_notice({})
		model.dismiss_notice()
	check(go(model,"vale_smith"),"return to forge")
	player.gold=1000
	var price:=Lore.buy_price("vale_smith","city_forge_blade",C.ITEMS.city_forge_blade,player)
	check(not model.buy("city_ash_bow") and not model.buy("health"),"wrong stock denied")
	check(model.buy("city_forge_blade") and player.gold==1000-price,"buy new sword")
	model._add_item("city_ash_bow",1)
	check(not model.sell("city_ash_bow"),"wrong sale denied")
	player.professions.smithing.level=2
	model._add_item("copper",4)
	model._add_item("wood",2)
	model._add_item("rune_fragment",1)
	check(not model.craft("city_ash_bow"),"wrong crafting denied")
	check(model.craft("city_forge_blade") and player.inventory.city_forge_blade==2,"real craft")
	check(not model.refine("city_ash_bow") and model.refine("city_forge_blade"),"refinement specialization")
	check(not model.rest_at_inn(),"no rest remotely")
	check(go(model,"vale_inn"),"reach inn")
	player.hp=1
	player.mana=0
	player.stamina=5
	var gold: int=player.gold
	var minutes: float=player.worldMinutes
	check(model.rest_at_inn() and player.hp==player.maxHp and player.mana==player.maxMana and player.stamina==100 and player.gold==gold-6,"rest heals costs coins")
	check(is_equal_approx(player.worldMinutes,fposmod(minutes+120,1440)) and not model.rest_at_inn(),"rest advances clock and no repeat charge")
	model.dismiss_notice()
	ui.show_notice({})
	ui.update_state(model.state)
	ui.toggle_panel("map")
	check(ui._active_panel=="map","city guide on atlas")
	ui._visit_city_shop("vale_smith")
	check(ui._active_panel=="" and model._action.get("kind")=="talk","guide initiates navigation")
	var saved: Dictionary=model.save()
	saved.version=12
	var old_roof:=Vector2i(-1,-1)
	for yy in range(26,52):
		for xx in range(1,36):
			var pos:=Vector2i(xx,yy)
			if City.walkable(original,pos) and not City.walkable(map,pos):
				old_roof=pos
				break
		if old_roof.x>=0: break
	check(old_roof.x>=0,"real new building over old walkable ground")
	saved.player.x=old_roof.x
	saved.player.y=old_roof.y
	saved.player.adventure.active={"id":1,"map":"village","kind":"lost_supplies","stage":"offer","name":"Viajante","origin":{"x":old_roof.x,"y":old_roof.y},"site":{"x":14,"y":30},"detour":{"x":16,"y":30}}
	# Pick a defined city scene rather than relying on an arbitrary key.
	saved.player.adventure.active.site={"x":map.start.x,"y":map.start.y}
	saved.player.adventure.active.detour={"x":queue[1].x,"y":queue[1].y}
	saved.player.adventure.active.kind=preload("res://game/adventure_director.gd").SCENES.keys()[0]
	check(model.restore(JSON.stringify(saved)),"v12 saved inside new building loads")
	check(model.save().version==14 and City.walkable(map,point(model.state.player)) and model.state.player.gold==saved.player.gold,"migration preserves money and moves to accessible street")
	check(model.state.player.inventory.size()==saved.player.inventory.size() and saved.player.inventory.keys().all(func(id):return int(model.state.player.inventory.get(id,0))==int(saved.player.inventory[id])),"migration preserves inventory")
	check(not model.state.player.adventure.active.is_empty() and City.walkable(map,point(model.state.player.adventure.active.origin)),"active adventure preserved and moved")
	print("CITY TESTS: ","OK" if failures==0 else "%d failures"%failures)
	main.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://brumavale-city-test.json"))
	quit(failures)
