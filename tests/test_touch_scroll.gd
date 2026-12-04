extends SceneTree
const Main = preload("res://game/main.gd")
const FeedScroll = preload("res://game/feed_scroll.gd")
const Content = preload("res://game/content.gd")
var failures := 0

func check(ok: bool, msg: String) -> void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize() -> void:
	call_deferred("_run")

# Exercise Godot's real touch-to-mouse emulation rather than calling the
# recognizer directly; convert logical viewport coords to window pixels.
func touch(point: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index=0
	e.pressed=down
	e.position=root.get_final_transform()*point
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func drag(point: Vector2, previous: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index=0
	e.position=root.get_final_transform()*point
	e.relative=e.position-root.get_final_transform()*previous
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func settle() -> void:
	await process_frame
	await process_frame
	await process_frame

func first_visible_button(node: Node, rect: Rect2, prefix: String) -> Button:
	if node is Button and not node.disabled and node.text.begins_with(prefix) and rect.has_point(node.get_global_rect().get_center()):
		return node
	for child in node.get_children():
		var b := first_visible_button(child,rect,prefix)
		if is_instance_valid(b):
			return b
	return null

func swipe(scroll: FeedScroll, location: Vector2, distance: float = -100.0) -> void:
	touch(location,true)
	drag(location+Vector2(0,distance*0.45),location)
	drag(location+Vector2(0,distance),location+Vector2(0,distance*0.45))
	touch(location+Vector2(0,distance),false)

func _run() -> void:
	root.size=Vector2i(400,640)
	var main := Main.new()
	main.save_path="user://brumavale-touch-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await settle()
	var ui = main.ui
	var model = main.model
	check(ui._editor_scroll is FeedScroll and ui._panel_scroll is FeedScroll and ui._dialog_scroll is FeedScroll,"all three list surfaces have gesture support")
	check(ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch"),"touch emulation active in existing APK")
	ui._show_creator()
	await settle()
	var menu: FeedScroll=ui._editor_scroll
	var menu_rect := menu.get_global_rect()
	print("menu rect ",menu_rect," visible ",root.get_visible_rect()," transform ",root.get_final_transform())
	if menu.get_v_scroll_bar().max_value>menu.get_v_scroll_bar().page:
		swipe(menu,menu_rect.get_center())
		check(menu.scroll_vertical>0,"character creation scrolls with finger")
		menu.reset_gesture()
		menu.scroll_vertical=0
		await settle()
	var name_rect: Rect2=ui._name_field.get_global_rect()
	if menu_rect.has_point(name_rect.get_center()):
		touch(name_rect.get_center(),true)
		touch(name_rect.get_center(),false)
		await settle()
		check(ui._name_field.has_focus(),"tap focuses character name field")
	main._start_game({"name":"Toque","classId":"guardian"})
	for id in ["bow","staff","health","mana","wood","herb","relic","torch","woodshield","iron_ore","rune_fragment"]:
		if Content.ITEMS.has(id):
			model._add_item(id,1)
	model.state.player.hp=1
	model.state.player.mana=1
	main._process(0.01)
	ui.toggle_panel("inventory")
	await settle()
	var scroll: FeedScroll=ui._panel_scroll
	var rect := scroll.get_global_rect()
	print("inventory rect ",rect," max/page ",scroll.get_v_scroll_bar().max_value,"/",scroll.get_v_scroll_bar().page)
	var card_count:=0
	for card in ui._panel_body.get_children():
		if card is PanelContainer:
			card_count+=1
			var style: StyleBoxFlat=card.get_theme_stylebox("panel")
			check(style.border_width_left>=2 and style.corner_radius_top_left>=6 and card.has_meta("item_id"),"individual outlined item card")
	check(card_count>=8,"item cards populated")
	# Swipe from a clickable Equipar button. It must not equip the weapon.
	var equip:=first_visible_button(ui._panel_body,rect,"Equipar")
	if not is_instance_valid(equip):
		scroll.scroll_vertical=150
		await settle()
		equip=first_visible_button(ui._panel_body,rect,"Equipar")
	check(is_instance_valid(equip),"visible inventory equip test button")
	if is_instance_valid(equip):
		var before: String=model.state.player.equipment.weapon
		var orig: int=scroll.scroll_vertical
		var start:=equip.get_global_rect().get_center()
		swipe(scroll,start,-100)
		check(scroll.scroll_vertical>orig,"swipe on equip button scrolls")
		await settle()
		check(model.state.player.equipment.weapon==before,"drag never equips weapon")
		var previous:=scroll.scroll_vertical
		scroll._process(0.05)
		check(scroll.scroll_vertical>previous,"inertial scrolling continues")
		scroll.reset_gesture()
		var up_start:=rect.get_center()
		var old:=scroll.scroll_vertical
		swipe(scroll,up_start,65)
		check(scroll.scroll_vertical<old,"downward swipe scrolls upward")
		scroll.reset_gesture()
	# Switch categories resets scroll; tap a usable button without moving.
	ui._select_inventory_category("potion")
	await settle()
	var use:=first_visible_button(ui._panel_body,scroll.get_global_rect(),"Usar")
	check(is_instance_valid(use),"visible potion button")
	if is_instance_valid(use):
		var count: int=model.state.player.inventory.get("health",0)+model.state.player.inventory.get("mana",0)
		var point:=use.get_global_rect().get_center()
		touch(point,true)
		touch(point,false)
		await settle()
		check(model.state.player.inventory.get("health",0)+model.state.player.inventory.get("mana",0)==count-1,"ordinary potion tap still works")
	ui._close_panel()
	# All in-game lists reuse the same scroll recognizer.
	for pane in ["journal","skills","map","professions","factions","commerce","companions","property","bestiary","hunt","settings","coop"]:
		ui.toggle_panel(pane)
		await settle()
		var s: FeedScroll=ui._panel_scroll
		var bounds: Rect2=ui._panel.get_global_rect()
		if bounds.end.x>root.get_visible_rect().size.x+1 or bounds.end.y>root.get_visible_rect().size.y+1: print("overflow ",pane," ",bounds," min ",ui._panel.get_combined_minimum_size()," content min ",ui._panel_body.get_combined_minimum_size())
		check(bounds.end.x<=root.get_visible_rect().size.x+1 and bounds.end.y<=root.get_visible_rect().size.y+1,"panel fits portrait: "+pane)
		if s.get_v_scroll_bar().max_value>s.get_v_scroll_bar().page+20:
			var pt:=s.get_global_rect().get_center()
			swipe(s,pt,-70)
			check(s.scroll_vertical>0,"gesture on "+pane)
			s.reset_gesture()
		ui._close_panel()
	model._open_notice("shop","Comerciante","Loja")
	main._process(0.01)
	await settle()
	var shop: FeedScroll=ui._dialog_scroll
	var buy:=first_visible_button(ui._dialog_body,shop.get_global_rect(),"Comprar")
	check(is_instance_valid(buy),"visible shop buy button")
	if is_instance_valid(buy):
		var gold: int=model.state.player.gold
		swipe(shop,buy.get_global_rect().get_center(),-80)
		await settle()
		check(shop.scroll_vertical>0 and model.state.player.gold==gold,"swipe over Comprar does not spend money")
		shop.reset_gesture()
		shop.scroll_vertical=0
		await settle()
		buy=first_visible_button(ui._dialog_body,shop.get_global_rect(),"Comprar")
		check(is_instance_valid(buy),"buy button still available after scroll")
		if is_instance_valid(buy):
			var point:=buy.get_global_rect().get_center()
			touch(point,true)
			touch(point,false)
			await settle()
			check(model.state.player.gold<gold,"intentional tap buys item")
	main.queue_free()
	await process_frame
	for suffix in ["",".bak",".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://brumavale-touch-test.json"+suffix))
	if failures==0: print("BRUMAVALE TOUCH SCROLL TESTS: OK")
	quit(1 if failures else 0)
