extends Control
const C = preload("res://game/content.gd")
const Biomes = preload("res://game/biomes.gd")
const Tracker = preload("res://game/quest_tracker.gd")
var _state: Dictionary = {}
var _world := false
var _detail := false
var _entry:Dictionary={}
var _atlas_coordinates:Dictionary={}
const ATLAS_FONT=preload("res://assets/ui/fonts/DejaVuSans.ttf")

static func atlas_ids()->Array[String]:
	var ids:Array[String]=[]
	for id in C.MAPS:
		var m:Dictionary=C.MAPS[id]
		if id in ["home",C.HOMELANDS.HUB]:continue
		if m.has("root_region") and not m.has("continent") and not m.get("public_city",false):continue
		ids.append(id)
	return ids

static func atlas_region(id:String)->String:
	if id=="home":return "village"
	var m:Dictionary=C.MAPS[id]
	return str(m.get("root_region",id)) if m.has("root_region") and not m.has("continent") and not m.get("public_city",false) else id

func setup(state: Dictionary, world: bool = false, detail: bool = false, entry:Dictionary={}) -> void:
	_state = state
	_world = world
	_detail = detail
	_entry=entry if not entry.is_empty() else Tracker.current(state)
	if world:
		var low:=Vector2(INF,INF)
		var high:=Vector2(-INF,-INF)
		for id in atlas_ids():
			var coords:Array=C.MAPS[id].world_pos
			var v:=Vector2(coords[0],coords[1])
			low=low.min(v);high=high.max(v)
		for id in C.MAPS:
			var m:Dictionary=C.MAPS[atlas_region(id)]
			var at:=Vector2(float(m.world_pos[0]),float(m.world_pos[1]))
			_atlas_coordinates[id]=((at-low)/(high-low).max(Vector2.ONE)).clamp(Vector2.ZERO,Vector2.ONE)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	custom_minimum_size = Vector2(220, 250 if world else (220 if detail else 190))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _atlas_point(id:String)->Vector2:
	return Vector2(20,24)+Vector2(_atlas_coordinates.get(id,Vector2(.5,.5)))*(size-Vector2(40,48))

func _atlas_label(at:Vector2,value:String,hue:Color,below:bool=false)->void:
	var font_size:=11
	var w:float=minf(size.x-12,ATLAS_FONT.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x+8)
	var p:=Vector2(clampf(at.x-w*.5,6,size.x-w-6),clampf(at.y+(14 if below else -27),5,size.y-21))
	draw_rect(Rect2(p,Vector2(w,16)),Color("#14221ef5"))
	draw_rect(Rect2(p,Vector2(w,16)),Color(hue,.75),false,1)
	draw_string(ATLAS_FONT,p+Vector2(3,12),value,HORIZONTAL_ALIGNMENT_CENTER,w-6,font_size,hue)

func _draw() -> void:
	if _state.is_empty():
		return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#10201e"))
	var player: Dictionary = _state.player
	var map_id: String = _state.mapId
	var discovered: Dictionary = player.get("discovered",{})
	var flags: Dictionary = player.get("exploration",{}).get("flags",{})
	var plan:Dictionary=Tracker.plan(_state,_entry)
	if _world:
		var region:String=atlas_region(map_id)
		var destination:String=atlas_region(_entry.map) if not _entry.is_empty() and C.MAPS.has(_entry.map) else ""
		var ids:=atlas_ids()
		draw_rect(Rect2(Vector2(2,2),size-Vector2(4,4)),Color("#314840"),false,1)
		for line in range(1,6):
			var x:float=size.x*line/6.0
			draw_line(Vector2(x,10),Vector2(x,size.y-10),Color("#31413b"),1)
		for line in range(1,4):
			var y:float=size.y*line/4.0
			draw_line(Vector2(10,y),Vector2(size.x-10,y),Color("#31413b"),1)
		# Soft land silhouettes, region colors and physical route graph.
		for id in ids:
			var m:Dictionary=C.MAPS[id]
			if m.get("public_city",false):continue
			var a:=_atlas_point(id)
			draw_circle(a,15,Color(Color(m.color).darkened(.45),.20))
		for id in ids:
			var m:Dictionary=C.MAPS[id]
			for g in m.exits+m.features:
				if not g.has("to") or not g.to in ids:continue
				if g.has("kind") and not g.get("public",false):continue
				draw_line(_atlas_point(id),_atlas_point(g.to),Color("#64776b"),1.5)
		for step in plan.steps:
			var a:=_atlas_point(step.from)
			var b:=_atlas_point(step.to)
			if a!=b:
				draw_line(a,b,Color("#3d3020"),5)
				draw_line(a,b,Color("#f0c689"),3)
		for i in ids.size():
			var id:String=ids[i]
			var m:Dictionary=C.MAPS[id]
			var a:=_atlas_point(id)
			var city:bool=m.get("town",false)
			var hue:Color=Color(C.LORE.RACES[m.dominant_race].color) if city and m.has("dominant_race") else Color(m.color).lightened(.28)
			if city:draw_rect(Rect2(a-Vector2(4,4),Vector2(8,8)),hue)
			else:draw_circle(a,4,hue)
			if id==region or id==destination:continue
			# Label only non-city regions; all sites remain numbered in the list.
			if not city:draw_string(ATLAS_FONT,a+Vector2(-4,-6),str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#d6e2d9"))
		if not destination.is_empty():
			var dst:=_atlas_point(destination)
			draw_colored_polygon(PackedVector2Array([dst+Vector2(0,-8),dst+Vector2(8,0),dst+Vector2(0,8),dst+Vector2(-8,0)]),Color("#f0c689"))
			draw_arc(dst,10,0,TAU,24,Color("#f0c689"),1.5,true)
		var here:=_atlas_point(region)
		draw_arc(here,12,0,TAU,28,Color("#ffffff"),2,true)
		draw_circle(here,2.5,Color.WHITE)
		if not destination.is_empty() and destination!=region:_atlas_label(_atlas_point(destination),C.MAPS[destination].name,Color("#f0c689"),true)
		_atlas_label(here,C.MAPS[region].name,Color("#edf3ed"))
		draw_string(ATLAS_FONT,Vector2(10,16),"N ↑",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#bbc5b4"))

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
