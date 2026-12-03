extends SceneTree
const Main=preload("res://game/main.gd")
const Content=preload("res://game/content.gd")
const Model=preload("res://game/model.gd")
const World=preload("res://game/world_view.gd")
var failures:=0

func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize()->void:
	call_deferred("_run")

func settle()->void:
	await process_frame
	await process_frame
	await process_frame

# Screen touches go through the same touch-to-mouse emulation used by Android.
func tap(point:Vector2)->void:
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=0
		e.pressed=down
		e.position=root.get_final_transform()*point
		Input.parse_input_event(e)
		Input.flush_buffered_events()

func map_click(main,area:Rect2)->Vector2i:
	var world=main.world
	var model=main.model
	var center:Vector2i=world.tile_at(Vector2(area.get_center().x,area.end.y-25))
	for dy in range(-2,3):
		for dx in range(-9,10):
			var cell:Vector2i=center+Vector2i(dx,dy)
			var pixel:Vector2=world._overlay.to_global(Vector2(cell*World.TILE)+Vector2(8,8))
			if not area.has_point(pixel) or pixel.y<area.end.y-90 or pixel.y>=area.end.y-5: continue
			if not model._walkable(cell) or model._occupied(cell) or cell==model._point(model.state.player): continue
			if world.interaction_tile(pixel)!=cell: continue
			var reserved:=false
			for entity in Content.MAPS[model.state.mapId].npcs+Content.MAPS[model.state.mapId].exits+Content.MAPS[model.state.mapId].get("features",[])+Content.MAPS[model.state.mapId].get("resources",[])+model.state.loot:
				if cell==model._point(entity): reserved=true
			if reserved: continue
			if model._find_path(func(pos):return pos==cell)==null: continue
			tap(pixel)
			return cell
	return Model.NO_TILE

func _run()->void:
	root.size=Vector2i(400,640)
	var main:=Main.new()
	main.save_path="user://brumavale-playfield-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await settle()
	main._start_game({"name":"Mapa","classId":"guardian"})
	var ui=main.ui
	var model=main.model
	var world=main.world
	var p:Dictionary=model.state.player
	for resolution in [Vector2i(400,640),Vector2i(360,800),Vector2i(800,360),Vector2i(1152,720)]:
		root.size=resolution
		await settle()
		ui._layout()
		main._process(0.0)
		await settle()
		var area:Rect2=ui.playfield_rect()
		var dock:Rect2=ui._action_dock.get_global_rect()
		var objective:Rect2=ui._objective.get_global_rect()
		var viewport:Rect2=root.get_visible_rect()
		var extra:Rect2=ui._extra_combat.get_global_rect()
		var actions:Rect2=ui._combat.get_global_rect()
		check(area.has_area() and area.size.y>=100,"usable playfield "+str(resolution))
		check(is_equal_approx(area.end.y,dock.position.y) and objective.position.y-area.end.y>=7,"map ends above objective "+str(resolution))
		check(dock.end.y>=viewport.end.y-1 and dock.position.x<=viewport.position.x+1 and dock.end.x>=viewport.end.x-1 and ui._action_dock.color.a==1.0,"opaque footer across full window")
		check(objective.end.y<=extra.position.y+1 and extra.end.y<=actions.position.y+1 and actions.end.y<=viewport.end.y+1,"objective/action rows don't overlap")
		check(world._visible_playfield()==area,"camera shares exact rectangle")
		var foot:Vector2=world._overlay.to_global(world._foot(Vector2(p.x,p.y)))
		check(area.has_point(foot),"hero in useful area")
		var bottom:Vector2=Vector2(area.get_center().x,area.end.y-1)
		check(ui.accepts_map_input(bottom) and world.accepts_map_input(bottom),"bottom visible pixel clickable")
		check(not ui.accepts_map_input(Vector2(bottom.x,area.end.y)) and not world.accepts_map_input(Vector2(bottom.x,area.end.y)),"dock boundary cannot move character")
		model._clear_action()
		var blank:=Vector2(dock.position.x+3,(dock.position.y+viewport.end.y)*.5)
		tap(blank)
		await settle()
		check(model._action.is_empty(),"actual blank footer touch never walks")
		# Direct input guard also rejects a synthetic event outside the map:
		var click:=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT
		click.pressed=true
		click.position=actions.get_center()
		main._unhandled_input(click)
		check(model._action.is_empty(),"direct footer input never reaches navigation")
		# Press a real action button; no click-through to the terrain.
		p.hp=1
		model._add_item("health",1)
		model.state.cooldowns.healthPotion=0.0
		main._process(0.0)
		var count:int=p.inventory.health
		var life:Vector2=ui._hotbar.health.get_global_rect().get_center()
		check(dock.has_point(life),"potion button belongs to footer")
		tap(life)
		await settle()
		check(int(p.inventory.get("health",0))==count-1 and p.hp>1 and model._action.is_empty(),"real footer action works without walking")
		model._clear_action()
		var cell:Vector2i=map_click(main,area)
		await settle()
		check(cell!=Model.NO_TILE and model._action.get("kind","")=="walk" and model._action.get("point",Model.NO_TILE)==cell,"real touch near lower edge walks on map "+str(resolution))
		model._clear_action()
		print("PLAYFIELD ",resolution," usable ",area," footer ",dock," OK")
	# Simulate Android navigation/hinge safe insets without modifying any save.
	root.size=Vector2i(400,640)
	await settle()
	ui.offset_left=12
	ui.offset_top=10
	ui.offset_right=-9
	ui.offset_bottom=-28
	await settle()
	ui._layout()
	main._process(0.0)
	var safe:Rect2=ui.playfield_rect()
	check(safe.position.x>=12 and safe.position.y>=10,"safe origin shared with input/camera")
	check(is_equal_approx(ui._action_dock.get_global_rect().end.y,root.get_visible_rect().end.y),"footer covers device bottom inset")
	check(world._visible_playfield()==safe,"safe area frame")
	check(world._fog.get_global_rect().is_equal_approx(safe),"fog is clipped to safe map, not dock")
	# At the southern map boundary the last rows remain visible above the dock.
	var map:Dictionary=Content.MAPS.village
	var south:=Vector2i(-1,-1)
	for y in range(map.height-1,0,-1):
		for x in range(1,map.width-1):
			if world.is_walkable("village",x,y):
				south=Vector2i(x,y)
				break
		if south.x>=0: break
	p.x=south.x
	p.y=south.y
	world._movement.clear()
	world.update_world(model,0.0)
	var pixel:Vector2=world._overlay.to_global(Vector2(south*World.TILE)+Vector2(8,8))
	check(safe.has_point(pixel) and world.tile_at(pixel)==south,"map boundary itself remains in playable viewport")
	main._return_menu()
	main._process(0.0)
	check(not ui._action_dock.is_visible_in_tree() and world._visible_playfield()==root.get_visible_rect(),"creator menu still uses full background")
	DirAccess.remove_absolute(main.save_path)
	main.queue_free()
	await process_frame
	print("BRUMAVALE PLAYFIELD: ","OK" if failures==0 else "%d failures" % failures)
	quit(0 if failures==0 else 1)
