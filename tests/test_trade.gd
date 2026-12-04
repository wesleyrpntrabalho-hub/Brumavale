extends SceneTree
const C=preload("res://game/content.gd")
const Model=preload("res://game/model.gd")
const Trade=preload("res://game/trade_rules.gd")
const Lore=preload("res://game/living_rules.gd")
const Main=preload("res://game/main.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		push_error(msg)
		failures+=1
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var main:=Main.new()
	main.save_path="user://brumavale-trade-test.json"
	root.add_child(main)
	main.set_process(false)
	await process_frame
	main._start_game({"name":"Mercador","classId":"guardian"})
	var model=main.model
	var p:Dictionary=model.state.player
	p.gold=1000
	for id in C.PROFESSIONS: p.professions[id].level=30
	for key in C.RECIPES:
		if not key.begins_with("craft_"): continue
		var recipe:Dictionary=C.RECIPES[key]
		for id in recipe.materials: model._add_item(id,recipe.materials[id])
		var before:int=p.inventory.get(recipe.item,0)
		check(model.craft(key) and int(p.inventory[recipe.item])==before+recipe.quantity,"recipe "+key)
	for region in Trade.MARKETS:
		var rotation:Dictionary={}
		for date in range(20,25):
			var order:Dictionary=Trade.order(region,date,C.ITEMS)
			rotation[order.id]=true
			check(order.gold>C.ITEMS[order.id].sell*order.count,"bonus")
			check(Trade.sell_bonus(Trade.MARKETS[region].merchant,order.id,date)>1.0,"local demand")
		check(rotation.size()==5,"five rotating materials")
	var order:Dictionary=Trade.order("village",Trade.day(),C.ITEMS)
	model._add_item(order.id,order.count)
	var gold:int=p.gold
	check(not model.regional_order("capital"),"wrong market")
	check(model.regional_order("village") and p.gold==gold+order.gold,"order paid")
	check(not model.regional_order("village"),"no repeat")
	check(Trade.yield_bonus(1)==0 and Trade.yield_bonus(15)==1 and Trade.yield_bonus(30)==2 and Trade.yield_bonus(100)==2,"bounded yield")
	var save:Dictionary=model.save()
	check(model.restore(JSON.stringify(save)) and not model.regional_order("village"),"order survives save")
	main.ui.update_state(model.state)
	main.ui.toggle_panel("professions")
	for key in ["smithing","alchemy","ready","all"]: main.ui._select_recipe_filter(key)
	main.ui.toggle_panel("commerce")
	check(main.ui._active_panel=="commerce","market panel")
	for size_px in [Vector2(360,640),Vector2(640,360),Vector2(1152,720)]:
		main.ui.size=size_px
		main.ui._layout()
		await process_frame
		check(main.ui._panel_body.size.x<=main.ui._panel_scroll.size.x+1,"responsive markets")
	main.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://brumavale-trade-test.json"))
	print("TRADE TESTS: ","OK" if failures==0 else "%d failures"%failures)
	quit(failures)
