extends Control
const C = preload("res://game/content.gd")
var _state: Dictionary = {}
var _world := false

func setup(state: Dictionary, world: bool = false) -> void:
	_state = state
	_world = world
	custom_minimum_size = Vector2(220, 220 if world else 190)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	if _state.is_empty():
		return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#10201e"))
	var player: Dictionary = _state.player
	var map_id: String = _state.mapId
	var discovered: Dictionary = player.get("discovered",{})
	if _world:
		for id in C.MAPS:
			var m: Dictionary = C.MAPS[id]
			var a := Vector2(m.world_pos[0]/9.0,m.world_pos[1]/4.0) * (size-Vector2(48,36)) + Vector2(24,18)
			for gate in m.exits:
				var other: Dictionary = C.MAPS[gate.to]
				var b := Vector2(other.world_pos[0]/9.0,other.world_pos[1]/4.0) * (size-Vector2(48,36)) + Vector2(24,18)
				draw_line(a,b,Color("#65766b"),2)
		for id in C.MAPS:
			var m: Dictionary = C.MAPS[id]
			var a := Vector2(m.world_pos[0]/9.0,m.world_pos[1]/4.0) * (size-Vector2(48,36)) + Vector2(24,18)
			draw_circle(a,7 if id == map_id else 5,Color("#f5d78a") if id == map_id else (Color(m.color) if discovered.has(id) else Color("#43504f")))
			draw_string(ThemeDB.fallback_font,a+Vector2(-4,-9),str(C.MAPS.keys().find(id)+1),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color.WHITE)
	else:
		var m: Dictionary = C.MAPS[map_id]
		var scale_factor := minf(size.x/m.width,size.y/m.height)
		var origin := (size-Vector2(m.width,m.height)*scale_factor)/2
		for y in m.height:
			for x in m.width:
				if not discovered.get(map_id,{}).has("%d,%d" % [floori(x/6.0),floori(y/6.0)]):
					continue
				var token: String = m.tiles[y][x]
				var color := Color("#66816a")
				if C.BLOCKED_TILES.contains(token):
					color = Color("#34483b") if token != "~" else Color("#416f85")
				elif token == ".":
					color = Color("#b09b74")
				draw_rect(Rect2(origin+Vector2(x,y)*scale_factor,Vector2.ONE*scale_factor),color)
		for gate in m.exits:
			if discovered.get(map_id,{}).has("%d,%d" % [floori(gate.x/6.0),floori(gate.y/6.0)]):
				draw_circle(origin+(Vector2(gate.x,gate.y)+Vector2(0.5,0.5))*scale_factor,3,Color("#f5d78a"))
		draw_circle(origin+(Vector2(player.x,player.y)+Vector2(0.5,0.5))*scale_factor,4,Color.WHITE)
