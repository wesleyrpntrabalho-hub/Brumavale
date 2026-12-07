extends Control
const C = preload("res://game/content.gd")
const Biomes = preload("res://game/biomes.gd")
const Tracker = preload("res://game/quest_tracker.gd")
var _state: Dictionary = {}
var _world := false
var _detail := false

func setup(state: Dictionary, world: bool = false, detail: bool = false) -> void:
	_state = state
	_world = world
	_detail = detail
	custom_minimum_size = Vector2(220, 220 if world or detail else 190)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _atlas_point(id:String)->Vector2:
	var m:Dictionary=C.MAPS[id]
	if m.has("root_region") and not m.has("continent") and not m.get("public_city",false): m=C.MAPS[m.root_region]
	return Vector2(float(m.world_pos[0])/10.0,float(m.world_pos[1]+.45)/5.0)*(size-Vector2(32,24))+Vector2(16,12)

func _draw() -> void:
	if _state.is_empty():
		return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#10201e"))
	var player: Dictionary = _state.player
	var map_id: String = _state.mapId
	var discovered: Dictionary = player.get("discovered",{})
	var flags: Dictionary = player.get("exploration",{}).get("flags",{})
	var plan:Dictionary=Tracker.plan(_state,Tracker.current(_state))
	if _world:
		var region:String=C.MAPS[map_id].get("root_region",map_id) if not C.MAPS[map_id].has("continent") and not C.MAPS[map_id].get("public_city",false) else map_id
		for id in C.MAPS:
			var m:Dictionary=C.MAPS[id]
			if m.has("root_region") and not m.has("continent") and not m.get("public_city",false): continue
			if id in ["home",C.HOMELANDS.HUB]: continue
			for g in m.exits+m.features:
				if not g.has("to"): continue
				var other:Dictionary=C.MAPS[g.to]
				if g.to in ["home",C.HOMELANDS.HUB] or (other.has("root_region") and not other.has("continent") and not other.get("public_city",false)): continue
				if g.has("kind") and not g.get("public",false): continue
				draw_line(_atlas_point(id),_atlas_point(g.to),Color("#65766b"),2)
		for step in plan.steps:
			var a:=_atlas_point(step.from)
			var b:=_atlas_point(step.to)
			if a!=b: draw_line(a,b,Color("#f0c689"),3)
		for id in C.MAPS:
			var m:Dictionary=C.MAPS[id]
			if m.has("root_region") and not m.has("continent") and not m.get("public_city",false): continue
			if id in ["home",C.HOMELANDS.HUB]: continue
			var a:=_atlas_point(id)
			var city:bool=id in C.HOMELANDS.BIRTHPLACES.values()
			if city:
				var race:String=m.get("dominant_race","human")
				draw_rect(Rect2(a-Vector2(6,6),Vector2(12,12)),Color("#151e24"))
				draw_rect(Rect2(a-Vector2(4,4),Vector2(8,8)),Color(C.LORE.RACES[race].color))
				if id==region: draw_rect(Rect2(a-Vector2(7,7),Vector2(14,14)),Color("#f5d78a"),false,2)
			else:
				draw_circle(a,5,Color("#f5d78a") if id==region else Color(m.color))
			if not city or not m.get("public_city",false):
				draw_string(ThemeDB.fallback_font,a+Vector2(-4,-7),str(C.MAPS.keys().find(id)+1),HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color.WHITE)
	else:
		var m: Dictionary = C.MAPS[map_id]
		var area := Rect2i(0,0,m.width,m.height)
		if _detail:
			var dims:=Vector2i(mini(m.width,44),mini(m.height,30))
			var top_left: Vector2i = (Vector2i(player.x,player.y)-dims/2).clamp(Vector2i.ZERO,Vector2i(m.width,m.height)-dims)
			area=Rect2i(top_left,dims)
		var scale_factor := minf(size.x/area.size.x,size.y/area.size.y)
		var origin := (size-Vector2(area.size)*scale_factor)/2-Vector2(area.position)*scale_factor
		var fog: Dictionary = discovered.get(map_id,{})
		# Iterate only previously revealed 6×6 chunks, not all sixfold tiles.
		for key in fog:
			var coords: PackedStringArray=str(key).split(",")
			if coords.size()!=2 or not coords[0].is_valid_int() or not coords[1].is_valid_int(): continue
			var corner:=Vector2i(int(coords[0]),int(coords[1]))*6
			var visible:=area.intersection(Rect2i(corner,Vector2i(6,6)))
			if not visible.has_area(): continue
			for y in range(visible.position.y,visible.end.y):
				for x in range(visible.position.x,visible.end.x):
					var token: String = m.tiles[y][x]
					var color := Color("#66816a")
					if C.BLOCKED_TILES.contains(token):
						color = Color("#34483b") if token != "~" else Color("#416f85")
					elif token == ".": color = Color("#b09b74")
					elif token in [":",","]: color=Color("#8d9975")
					if m.get("road_tiles",{}).has(Vector2i(x,y)): color=Color("#b9ae83")
					draw_rect(Rect2(origin+Vector2(x,y)*scale_factor,Vector2.ONE*scale_factor),color)
		# Outlines indicate sectors; unexplored terrain stays dark.
		for zone in m.zones:
			var r: Array=zone.rect
			var zone_rect:=Rect2i(r[0],r[1],r[2],r[3])
			var clipped:=area.intersection(zone_rect)
			if clipped.has_area():
				draw_rect(Rect2(origin+Vector2(clipped.position)*scale_factor,Vector2(clipped.size)*scale_factor),Color("#8ca98a90"),false,1)
		for gate in m.exits:
			if area.has_point(Vector2i(gate.x,gate.y)) and fog.has("%d,%d" % [floori(gate.x/6.0),floori(gate.y/6.0)]):
				draw_circle(origin+(Vector2(gate.x,gate.y)+Vector2(0.5,0.5))*scale_factor,3,Color("#f5d78a"))
		for f in m.get("features",[]):
			if not area.has_point(Vector2i(f.x,f.y)) or not fog.has("%d,%d" % [floori(f.x/6.0),floori(f.y/6.0)]): continue
			if (f.get("secret",false) or f.kind=="buried") and not flags.get(f.id,false): continue
			var color := Color("#f5d78a") if f.kind=="passage" else Color("#9de1ca")
			if f.kind in ["chest","buried"]: color = Color("#7a9786") if flags.get(f.id,false) else Color("#e7a157")
			if f.kind=="trap": color = Color("#7a9786") if flags.get(f.disabled_by,false) else Color("#dc8272")
			if f.kind in ["mystery_clue","mystery_seal"]:
				if not flags.get(f.id,false) and not flags.get(f.id+"-seen",false): continue
				color=Color("#c2a4ec")
			if f.kind=="civilization": color=Color(C.CIVILIZATIONS.SITES[f.civilization].color)
			if f.kind in ["survey","local_site"]: color=Color("#78debb") if flags.get(f.id,false) else Color("#b9dcf3")
			draw_circle(origin+(Vector2(f.x,f.y)+Vector2(.5,.5))*scale_factor,2.6,color)
		for npc in m.npcs:
			if npc.has("city_role") and not npc.get("ambient_resident",false) and area.has_point(Vector2i(npc.x,npc.y)):
				var center:=origin+(Vector2(npc.x,npc.y)+Vector2(.5,.5))*scale_factor
				draw_circle(center,4.3,Color("#101b20"))
				draw_circle(center,3.1,Color(npc.color))
		# Rank locations only appear after the local sector has been explored.
		for encounter in m.encounters:
			if not area.has_point(Vector2i(encounter.x,encounter.y)) or not fog.has("%d,%d"%[floori(encounter.x/6.0),floori(encounter.y/6.0)]): continue
			var center:=origin+(Vector2(encounter.x,encounter.y)+Vector2(.5,.5))*scale_factor
			var hue: Color=Biomes.color(encounter)
			if flags.get("defeat:"+encounter.id,false): hue=hue.darkened(0.4)
			var radius: float=5.0 if encounter.rank=="elite" else 3.5
			draw_colored_polygon(PackedVector2Array([center+Vector2(0,-radius),center+Vector2(radius,0),center+Vector2(0,radius),center+Vector2(-radius,0)]),hue)
		for marker in _state.get("adventureSites",[]):
			if not area.has_point(Vector2i(marker.x,marker.y)): continue
			var center:=origin+(Vector2(marker.x,marker.y)+Vector2(.5,.5))*scale_factor
			draw_circle(center,5,Color("#483358"))
			draw_arc(center,5,0,TAU,20,Color("#debcff"),1.7)
			draw_circle(center,2,Color("#ead4ff"))
		var next:Dictionary=plan.next
		if not next.is_empty() and area.has_point(next.point):
			var center:=origin+(Vector2(next.point)+Vector2(.5,.5))*scale_factor
			draw_circle(center,7,Color("#151f24"))
			draw_arc(center,7,0,TAU,24,Color("#f0c689"),2.0)
			draw_colored_polygon(PackedVector2Array([center+Vector2(0,-4),center+Vector2(4,0),center+Vector2(0,4),center+Vector2(-4,0)]),Color("#f5d78a"))
		draw_circle(origin+(Vector2(player.x,player.y)+Vector2(0.5,0.5))*scale_factor,4,Color.WHITE)
