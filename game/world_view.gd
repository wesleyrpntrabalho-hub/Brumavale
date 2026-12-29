extends Node2D

const VocationArt=preload("res://game/vocation_art.gd")
const HeroArt=preload("res://game/hero_art.gd")
const ArtDirection=preload("res://game/art_direction.gd")
const RegionalArt=preload("res://game/regional_art.gd")
const AnimationArt=preload("res://game/animation_art.gd")
const MagicArt=preload("res://game/magic_art.gd")
const CreatureIdentity=preload("res://game/creature_identity.gd")
const GearIdentity=preload("res://game/equipment_identity.gd")
const Residents=preload("res://game/resident_life.gd")
const Motion=preload("res://game/actor_motion.gd")
const Evolution=preload("res://game/lineage_advancement.gd")
const TILE := 16
# Ground tiles and collision geometry stay unchanged. Actor presentation only.
const ACTOR_SCALE:=0.80
const CREATURE_SCALE:=0.76
const TORCH_RADIUS := 7.0 * TILE
const TORCH_OFFSET := Vector2(-8, -20)
const CHUNK := 24
const MAX_CACHED_CHUNKS := 16
const VILLAGE := preload("res://assets/world/vila_do_vale.tscn")
const CAVE := preload("res://assets/world/mina_do_breu.tscn")
const Calendar := preload("res://game/world_calendar.gd")
const Visuals := preload("res://game/visuals.gd")
const Lore := preload("res://game/living_rules.gd")
const Living := preload("res://game/living_world.gd")
const Ancestry := preload("res://game/ancestry_rules.gd")
const Rules := preload("res://game/combat_rules.gd")
const AI := preload("res://game/enemy_ai.gd")
const LootRules := preload("res://game/loot_rules.gd")
const Biomes := preload("res://game/biomes.gd")
const SCENERY := Visuals.SCENERY
const ENEMIES := Visuals.MONSTERS
const HERO_PALETTE := Visuals.HEROES
const CONTENT := preload("res://game/content.gd")
const FOG_SHADER := preload("res://assets/game/vale_atmosphere.gdshader")
const BLOOD_SHADER := preload("res://assets/game/organic_blood.gdshader")
const MAX_BLOOD := 32
const SCENERY_NORMAL_PATH := "res://assets/world/visual/scenery_normal.png"
const ENEMY_NORMAL_PATH := "res://assets/world/visual/monsters_normal.png"
const OCCLUDING_TERRAIN := "#HW"
const SHADOW_ROWS := [0, 1, 5, 10, 13, 14]
const FOG_COLOR := {
	"clear": Color("#78888b"), "mist": Color("#9dacaa"), "rain": Color("#839b9d"),
	"coast": Color("#8daeb5"), "cave": Color("#667d9a"), "snow": Color("#9fb6ce"),
	"sand": Color("#ba9872"), "storm": Color("#828fa8"), "ash": Color("#a07b81"),
}
const FOG_DENSITY := {
	"clear": 0.09, "mist": 0.31, "rain": 0.22, "coast": 0.22, "cave": 0.19,
	"snow": 0.22, "sand": 0.24, "storm": 0.25, "ash": 0.27,
}
const PROP_IDS := {"T": 0, "^": 1, "b": 2, "o": 3, "c": 4, "x": 5, "!": 6}
const CLASS_IDS := {"guardian": 0, "scout": 1, "mystic": 2}
const FACING_IDS := {"down": 0, "up": 1, "left": 2, "right": 3}
const ELDER := {"classId": "guardian", "skin": "#bd987b", "hair": "#ad9d90", "tunic": "#775e82"}
const MERCHANT := {"classId": "mystic", "skin": "#c18a62", "hair": "#684934", "tunic": "#997446"}
const DEMO_HERO := {"classId": "guardian", "skin": "#c78662", "hair": "#382a29", "tunic": "#729983"}

var _map_layers: Dictionary = {}
var _map_props: Dictionary = {}
var _map_water: Dictionary = {}
var _map_rects: Dictionary = {}
var _terrain: TileMapLayer
var _overlay: Node2D
var _ground: Node2D
var _chunk_nodes: Dictionary = {}
var _chunk_data: Dictionary = {}
var _visible_chunks: Array[String] = []
var _interactive: Dictionary = {}
var _ground_cache: Dictionary = {}
var _ground_order: Array[String] = []
var _spell_lights:Array[PointLight2D]=[]
var _scene_lights: Array[PointLight2D] = []
var _map_lamps: Dictionary = {}
var _map_id := ""
var _time := 0.0
var _camera := Vector2.ZERO
var _zoom := 1.0
var art_mode: String="modern"
var zoom_index:=1
var _camera_ready:=false
var _landmarks:Array[Dictionary]=[]
var _viewport_size := Vector2.ZERO
var _playfield_rect := Rect2()
var _menu := true
var _art_source: Image
var _hero_textures: Dictionary = {}
var _hero_texture_order: Array[String] = []
var _npc_textures:Dictionary={}
var _npc_order:Array[String]=[]
var _movement: Dictionary = {}
var _motion_cues:Dictionary={}
var _speech_count:=0
var _scenery_anim_count:=0
var _actors: Array[Dictionary] = []
var _state: Dictionary = {}
var _ambient: CanvasModulate
var _hero_light: PointLight2D
var _gate_lights: Array[PointLight2D] = []
var _visible_lamps: Array[Dictionary] = []
var _fog: ColorRect
var _fog_material: ShaderMaterial
var _daylight := 1.0
var _contact_shadow: GradientTexture2D
var _lamp_halo: GradientTexture2D
var _mobile_rendering := OS.has_feature("mobile")
var _safe_rendering := OS.has_feature("android") or bool(ProjectSettings.get_setting("brumavale/safe_mode",false))
var _occluder_bounds: Array[Rect2] = []
var _occluders: Array[LightOccluder2D] = []
var _shadow_anchor := Vector2.INF
var _relief: Dictionary = {}
var _sun: DirectionalLight2D
var _motes: GPUParticles2D
var _blood: Array[Dictionary] = []
var _blood_seen: Dictionary = {}
var _horror := 0.0
var _text_layer:Node2D
var _world_labels:Array=[]
const WORLD_FONT=preload("res://assets/ui/fonts/DejaVuSans.ttf")
var _transition:float=0.0
var _movement_cleanup_at:=0.0


func uses_new_art()->bool:
	return ArtDirection.active(_map_id,art_mode)

func terrain_resolution()->int:
	return 16 if _safe_rendering and (not uses_new_art() or art_mode=="economy") else 32

func chunk_span()->int:
	# High-density artwork in all regions. Smaller chunks bound
	# texture uploads and memory on Android instead of allocating whole maps.
	return 12 if _safe_rendering and terrain_resolution()==32 else CHUNK

func set_art_mode(mode:String)->void:
	if mode not in ArtDirection.MODES or art_mode==mode:return
	art_mode=mode
	_camera_ready=false
	_hero_textures.clear();_hero_texture_order.clear()
	_npc_textures.clear();_npc_order.clear()
	_ground_cache.clear();_ground_order.clear();_chunk_data.clear()
	if is_instance_valid(_overlay) and not _map_id.is_empty():_prepare_map_chunks(_map_id)

func set_zoom_index(value:int)->void:
	zoom_index=clampi(value,0,2)
	_camera_ready=false

func display_avatar_texture(appearance:Dictionary)->Texture2D:
	if art_mode!="classic" and appearance.has("_npcPortrait") and CONTENT.MAPS.has(_map_id):
		var index:=RegionalArt.npc_index(CONTENT.MAPS[_map_id],appearance._npcPortrait,appearance)
		return _npc_texture(index,appearance,0)
	var facing:String=appearance.get("_previewFacing","down")
	return _art_frame(appearance,facing,0,{}) if art_mode!="classic" else _avatar_frame(appearance,facing,0)

func _art_frame(appearance:Dictionary,facing:String,phase:int,worn:Dictionary)->Texture2D:
	var key:="art174:"+JSON.stringify(appearance)+":"+facing+":"+str(phase)
	if _hero_textures.has(key):
		_hero_texture_order.erase(key);_hero_texture_order.append(key)
		return _hero_textures[key]
	var image:=HeroArt.avatar(appearance,facing,phase)
	if image==null:image=ArtDirection.avatar(appearance,facing,phase,{})
	else:image=HeroArt.refine_readability(image)
	while _hero_textures.size()>=(128 if _safe_rendering else 256) and not _hero_texture_order.is_empty():
		_hero_textures.erase(_hero_texture_order.pop_front())
	var texture:=ImageTexture.create_from_image(image)
	_hero_textures[key]=texture
	_hero_texture_order.append(key)
	return texture

func _ready() -> void:
	if _safe_rendering: _mobile_rendering = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_art_source = HERO_PALETTE.get_image()
	_ground = Node2D.new()
	_ground.name = "TerrenoPixelArt"
	_ground.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_ground)
	_overlay = Node2D.new()
	_overlay.name = "PersonagensEEfeitos"
	_overlay.z_index = 1
	add_child(_overlay)
	_overlay.draw.connect(_draw_foreground)
	_text_layer=Node2D.new()
	_text_layer.name="LegendasNitidas"
	_text_layer.z_index=2
	_text_layer.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_text_layer)
	_text_layer.draw.connect(_draw_labels)
	_ambient = CanvasModulate.new()
	_ambient.name = "Atmosfera"
	add_child(_ambient)
	_contact_shadow = _radial_texture(32, PackedColorArray([
		Color(0.032, 0.037, 0.054, 0.75), Color(0.032, 0.037, 0.054, 0.47), Color(0.032, 0.037, 0.054, 0.0),
	]))
	_lamp_halo = _radial_texture(64, PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.28), Color(1, 1, 1, 0)]))
	_create_fog()
	if not _safe_rendering:
		_relief[SCENERY] = _relief_texture(SCENERY, load(SCENERY_NORMAL_PATH))
		_relief[ENEMIES] = _relief_texture(ENEMIES, load(ENEMY_NORMAL_PATH))
	_sun = DirectionalLight2D.new()
	_sun.name = "LuzDirecional"
	_sun.energy = 0.0
	_sun.color = Color("#c4d6e8")
	_sun.height = 0.45
	_sun.rotation_degrees = -35.0
	_sun.shadow_enabled = false # Godot directional shadows are infinite.
	add_child(_sun)
	if not _safe_rendering: _create_motes()
	_hero_light = _new_light(140, Color("#ffe3b0"))
	_configure_light_shadow(_hero_light)
	for i in (0 if _safe_rendering else (2 if _mobile_rendering else 4)):
		_gate_lights.append(_new_light(92, Color("#ffcb7a")))
	for i in (0 if _safe_rendering else (4 if _mobile_rendering else 7)):
		var light := _new_light(90, Color("#ffcb7a"))
		if not _mobile_rendering and i < 2:
			_configure_light_shadow(light)
		_scene_lights.append(light)
	for i in (0 if _safe_rendering else (2 if _mobile_rendering else 3)):
		var light:=_new_light(74,Color.WHITE)
		light.shadow_enabled=false
		_spell_lights.append(light)
	show_menu(0.0)


func show_menu(delta: float = 0.0) -> void:
	if not _menu:
		_movement.clear()
		_clear_blood()
	_menu = true
	var menu_player := {"x": 16, "y": 14, "avatar": DEMO_HERO, "facing": "down"}
	_update_view({"mapId": "village", "player": menu_player}, delta)


func update_world(model, delta: float = 0.0) -> void:
	if _menu:
		_movement.clear()
	_menu = false
	_update_view(model.state, delta)


func tile_at(point: Vector2) -> Vector2i:
	return Vector2i((_overlay.to_local(point) / TILE).floor())


func interaction_tile(point: Vector2) -> Vector2i:
	var world_point := _overlay.to_local(point)
	var tile:=Vector2i((world_point/TILE).floor())
	var player:Dictionary=_state.get("player",{})
	# Exact occupied tiles take precedence over tall overlapping sprites.
	for actor in _actors:
		if actor.kind in ["npc","enemy","feature","resource","loot"] and Vector2i(_at(actor.data))==tile:return tile
	if CONTENT.MAPS.has(_map_id):
		for gate in CONTENT.MAPS[_map_id].exits:
			if Vector2i(gate.x,gate.y)==tile:return tile
	var center:=Vector2(tile*TILE)+Vector2.ONE*TILE*.5
	if not player.is_empty() and (_state.get("targetId")!=null or float(_state.get("cooldowns",{}).get("combat",0))>0):
		if abs(tile.x-int(player.x))+abs(tile.y-int(player.y))==1 and (center-world_point).length()<=TILE*.41 and is_walkable(_map_id,tile.x,tile.y):return tile
	for index in range(_actors.size() - 1, -1, -1):
		var actor: Dictionary = _actors[index]
		var foot: Vector2 = actor.foot
		var hitbox: Rect2
		match actor.kind:
			"npc":
				hitbox = Rect2(foot - Vector2(12, 44), Vector2(24, 47)) if art_mode!="classic" else Rect2(foot - Vector2(9, 36), Vector2(18, 39))
			"feature":
				hitbox = Rect2(foot - Vector2(10, 35), Vector2(20, 38)) if actor.data.get("person",false) else Rect2(foot - Vector2(10, 26), Vector2(20, 29))
			"loot", "resource":
				hitbox = Rect2(foot - Vector2(12, 12), Vector2(24, 16)) if actor.kind=="loot" and actor.data.has("corpseType") else Rect2(foot - Vector2(6, 10), Vector2(12, 13))
			"enemy":
				var boss: bool = actor.data.get("elite",false) or actor.data.get("rare",false) or _is_boss(actor.data.get("type",""))
				var half_width := 22.0 if boss else 15.0
				var height := 38.0 if boss else 29.0
				var new_row:int=ArtDirection.CREATURE_IDS.find(str(actor.data.get("art_type",actor.data.get("type",""))))
				if uses_new_art() and new_row>=0:
					var visual_size:Vector2=ArtDirection.CREATURE_SIZES[new_row]
					half_width=maxf(half_width,visual_size.x*.48)
					height=maxf(height,visual_size.y)
				if uses_new_art() and new_row<0:
					var size:=RegionalArt.enemy_size(str(actor.data.get("type","")),boss)
					half_width=maxf(half_width,size.x*.48)
					height=maxf(height,size.y)
				var scale_factor:=1.0 if uses_new_art() and new_row<0 else _dragon_scale(str(actor.data.get("type","")))
				half_width*=scale_factor
				height*=scale_factor
				hitbox = Rect2(foot - Vector2(half_width, height), Vector2(half_width * 2.0, height + 2.0))
			_:
				continue
		if hitbox.has_point(world_point):
			return Vector2i(_at(actor.data))
	if CONTENT.MAPS.has(_map_id):
		for gate in CONTENT.MAPS[_map_id].exits:
			var foot:=_foot(Vector2(gate.x,gate.y))
			if Rect2(foot-Vector2(6,16),Vector2(12,18)).has_point(world_point):return Vector2i(gate.x,gate.y)
	return tile


func is_walkable(map_id: String, x: int, y: int) -> bool:
	if not CONTENT.MAPS.has(map_id): return false
	var m: Dictionary = CONTENT.MAPS[map_id]
	return x >= 0 and y >= 0 and x < m.width and y < m.height and not CONTENT.BLOCKED_TILES.contains(m.tiles[y][x])


func avatar_texture(appearance: Dictionary) -> Texture2D:
	return _avatar_frame(appearance, "down", 0)


# A logical map no longer requires a full hidden TileMap or full-size
# texture. The camera uses the exact expanded logical grid from Content.
func _layer_for(map_id: String) -> TileMapLayer:
	if not CONTENT.MAPS.has(map_id): return null
	if _map_layers.has(map_id): return _map_layers[map_id]
	var layer := TileMapLayer.new()
	layer.name="Grid_"+map_id
	layer.collision_enabled=false
	layer.hide()
	add_child(layer)
	_map_layers[map_id]=layer
	var m: Dictionary=CONTENT.MAPS[map_id]
	_map_rects[map_id]=Rect2i(0,0,m.width,m.height)
	return layer


func _prepare_map_chunks(id: String) -> void:
	_clear_blood()
	for sprite in _chunk_nodes.values():
		sprite.free()
	_chunk_nodes.clear()
	_visible_chunks.clear()
	if _safe_rendering:
		# No cross-region textures or inactive grid nodes on Android.
		_ground_cache.clear()
		_ground_order.clear()
		_chunk_data.clear()
		for key in _map_layers.keys():
			if key!=id:
				_map_layers[key].free()
				_map_layers.erase(key)
				_map_rects.erase(key)
	_interactive.clear()
	var content: Dictionary=CONTENT.MAPS[id]
	_landmarks.clear()
	if uses_new_art():_landmarks=ArtDirection.buildings(content).filter(func(site):return not site.get("flat",false))
	_interactive[Vector2i(content.start.x,content.start.y)]=true
	for entries in [content.npcs,content.enemies,content.exits,content.get("features",[]),content.get("resources",[])]:
		for entity in entries: _interactive[Vector2i(entity.x,entity.y)]=true
	_map_props.clear()
	_map_water.clear()
	_map_lamps.clear()
	_occluder_bounds.clear()
	_shadow_anchor = Vector2.INF


func _chunk_key(id: String, cell: Vector2i) -> String:
	return "%s:%d,%d" % [id,cell.x,cell.y]


func _make_chunk(id: String, cell: Vector2i) -> Dictionary:
	var m: Dictionary=CONTENT.MAPS[id]
	var span:=chunk_span()
	var pos:=cell*span
	var rect:=Rect2i(pos,Vector2i(mini(span,m.width-pos.x),mini(span,m.height-pos.y)))
	var density:=terrain_resolution()
	var terrain_image:Image = Visuals.terrain_image(m,rect,density,uses_new_art())
	if uses_new_art():terrain_image.adjust_bcs(.94,.94,.82)
	var texture:=ImageTexture.create_from_image(terrain_image)
	var props: Array[Dictionary]=[]
	var water: Array[Vector2i]=[]
	var lamps: Array[Dictionary]=[]
	for y in range(rect.position.y,rect.end.y):
		for x in range(rect.position.x,rect.end.x):
			var tile:=Vector2i(x,y)
			var token: String=m.tiles[y][x]
			if PROP_IDS.has(token) and not m.get("roadside_lodges",{}).has(tile):
				props.append({"kind":"prop","token":token,"foot":_foot(Vector2(tile)),"seed":_seed(tile)})
			elif token=="~": water.append(tile)
			if token=="!" or token=="D" or (token=="c" and _seed(tile)%3==0): lamps.append({"cell":tile,"cold":token=="c"})
			if uses_new_art() and m.get("roadside_lodges",{}).has(tile):
				props.append({"kind":"lodge","foot":_foot(Vector2(tile)),"seed":_seed(tile)})
			var decor: String="" if m.get("roadside_lodges",{}).has(tile) else Visuals.wall_decor(m,x,y)
			if not decor.is_empty() and (not uses_new_art() or _seed(tile)%3==0):
				props.append({"kind":"prop","token":decor,"foot":_foot(Vector2(tile)),"seed":_seed(tile)})
				lamps.append({"cell":tile,"cold":decor=="c"})
			var detail: int=-1 if _interactive.has(tile) else Visuals.detail_row(m,x,y)
			if uses_new_art() and (token in ["H","W","D"] or (detail>=0 and id!="village" and _seed(tile)%3!=0)):detail=-1
			if uses_new_art() and not RegionalArt.original(m) and detail<0 and not _interactive.has(tile) and token in [",","*"] and _seed(tile)%31==0:detail=8
			if uses_new_art() and id=="village" and token=="F" and not _interactive.has(tile):
				if tile==Vector2i(6,12):detail=10
				elif tile==Vector2i(19,12):detail=13
			if detail>=0:
				props.append({"kind":"detail","row":detail,"foot":_foot(Vector2(tile)),"seed":_seed(tile)})
				if detail==7 or detail==12: lamps.append({"cell":tile,"cold":detail==12})
	return {"texture":texture,"rect":rect,"density":density,"props":props,"water":water,"lamps":lamps,"occluders":[] if _safe_rendering else _terrain_occluders(m,rect)}


func _terrain_occluders(map: Dictionary, rect: Rect2i) -> Array[Rect2]:
	var bounds: Array[Rect2] = []
	for y in range(rect.position.y, rect.end.y):
		var run_start := -1
		for x in range(rect.position.x, rect.end.x + 1):
			var tile := Visuals.token(map, x, y) if x < rect.end.x else "."
			if tile in ["T", "^"]:
				bounds.append(Rect2(x * TILE + 5, y * TILE + 8, 6, 7))
			if not tile.is_empty() and tile in OCCLUDING_TERRAIN:
				if run_start < 0:
					run_start = x
			elif run_start >= 0:
				bounds.append(Rect2(run_start * TILE + 1, y * TILE + 4, (x - run_start) * TILE - 2, 10))
				run_start = -1
	return bounds


func _update_ground_chunks() -> void:
	var map: Dictionary=CONTENT.MAPS[_map_id]
	# Include nearby scenery overhangs; at mobile zoom this is normally 4–9
	# textures. Keep a bounded LRU of recently viewed chunks across maps.
	var view:=Rect2(_camera,_visible_playfield().size/_zoom).grow(48.0)
	var span:=chunk_span()
	var first:=Vector2i((view.position/(TILE*span)).floor()).max(Vector2i.ZERO)
	var last:=Vector2i((view.end/(TILE*span)).floor()).min(Vector2i((map.width-1)/span,(map.height-1)/span))
	var wanted: Array[String]=[]
	for cy in range(first.y,last.y+1):
		for cx in range(first.x,last.x+1):
			wanted.append(_chunk_key(_map_id,Vector2i(cx,cy)))
	if wanted==_visible_chunks: return
	for key in _chunk_nodes.keys():
		if key not in wanted:
			_chunk_nodes[key].free()
			_chunk_nodes.erase(key)
	# Evict before allocation, not only once every new texture exists.
	if _safe_rendering:
		var missing:=0
		for key in wanted:
			if not _chunk_data.has(key):missing+=1
		for key in _ground_order.duplicate():
			if _ground_order.size()+missing<=maxi(8,wanted.size()):break
			if key not in wanted:_drop_chunk(key)
	var props: Array[Dictionary]=[]
	var water: Array[Vector2i]=[]
	var lamps: Array[Dictionary]=[]
	_occluder_bounds.clear()
	_shadow_anchor = Vector2.INF
	for cy in range(first.y,last.y+1):
		for cx in range(first.x,last.x+1):
			var cell:=Vector2i(cx,cy)
			var key:=_chunk_key(_map_id,cell)
			if not _chunk_data.has(key):
				_chunk_data[key]=_make_chunk(_map_id,cell)
				_ground_cache[key]=_chunk_data[key].texture
			_ground_order.erase(key)
			_ground_order.append(key)
			var data: Dictionary=_chunk_data[key]
			if not _chunk_nodes.has(key):
				var sprite:=Sprite2D.new()
				sprite.centered=false
				sprite.texture=data.texture
				sprite.position=Vector2(data.rect.position*32)
				sprite.scale=Vector2.ONE*(32.0/float(data.density))
				_ground.add_child(sprite)
				_chunk_nodes[key]=sprite
			props.append_array(data.props)
			water.append_array(data.water)
			lamps.append_array(data.lamps)
			_occluder_bounds.append_array(data.occluders)
	_visible_chunks=wanted
	_map_props[_map_id]=props
	_map_water[_map_id]=water
	_map_lamps[_map_id]=lamps
	while _ground_order.size()>maxi(8 if _safe_rendering else MAX_CACHED_CHUNKS,wanted.size()):
		_drop_chunk(_ground_order.front())


func _drop_chunk(key:String)->void:
	_ground_order.erase(key)
	_ground_cache.erase(key)
	_chunk_data.erase(key)


func trim_runtime_caches()->void:
	# Only unreferenced/reproducible caches, never live terrain or models.
	for key in _ground_order.duplicate():
		if key not in _visible_chunks:_drop_chunk(key)
	_hero_textures.clear()
	_hero_texture_order.clear()
	_npc_textures.clear()
	_npc_order.clear()
	_movement.clear()
	_motion_cues.clear()
	Visuals.trim_caches()


func _update_view(new_state: Dictionary, delta: float) -> void:
	if not is_instance_valid(_overlay):
		return
	_state = new_state
	_motion_cues=Motion.effect_index(_state.get("effects",[]))
	_time += maxf(0.0, delta)
	var next_map := str(_state.get("mapId", "village"))
	if _map_id != next_map:
		_transition=0.32 if not _map_id.is_empty() and delta>0 and not _menu else 0.0
		if is_instance_valid(_terrain):
			_terrain.hide()
		_terrain = _layer_for(next_map)
		_map_id = next_map
		_camera_ready=false
		_movement.clear()
		_terrain.hide()
		_prepare_map_chunks(next_map)
		_ground.modulate = Visuals.regional_tint(CONTENT.MAPS[next_map])
		queue_redraw()
	_transition=maxf(0,_transition-maxf(0,delta)) if delta>0 else 0.0
	var player: Dictionary = _state.get("player", {})
	var hero_position := _position("hero", player)
	_update_camera(hero_position,delta)
	_update_ground_chunks()
	_rebuild_actors(player, hero_position)
	if _time>=_movement_cleanup_at:
		_movement_cleanup_at=_time+5.0
		for key in _movement.keys():
			if _time-float(_movement[key].get("seen",0))>10.0:_movement.erase(key)
	var weather: String = Calendar.weather(CONTENT.MAPS[_map_id],player)
	_update_lighting(player, hero_position, weather)
	_update_light_occluders(_foot(hero_position))
	_update_fog(_foot(hero_position), weather)
	_update_blood()
	_update_motes(_foot(hero_position), weather)
	_overlay.queue_redraw()


func _update_camera(hero_position: Vector2,delta:float=0.0) -> void:
	var visible := _visible_playfield()
	var viewport_size := visible.size
	if viewport_size != _viewport_size:
		_camera_ready=false
		_shadow_anchor = Vector2.INF
		_viewport_size = viewport_size
		queue_redraw()
	var bounds: Rect2i = _map_rects[_map_id]
	var map_size := Vector2(bounds.size * TILE)
	var map_origin := Vector2(bounds.position * TILE)
	_zoom = clampf(maxf(viewport_size.x / 475.0, viewport_size.y / map_size.y), 1.95, 2.85)*float(ArtDirection.ZOOM_FACTORS[zoom_index])
	var world_size := viewport_size / _zoom
	var focus := _foot(hero_position)
	if _menu:
		focus = _foot(Vector2(11.0 if viewport_size.x > 720.0 else 14.0, 12.0))
	var focus_fraction := Vector2(0.5,0.60 if not _menu and viewport_size.y < 330.0 else 0.5)
	var top_left := focus - world_size * focus_fraction
	if _menu and viewport_size.x > 720.0:
		top_left.x = maxf(top_left.x, map_origin.x - 82.0)
	else:
		top_left.x = _camera_axis(top_left.x, map_origin.x, map_size.x, world_size.x)
	top_left.y = _camera_axis(top_left.y, map_origin.y, map_size.y, world_size.y)
	# The logical grid is unchanged. Camera easing follows interpolated walking,
	# snaps after transfers and keeps touch conversion on the same transform.
	if _camera_ready and delta>0 and art_mode!="classic":
		top_left=_camera.lerp(top_left,1.0-exp(-minf(delta,.15)*17.0))
	_camera = top_left.round()
	_camera_ready=true
	var offset := (visible.position-_camera * _zoom).round()
	var zoom_scale := Vector2(_zoom, _zoom)
	_terrain.position = offset
	_terrain.scale = zoom_scale
	_ground.position = offset
	_ground.scale = zoom_scale*0.5
	_overlay.position = offset
	_overlay.scale = zoom_scale


func _camera_axis(desired: float, start: float, extent: float, visible_extent: float) -> float:
	if visible_extent >= extent:
		return start + (extent - visible_extent) / 2.0
	return clampf(desired, start, start + extent - visible_extent)


var _nearest_npc_id:String=""
func _rebuild_actors(player: Dictionary, hero_position: Vector2) -> void:
	_actors.clear()
	_nearest_npc_id=""
	var closest_distance:=INF
	var view_rect := Rect2(_camera, _visible_playfield().size / _zoom).grow(64.0 if uses_new_art() else 43.0)
	for landmark in _landmarks:
		if view_rect.intersects(landmark.rect):_actors.append(landmark)
	for prop in _map_props[_map_id]:
		if view_rect.has_point(prop.foot):
			_actors.append(prop)
	for npc in _state.get("npcs",CONTENT.MAPS[_map_id].npcs):
		if not view_rect.has_point(_foot(_at(npc))): continue
		var distance:=hero_position.distance_to(_at(npc))
		if distance<closest_distance:closest_distance=distance;_nearest_npc_id=str(npc.id)
		var key:String="npc:"+str(npc.id)
		_actors.append({"kind":"npc","foot":_foot(_position(key,npc)),"data":npc,"frame":_walk_phase(key),"motion_key":key})
	for feature in CONTENT.MAPS[_map_id].get("features",[])+_state.get("adventureSites",[])+_state.get("legendarySites",[])+_state.get("trialSites",[]):
		if view_rect.has_point(_foot(_at(feature))):
			_actors.append({"kind":"feature","foot":_foot(_at(feature)),"data":feature})
	for resource in CONTENT.MAPS[_map_id].get("resources",[]):
		if view_rect.has_point(_foot(_at(resource))):
			_actors.append({"kind":"resource","foot":_foot(_at(resource)),"data":resource})
	for guest in _state.get("party",[]):
		var key: String = "party:"+str(guest.get("peer",0))
		_actors.append({"kind":"guest","foot":_foot(_position(key,guest)),"data":guest,"frame":_walk_phase(key),"motion_key":key})
	for summon in _state.get("summons",{}).values():
		if view_rect.has_point(_foot(_at(summon))):
			var key:String=summon.id
			_actors.append({"kind":"summon","foot":_foot(_position(key,summon)),"data":summon,"frame":_walk_phase(key),"motion_key":key})
	var ally:Dictionary=_state.get("ally",{})
	if not ally.is_empty() and view_rect.has_point(_foot(_at(ally))):
		var key:String="ally:"+str(ally.id)
		_actors.append({"kind":"ally","foot":_foot(_position(key,ally)),"data":ally,"frame":_walk_phase(key),"motion_key":key})
	var fallen_count:=0
	for e in _state.get("effects",[]):
		if not e.has("fallenType") or float(e.ttl)<.30 or not view_rect.has_point(_foot(_at(e))):continue
		if fallen_count>=(8 if _safe_rendering else 16):break
		_actors.append({"kind":"fallen","foot":_foot(_at(e))-Vector2(0,1.5),"data":e})
		fallen_count+=1
	for loot in _state.get("loot", []):
		if not view_rect.has_point(_foot(_at(loot))): continue
		_actors.append({"kind": "loot", "foot": _foot(_at(loot)) - Vector2(0, 1), "data": loot})
	if not player.is_empty():
		_actors.append({"kind": "hero", "foot": _foot(hero_position), "frame": _walk_phase("hero"), "motion_key":"hero", "data": player})
	for enemy in _state.get("enemies", []):
		if not enemy.get("alive", true) or enemy.get("hp", 0) <= 0 or not view_rect.has_point(_foot(_at(enemy))):
			continue
		var key := "enemy:" + str(enemy.get("id", ""))
		var position := _position(key, enemy)
		_actors.append({"kind": "enemy", "foot": _foot(position), "frame": _walk_phase(key), "motion_key":key, "data": enemy})
	_actors.sort_custom(func(first: Dictionary, second: Dictionary) -> bool: return first.foot.y < second.foot.y)


func _at(actor: Dictionary) -> Vector2:
	return Vector2(float(actor.get("x", 0)), float(actor.get("y", 0)))


func _foot(at: Vector2) -> Vector2:
	return (at * TILE + Vector2(8, 14)).round()


func _seed(cell: Vector2i) -> int:
	return absi(cell.x * 47 + cell.y * 83 + cell.x * cell.y * 17)


func _position(key: String, actor: Dictionary) -> Vector2:
	var destination := _at(actor)
	if not _movement.has(key):
		_movement[key] = {"tile": destination, "from": destination, "since": _time - Motion.TRAVEL_TIME}
	var move: Dictionary = _movement[key]
	move.seen=_time
	if move.tile != destination:
		var stride: Vector2 = destination - move.tile
		var current:=Motion.travel(move,_time)
		# Teleports and map loads must snap, never glide across blocked tiles.
		move.from = current if absf(stride.x)+absf(stride.y)==1.0 and current.distance_to(destination)<=1.5 else destination
		move.tile = destination
		move.since = _time
		move.step=1+(int(destination.x)+int(destination.y))%2
	return Motion.travel(move,_time)


func _walk_phase(key: String) -> int:
	var move: Dictionary = _movement.get(key, {})
	var progress:=Motion.travel_progress(move,_time)
	if progress>=1.0:return 0
	# Foot changes on alternate squares; passing pose softens the stop.
	return int(move.get("step",1)) if progress<.85 else 0


func _pose(actor:Dictionary,key:String,frame:int,enemy:bool=false)->Dictionary:
	return Motion.sample(actor,key,_time,Motion.travel_progress(_movement.get(key,{}),_time),frame,_motion_cues,enemy)


func _motion_feedback(foot:Vector2,pose:Dictionary,tint:Color)->void:
	# Draw a few pixel-scale accents, not extra particles, nodes or lights.
	var gesture:float=pose.gesture
	if pose.action in ["cast","heal"] and gesture>.10:
		var hue:=Color("#a9eaba") if pose.action=="heal" else tint
		var center:=foot+Vector2(0,-4)
		_overlay.draw_arc(center,7.0+gesture*4,0,TAU,16,Color(hue,gesture*.65),1)
		for i in (3 if _safe_rendering else 5):
			var angle:=i*TAU/(3 if _safe_rendering else 5)+_time*2.0
			var point:Vector2=(center+Vector2.from_angle(angle)*6-Vector2(0,gesture*13)).round()
			_overlay.draw_rect(Rect2(point,Vector2(1.5,1.5)),Color(hue,gesture*.85))
	elif pose.charge>.05:
		var value:float=pose.charge
		_overlay.draw_arc(foot-Vector2(0,14),4+value*3,-PI*.8,PI*.8,10,Color(tint,.35+value*.35),1)
	elif pose.progress<.76 and pose.progress>.3 and pose.action.is_empty():
		var drift:Vector2=-pose.facing*(3+pose.progress*3)
		for i in 2:
			var point:Vector2=(foot+drift+pose.facing.orthogonal()*(i*3-1)).round()
			_overlay.draw_rect(Rect2(point,Vector2.ONE),Color(.66,.60,.48,(1.0-pose.progress)*.5))


func _avatar_frame(appearance: Dictionary, facing: String, phase: int) -> Texture2D:
	if str(appearance.get("gender","legacy")) in ["male","female"]:
		var key:String="classic-body:"+JSON.stringify(appearance)+":"+facing+":"+str(phase)
		if _hero_textures.has(key):return _hero_textures[key]
		var frame:Image=HeroArt.avatar(appearance,facing,phase)
		if frame!=null:
			frame.resize(48,56,Image.INTERPOLATE_NEAREST)
			while _hero_textures.size()>=(128 if _safe_rendering else 256) and not _hero_texture_order.is_empty():_hero_textures.erase(_hero_texture_order.pop_front())
			var texture:=ImageTexture.create_from_image(frame)
			_hero_textures[key]=texture
			_hero_texture_order.append(key)
			return texture
	var class_index := int(CLASS_IDS.get(appearance.get("classId", "guardian"), 0))
	var direction := int(FACING_IDS.get(facing, 0))
	var hair := _color(appearance.get("hair", "#382a29"), Color("#382a29"))
	var skin := _color(appearance.get("skin", "#c78662"), Color("#c78662"))
	var tunic := _color(appearance.get("tunic", "#4c8a77"), Color("#4c8a77"))
	var ancestry: String=Lore.race_id(appearance)
	var style: String = str(appearance.get("hairStyle","classic"))
	var detail: String = str(appearance.get("detail","none"))
	var accent := _color(appearance.get("accent","#c69a62"),Color("#c69a62"))
	var eyes := _color(appearance.get("eyes","#b5c9b5"),Color("#b5c9b5"))
	var heritage:String=str(appearance.get("heritage","0"))
	var body_type:String=str(appearance.get("bodyType","1"))
	var outfit:String=str(appearance.get("outfit","adventurer"))
	var cache_key := "%d/%d/%d/%s/%s/%s/%s/%s/%s/%s/%s/%s/%s/%s" % [class_index, direction, phase, hair.to_html(), skin.to_html(), tunic.to_html(),ancestry,style,detail,accent.to_html(),eyes.to_html(),heritage,body_type,outfit]
	if _hero_textures.has(cache_key):
		_hero_texture_order.erase(cache_key)
		_hero_texture_order.append(cache_key)
		return _hero_textures[cache_key]
	if _art_source == null:
		_art_source = HERO_PALETTE.get_image()
	var image := _art_source.get_region(Rect2i((direction * 3 + phase) * 48, class_index * 56, 48, 56))
	for y in image.get_height():
		for x in image.get_width():
			var pixel := image.get_pixel(x, y)
			if pixel.a == 0.0:
				continue
			var index := Vector2i(x, y)
			if pixel.r > 0.2 and pixel.g == 0.0 and pixel.b == 0.0:
				if style=="bald" or (style=="cropped" and y>=11):
					image.set_pixelv(index,_tint(skin,pixel.r*0.85+0.15))
				else:
					image.set_pixelv(index, _tint(hair, pixel.r))
			elif pixel.g > 0.2 and pixel.r == 0.0 and pixel.b == 0.0:
				image.set_pixelv(index, _tint(skin, pixel.g))
			elif pixel.b > 0.2 and pixel.r == 0.0 and pixel.g == 0.0:
				image.set_pixelv(index, _tint(tunic, pixel.b))
			elif y>=23 and pixel.r>0.46 and pixel.g>0.28 and pixel.r>pixel.g and pixel.g>pixel.b*1.2 and pixel.b<0.45:
				image.set_pixelv(index,_tint(accent,maxf(0.45,pixel.r)))
	# Full directional cosmetics. Face details face the camera only when visible.
	var dark_hair:=hair.darkened(0.53)
	var mid_hair:=hair.darkened(0.15)
	if style=="long" or style=="braid":
		var side: int = -1 if direction!=3 else 1
		for y in range(13,26 if style=="long" else 30):
			var width: int = 5-maxi(0,(y-21)/3)
			var x: int = 24+side*(8+(y-13)/5)-width/2
			image.fill_rect(Rect2i(x,y,width,1),dark_hair)
			image.fill_rect(Rect2i(x+1,y,maxi(1,width-2),1),mid_hair if y%4!=0 else hair.lightened(0.18))
		if style=="braid":
			image.fill_rect(Rect2i(24+side*11-1,27,3,2),accent)
	if direction==0:
		for x in [21,29]:
			image.set_pixel(x,13,eyes)
			image.set_pixel(x,14,eyes.darkened(0.36))
		if detail=="beard":
			for y in range(16,21):
				var inset:=maxi(0,y-17)
				image.fill_rect(Rect2i(17+inset,y,15-inset*2,1),mid_hair)
			image.fill_rect(Rect2i(22,16,5,1),dark_hair)
		elif detail=="scar":
			for i in 5: image.set_pixel(29+i/2,12+i,skin.darkened(0.52))
		elif detail=="circlet":
			image.fill_rect(Rect2i(16,9,17,2),accent.darkened(0.25))
			image.fill_rect(Rect2i(17,9,15,1),accent.lightened(0.3))
			image.fill_rect(Rect2i(23,10,3,3),accent)
	if detail=="cloak":
		for y in range(23,45):
			var spread: int=mini(5,(y-23)/4)
			for side in [-1,1]:
				var x: int=24+side*(12+spread)-2
				image.fill_rect(Rect2i(x,y,4,1),accent.darkened(0.55))
				image.set_pixel(x+1,y,accent.darkened(0.24))
	# Original racial motifs follow the existing pixel silhouette and palette.
	var pigment: Color=Color(Living.RACES[ancestry].color)
	match ancestry:
		"sylvan":
			for sign_x in [-1,1]:
				for i in 4:
					image.fill_rect(Rect2i(24+sign_x*(9+i)-1,13-i,2,3),skin.darkened(.2))
				image.set_pixel(24+sign_x*12,10,pigment)
		"forgekin":
			image.fill_rect(Rect2i(15,11,18,2),Color("#796749"))
			image.fill_rect(Rect2i(16,11,16,1),pigment)
			image.fill_rect(Rect2i(23,12,2,3),pigment)
		"veiled":
			for side in [-1,1]:
				for i in 5:
					image.fill_rect(Rect2i(24+side*(7+i)-1,8-i,2,3),Color("#483a60"))
				image.set_pixel(24+side*11,4,pigment)
		"tideborn":
			for side in [-1,1]:
				for i in 4:
					image.fill_rect(Rect2i(24+side*(9+i)-1,14+i,2,2),pigment.darkened(float(i)*.12))
		"astral":
			for i in 5:
				image.set_pixel(22+i,8+absi(i-2),pigment)
			image.fill_rect(Rect2i(23,7,2,4),Color("#fff2b8"))
		"orc","goblin","troll":
			for side in [-1,1]:
				for i in (4 if ancestry=="troll" else (5 if ancestry=="goblin" else 3)):
					image.fill_rect(Rect2i(24+side*(9+i)-1,13-i,2,2),skin.darkened(.22))
				if direction==0 and ancestry!="goblin":
					image.fill_rect(Rect2i(24+side*5,16,2,5 if ancestry=="troll" else 3),Color("#d9d3ad"))
		"undead":
			if direction==0:
				for side in [-1,1]:
					image.fill_rect(Rect2i(24+side*4-1,12,3,3),Color("#33303c"))
					image.set_pixel(24+side*4,13,pigment)
				for x in [20,23,26]: image.fill_rect(Rect2i(x,18,1,3),Color("#55505a"))
		"dragonkin","demon":
			for side in [-1,1]:
				for i in 5:
					image.fill_rect(Rect2i(24+side*(8+i)-1,8-i,2,3),pigment.darkened(.42 if ancestry=="demon" else .18))
				image.set_pixel(24+side*12,4,pigment.lightened(.25))
			if direction==0 and ancestry=="dragonkin":
				for x in [18,21,26,29]: image.fill_rect(Rect2i(x,16,2,2),skin.darkened(.3))
	# Civilian silhouettes are made from the same pixel palette, but wear clothing
	# rather than adventurer armor. Role-specific aprons, coats and tunics.
	if outfit!="adventurer" and outfit!="guard":
		_civilian_clothes(image,outfit,tunic,accent,skin,direction,phase)
	# Make the face and head anatomy visibly distinct at the actual game scale.
	if direction==0:
		match ancestry:
			"dragonkin":
				for y in range(15,20):
					image.fill_rect(Rect2i(15+(y-15)/2,y,18-(y-15),1),skin.darkened(.28))
				image.fill_rect(Rect2i(18,16,13,2),skin.lightened(.27))
				for x in [20,27]:image.set_pixel(x,18,skin.darkened(.6))
				image.fill_rect(Rect2i(21,20,8,1),skin.darkened(.65))
			"demon":
				for side in [-1,1]:
					for i in 5:image.fill_rect(Rect2i(24+side*(10+i)-1,7-i,2,3),pigment.darkened(.5))
				image.fill_rect(Rect2i(19,12,3,2),Color("#f4aa75"))
				image.fill_rect(Rect2i(27,12,3,2),Color("#f4aa75"))
			"forgekin":
				for side in [-1,1]:
					image.fill_rect(Rect2i(24+side*9-2,14,4,7),skin.darkened(.3))
					image.fill_rect(Rect2i(24+side*9-1,14,2,4),skin.lightened(.22))
				image.fill_rect(Rect2i(18,20,12,2),skin.darkened(.40))
			"tideborn":
				for side in [-1,1]:
					for i in 5:image.fill_rect(Rect2i(24+side*(10+i)-1,11+i,2,3),skin.lightened(.16))
					image.fill_rect(Rect2i(24+side*7-1,16,2,3),skin.darkened(.4))
			"veiled":
				for y in range(8,20):
					for side in [-1,1]:image.fill_rect(Rect2i(24+side*(10-(y-8)/5)-2,y,4,1),pigment.darkened(.58))
				image.fill_rect(Rect2i(16,17,17,4),pigment.darkened(.47))
			"astral":
				for x in [20,28]:
					image.fill_rect(Rect2i(x,12,3,2),Color("#f3e6b7"))
				for y in [15,18]:image.set_pixel(24,y,pigment.lightened(.5))
			"undead":
				image.fill_rect(Rect2i(19,19,11,3),skin.darkened(.25))
				for x in [20,23,26,29]:image.fill_rect(Rect2i(x,19,1,2),skin.darkened(.55))
			"goblin":
				image.fill_rect(Rect2i(22,14,5,4),skin.lightened(.20))
			"troll":
				image.fill_rect(Rect2i(17,18,15,3),skin.darkened(.24))
				for x in [18,28]:image.fill_rect(Rect2i(x,16,3,6),Color("#cbbf9b"))
	# Racial anatomy is distinct even with identical clothes and weapons.
	match ancestry:
		"forgekin":
			for y in range(23,32,3):
				for side in [-1,1]: image.fill_rect(Rect2i(24+side*10,y,3,1),skin.darkened(.45))
		"tideborn":
			for side in [-1,1]:
				for i in 5:image.fill_rect(Rect2i(24+side*(10+i/2),20+i*2,2,1),pigment)
		"undead":
			for y in [24,27,30]:
				for side in [-1,1]:image.fill_rect(Rect2i(24+side*4-2,y,4,1),skin.lightened(.15))
		"dragonkin","demon":
			var tail_side:int=1 if direction!=2 else -1
			for i in 8:
				var x:int=24+tail_side*(8+i)
				var y:int=43-i/2
				image.fill_rect(Rect2i(x,y,3,2),skin.darkened(.2))
			if ancestry=="dragonkin":
				for y in range(22,35,3):
					for x in [17,27]: image.fill_rect(Rect2i(x,y,3,2),skin.lightened(.19))
		"astral":
			for p in [Vector2i(16,19),Vector2i(32,19),Vector2i(24,5)]:image.set_pixelv(p,pigment.lightened(.25))
		"orc","troll":
			for side in [-1,1]:image.fill_rect(Rect2i(24+side*12-1,23,3,4),skin.darkened(.2))
	if heritage=="1":
		for side in [-1,1]:
			image.fill_rect(Rect2i(24+side*8-1,9,2,2),pigment.lightened(.2))
			image.fill_rect(Rect2i(24+side*7,25,2,4),accent)
		if ancestry in ["dragonkin","demon","orc","troll"]:
			for side in [-1,1]:
				image.fill_rect(Rect2i(24+side*13-1,4,2,4),pigment.darkened(.2))
				image.set_pixel(24+side*14,3,pigment.lightened(.3))
	elif heritage=="2":
		for y in [11,14,26,29]:
			image.fill_rect(Rect2i(23,y,2,2),pigment.lightened(.42))
		for side in [-1,1]:image.fill_rect(Rect2i(24+side*9-1,26,3,2),accent)
	# Nearest-neighbour scaling inside the original frame keeps collision,
	# pixel snapping, animation alignment and class sprites intact.
	var anatomy:Vector2i={"goblin":Vector2i(39,43),"forgekin":Vector2i(54,49),"orc":Vector2i(55,56),"troll":Vector2i(56,58),"sylvan":Vector2i(43,56),"undead":Vector2i(43,55),"dragonkin":Vector2i(52,56),"demon":Vector2i(47,56),"tideborn":Vector2i(45,55),"veiled":Vector2i(44,54),"astral":Vector2i(45,56)}.get(ancestry,Vector2i(48,56))
	if body_type=="0":anatomy=Vector2i(anatomy.x-4,anatomy.y-2)
	elif body_type=="2":anatomy=Vector2i(anatomy.x+4,anatomy.y+1)
	if anatomy!=Vector2i(48,56):
		image.resize(anatomy.x,anatomy.y,Image.INTERPOLATE_NEAREST)
		var frame:=Image.create(48,56,false,Image.FORMAT_RGBA8)
		var cut:=Vector2i(maxi(0,(anatomy.x-48)/2),maxi(0,anatomy.y-56))
		var span:=Vector2i(mini(anatomy.x,48),mini(anatomy.y,56))
		frame.blit_rect(image,Rect2i(cut,span),Vector2i(maxi(0,(48-span.x)/2),56-span.y))
		image=frame
	while _hero_textures.size() >= (128 if _safe_rendering else 512) and not _hero_texture_order.is_empty():
		_hero_textures.erase(_hero_texture_order.pop_front())
	var texture := ImageTexture.create_from_image(image)
	_hero_textures[cache_key] = texture
	_hero_texture_order.append(cache_key)
	return texture


func _civilian_clothes(image:Image,outfit:String,cloth:Color,trim:Color,skin:Color,direction:int,phase:int)->void:
	# Body aligned with original 48×56 feet and head. No texture filtering.
	image.fill_rect(Rect2i(0,22,48,34),Color.TRANSPARENT)
	var dark:=cloth.darkened(.53)
	var mid:=cloth.darkened(.19)
	var light:=cloth.lightened(.2)
	var shoe:=Color("#3d3432")
	# Boots and legs, alternating stride for future moving residents.
	for side in [-1,1]:
		var x:int=24+side*5-3
		var y:int=48+side*(0 if phase==0 else (2 if phase==1 else -2))
		image.fill_rect(Rect2i(x,39,6,y-39),dark)
		image.fill_rect(Rect2i(x,y,7,3),shoe)
		image.fill_rect(Rect2i(x+1,y,5,1),shoe.lightened(.28))
	for side in [-1,1]:
		var x:int=24+side*10-3
		var swing:int=side*(0 if phase==0 else (-2 if phase==1 else 2))
		image.fill_rect(Rect2i(x,24,6,13+swing),dark)
		image.fill_rect(Rect2i(x+1,25,4,10+swing),mid)
		image.fill_rect(Rect2i(x+1,25,2,7+swing),light.darkened(.1))
		image.fill_rect(Rect2i(x+1,33+swing,4,2),trim.darkened(.3))
		image.fill_rect(Rect2i(x+1,35+swing,4,4),skin.darkened(.22))
		image.fill_rect(Rect2i(x+2,35+swing,2,2),skin.lightened(.15))
	for y in range(22,43 if outfit not in ["robe","merchant"] else 48):
		var width:int=16+maxi(0,y-36)/2
		if outfit=="robe":width+=maxi(0,y-29)/2
		image.fill_rect(Rect2i(24-width/2,y,width,1),dark)
		image.fill_rect(Rect2i(25-width/2,y,width-2,1),cloth)
		# Woven cloth folds follow the silhouette rather than horizontal stripes.
		var fold:=23+(y-22)/7
		image.set_pixel(fold,y,mid)
		if y>25 and y<41: image.set_pixel(27+(y-25)/8,y,light.darkened(.12))
		if y%5==0: image.set_pixel(26-width/2,y,light)
	image.fill_rect(Rect2i(20,22,9,2),trim.darkened(.3))
	image.fill_rect(Rect2i(17,33,14,3),trim.darkened(.38))
	image.fill_rect(Rect2i(23,33,3,3),trim.lightened(.2))
	match outfit:
		"artisan":
			image.fill_rect(Rect2i(19,27,11,17),trim.darkened(.5))
			image.fill_rect(Rect2i(20,28,9,16),Color("#70513e"))
			image.fill_rect(Rect2i(20,26,2,4),trim)
			image.fill_rect(Rect2i(27,26,2,4),trim)
			image.fill_rect(Rect2i(21,38,7,4),Color("#9c7959"))
			image.fill_rect(Rect2i(21,29,1,9),Color("#a48360"))
			image.fill_rect(Rect2i(27,29,1,9),Color("#49382d"))
			image.fill_rect(Rect2i(22,39,5,1),Color("#4f3c30"))
		"merchant":
			for y in range(24,46):image.fill_rect(Rect2i(23,y,2,1),trim)
			for side in [-1,1]:image.fill_rect(Rect2i(24+side*6-1,29,3,6),light)
			image.fill_rect(Rect2i(31,36,5,6),trim.darkened(.3))
		"robe":
			image.fill_rect(Rect2i(22,24,4,5),trim.lightened(.17))
			for x in [18,29]:image.fill_rect(Rect2i(x,26,2,18),trim.darkened(.15))
			image.fill_rect(Rect2i(18,45,13,2),trim)
		"sailor":
			for y in [26,29,39]:image.fill_rect(Rect2i(17,y,14,1),light)
			image.fill_rect(Rect2i(17,23,14,3),trim.darkened(.28))
		_:
			image.fill_rect(Rect2i(20,25,8,2),light)
			image.fill_rect(Rect2i(25,27,2,5),trim)
	if direction!=0:
		image.fill_rect(Rect2i(21,27,7,2),mid)


func _color(value, fallback: Color) -> Color:
	return value if value is Color else Color.from_string(str(value), fallback)


func _tint(pigment: Color, channel: float) -> Color:
	var shade := channel * 255.0 / 176.0
	return Color(minf(1.0, pigment.r * shade), minf(1.0, pigment.g * shade), minf(1.0, pigment.b * shade))


func _draw() -> void:
	var base := Color("#19232a") if _map_id in ["cave","ruins","crypt"] else Color("#2a3d30")
	draw_rect(get_viewport_rect(), base)


func _world_string(_font:Font,origin:Vector2,value:String,alignment:int,width:float,font_size:int,color:Color)->void:
	_world_labels.append([origin,value,alignment,width,font_size,color,0])

func _world_string_outline(_font:Font,origin:Vector2,value:String,alignment:int,width:float,font_size:int,outline:int,color:Color)->void:
	_world_labels.append([origin,value,alignment,width,font_size,color,outline])

func _draw_labels()->void:
	for label in _world_labels:
		var origin:Vector2=_overlay.to_global(label[0])
		var width:float=float(label[3])*_zoom if float(label[3])>0 else -1.0
		if not _visible_playfield().grow(20).has_point(origin+(Vector2(width*.5,0) if width>0 and int(label[2])==HORIZONTAL_ALIGNMENT_CENTER else Vector2.ZERO)):continue
		var font_size:int=clampi(roundi(float(label[4])*1.45),10,17)
		if int(label[6])>0:
			_text_layer.draw_string_outline(WORLD_FONT,origin,label[1],label[2],width,font_size,2,label[5])
		else:
			_text_layer.draw_string_outline(WORLD_FONT,origin,label[1],label[2],width,font_size,2,Color("#10171cdd"))
			_text_layer.draw_string(WORLD_FONT,origin,label[1],label[2],width,font_size,label[5])

func _draw_foreground() -> void:
	_world_labels.clear()
	_speech_count=0
	_scenery_anim_count=0
	_text_layer.queue_redraw()
	if not _map_id.is_empty():
		for gate in CONTENT.MAPS[_map_id].exits:
			var position := _foot(Vector2(gate.x, gate.y))
			_overlay.draw_circle(position-Vector2(0,3),9,Color("#e0ba6935"))
			_overlay.draw_arc(position-Vector2(0,2),9,0,TAU,24,Color("#a78b53b0"),1)
			_overlay.draw_rect(Rect2(position - Vector2(5, 10), Vector2(10, 7)), Color("#f1d79c99"))
			_overlay.draw_line(position - Vector2(5, 10), position + Vector2(0, -15), Color("#f4e8ce"), 1.5)
			_overlay.draw_line(position + Vector2(0, -15), position + Vector2(5, -10), Color("#f4e8ce"), 1.5)
			if _at(_state.get("player",{})).distance_to(Vector2(gate.x,gate.y))<=4:
				_road_label(position,CONTENT.MAPS[gate.to].name)
	if _map_id.is_empty():
		return
	if _map_id=="home": _draw_farm()
	_draw_water()
	_draw_scenery_shadows()
	_draw_lamp_halos()
	if _safe_rendering: _draw_lightweight_blood()
	_draw_path()
	_draw_danger_tiles()
	for actor in _actors:
		var foot: Vector2 = actor.foot
		match actor.kind:
			"building": _draw_building(actor)
			"prop": _draw_prop(foot, actor.token, int(actor.seed))
			"lodge":
				var index:=RegionalArt.building_index(CONTENT.MAPS[_map_id],int(actor.seed))
				_draw_regional_prop(foot,index,Vector2(36,35))
			"detail":
				var tint := Color("#c5c3ba") if uses_new_art() else Color.WHITE
				if int(actor.row) in [7,10,13,14] and _foot(_at(_state.get("player",{}))).distance_to(foot)<20:
					tint.a=0.5
				if uses_new_art():
					var map:Dictionary=CONTENT.MAPS[_map_id]
					if RegionalArt.original(map) or int(actor.row) in [7,9,10,13]:
						var detail_art:=ArtDirection.detail_index(_map_id,int(actor.row))
						_draw_art_prop(foot,detail_art,ArtDirection.prop_size(detail_art,int(actor.seed))*.82,tint)
					else:
						var detail_art:=RegionalArt.detail_index(map,int(actor.row))
						_draw_regional_prop(foot,detail_art,RegionalArt.prop_size(detail_art,int(actor.seed))*.75,tint)
				else:_draw_atlas(SCENERY,foot,int(actor.seed)%10,int(actor.row),tint)
			"hero", "guest":
				var pose:=_pose(actor.data,actor.motion_key,int(actor.frame))
				var appearance: Dictionary = actor.data.avatar.duplicate()
				appearance.classId = actor.data.get("combatClass",appearance.classId)
				if actor.kind=="hero":
					_identity_marker(foot,"hero",9)
					_draw_mount(foot,actor.data,int(actor.frame))
					_draw_pet(foot,actor.data,int(actor.frame))
					if Evolution.awakened(actor.data):
						var hue:=Color(Living.RACES[appearance.race].color)
						_overlay.draw_arc(foot,10.0,0,TAU,24,Color(hue,0.45+sin(_time*3.0)*0.15),1.0)
						for i in 4:
							var spot:Vector2=foot+Vector2.from_angle(_time*1.8+i*TAU/4.0)*10.0
							_overlay.draw_rect(Rect2(spot.round(),Vector2.ONE*2),hue)
				if actor.kind=="guest":_identity_marker(foot,"ally",8)
				var form_active:bool=actor.kind=="hero" and float(_state.get("cooldowns",{}).get("form",0))>0
				if form_active:_draw_form(foot,actor.data)
				_draw_hero(foot, appearance, str(actor.data.get("facing", "down")), int(pose.frame),1.28 if form_active else 1.0,pose,actor.data.get("equipment",{}))
				var body_foot:Vector2=foot+pose.offset
				if form_active:_draw_form_head(body_foot,actor.data)
				if actor.kind=="hero" and float(_state.get("charge",0))>0:
					_overlay.draw_arc(foot,11.0,-PI/2,-PI/2+TAU*minf(1.0,float(_state.charge)/1.5),24,Color("ffe4a3"),2.0)
				_draw_equipment(body_foot,actor.data,float(pose.weapon),pose,1.28 if form_active else 1.0)
				_motion_feedback(foot,pose,Color("#b3d8e3"))
				if actor.data.get("torchLit",false) and float(actor.data.get("torchTime",0)) > 0: _draw_torch(body_foot)
				_draw_afflictions(foot,actor.data)
				if actor.kind == "guest":
					_world_string(ThemeDB.fallback_font,foot+Vector2(-12,-46 if art_mode!="classic" else -28),str(appearance.get("name","Aliado")).left(12),HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color("#87e2e2"))
			"summon":
				var pose:=_pose(actor.data,actor.motion_key,int(actor.frame))
				var summon_race:String=str(actor.data.avatar.get("race","undead"))
				if uses_new_art() and summon_race=="undead" and actor.data.avatar.classId!="scout":
					pose.mirror=actor.data.facing=="left"
					_draw_regional_enemy(foot,"wandering_skeleton",false,Color("#b2e3c9"),pose)
				else:_draw_hero(foot,actor.data.avatar,str(actor.data.facing),int(pose.frame),1.0,pose)
				_motion_feedback(foot,pose,Color("#b3a2e0"))
				_overlay.draw_arc(foot-Vector2(0,3),9,0,TAU,20,Color("#aa9fea"),1.2)
				_world_string(ThemeDB.fallback_font,foot+Vector2(-40,-30),"%s · %ds"%[actor.data.avatar.name,ceili(actor.data.left)],HORIZONTAL_ALIGNMENT_CENTER,80,7,Color("#bcb1ef"))
			"ally":
				_identity_marker(foot,"ally",8)
				var pose:=_pose(actor.data,actor.motion_key,int(actor.frame))
				_draw_hero(foot,actor.data.avatar,str(actor.data.facing),int(pose.frame),1.0,pose,actor.data.get("equipment",{}))
				_draw_equipment(foot+pose.offset,actor.data,float(pose.weapon),pose)
				_motion_feedback(foot,pose,Color("#b3d8e3"))
				_world_string(ThemeDB.fallback_font,foot+Vector2(-11,-46 if art_mode!="classic" else -30),str(actor.data.avatar.name),HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color("#9bdbc3"))
				_overlay.draw_rect(Rect2(foot+Vector2(-10,-27),Vector2(20,2)),Color("#242f33"))
				_overlay.draw_rect(Rect2(foot+Vector2(-10,-27),Vector2(20*float(actor.data.hp)/maxf(1,float(actor.data.maxHp)),2)),Color("#8bc9a6"))
			"npc": _draw_npc(foot, actor.data,int(actor.get("frame",0)),_pose(actor.data,actor.motion_key,int(actor.frame)))
			"fallen": _draw_fallen(foot,actor.data)
			"resource": _draw_resource(foot,actor.data)
			"feature": _draw_feature(foot,actor.data)
			"loot": _draw_loot(foot,actor.data)
			"enemy": _draw_enemy(foot, actor.data, int(actor.frame))
	_draw_lamp_particles()
	_draw_weather()
	var effect_view:=Rect2(_camera,_viewport_size/_zoom).grow(60.0)
	for wall in _state.get("vocationWalls",[]):
		var at:Vector2=_at(wall)*TILE
		_overlay.draw_rect(Rect2(at+Vector2(1,-5),Vector2(14,19)),Color("#444b54"))
		for row in range(3):
			for col in range(2):
				var stone:=Rect2(at+Vector2(2+col*7,-4+row*6),Vector2(6,5))
				_overlay.draw_rect(stone,Color("#84929a"))
				_overlay.draw_line(stone.position,stone.position+Vector2(5,0),Color("#bac4c6"),1.0)
	for trap in _state.get("vocationTraps",[]):
		var at:Vector2=_foot(_at(trap))-Vector2(0,5)
		_overlay.draw_circle(at,5,Color("#3a3330"))
		_overlay.draw_arc(at,5,0,TAU,12,Color("#a2a7a3"),1.0)
		_overlay.draw_line(at-Vector2(3,3),at+Vector2(3,3),Color("#d7a36a"),1.0)
		_overlay.draw_line(at-Vector2(3,-3),at+Vector2(3,-3),Color("#d7a36a"),1.0)
	for effect in _state.get("effects", []):
		if effect_view.has_point(_foot(_at(effect))) or effect.has("tiles"):
			_draw_effect(_foot(_at(effect)), effect)
	if _transition>0:
		_overlay.draw_rect(Rect2(_camera,_viewport_size/_zoom),Color(0.035,0.045,0.06,_transition/0.32*0.75))

func _draw_water() -> void:
	var at_cave: bool = CONTENT.MAPS[_map_id].get("weather", "clear") == "cave"
	var water_biome:String=CONTENT.MAPS[_map_id].get("biome","safe")
	var bright := Color("#91c7d59c") if at_cave else Color("#bdd6d68c")
	if water_biome=="marsh":bright=Color("#89c5a280")
	elif water_biome=="coast":bright=Color("#b2e3de95")
	elif water_biome=="volcano":bright=Color("#ffad7790")
	var dark := Color("#456687") if at_cave else Color("#457778")
	var view_rect := Rect2(_camera, _viewport_size / _zoom).grow(16.0)
	var torch_reflects := _hero_light.enabled and float(_state.get("player", {}).get("torchTime", 0)) > 0
	for cell in _map_water[_map_id]:
		var base := Vector2(cell * TILE)
		if not view_rect.has_point(base):
			continue
		var seed := _seed(cell)
		var wave := 0.5 + 0.5 * sin(_time * 1.9 + cell.x * 0.7 + cell.y * 1.3)
		var flow:float=fposmod(_time*5.0+float(seed%13),12.0)
		var position := base + Vector2(1 + flow, 4 + seed % 7)
		if not _safe_rendering and seed%5==0:
			_overlay.draw_line(base+Vector2(flow,12),base+Vector2(minf(flow+3,15),12),Color(bright,0.18+wave*0.22),0.7)
		if seed % 3 != 0:
			_overlay.draw_rect(Rect2(position, Vector2(3 + roundf(wave * 4), 1)), Color(bright, bright.a * (0.3 + wave * 0.7)))
		if seed % 3 == 2:
			_overlay.draw_rect(Rect2(position + Vector2(1, 3), Vector2(4, 1)), dark)
			_overlay.draw_rect(Rect2(position + Vector2(5, 3), Vector2(2, 1)), Color(bright, 0.22 * wave))
		for lamp in _visible_lamps:
			_draw_water_reflection(base, _foot(Vector2(lamp.cell)) - Vector2(0, 12), wave, seed, lamp.cold)
		if torch_reflects:
			_draw_water_reflection(base, _hero_light.position, wave, seed, false)

func _draw_water_reflection(base: Vector2, source: Vector2, wave: float, seed: int, cold: bool) -> void:
	var delta := base + Vector2(8, 8) - source
	if delta.y < -9.0 or delta.y > 62.0 or absf(delta.x) > 27.0:
		return
	var strength := (1.0 - absf(delta.x) / 28.0) * (1.0 - maxf(0, delta.y) / 68.0)
	var tint := Color("#84dcfa") if cold else Color("#ffbe76")
	var optical_center := clampf(source.x - base.x, 4.0, 12.0)
	var line_center := roundf(lerpf(4.0 + float(seed % 7), optical_center, 0.58) + sin(_time * 3.4 + base.y) * 2.0)
	var length := 2.0 + roundf(strength * 7.0)
	var shimmer := 0.22 + 0.4 * wave
	# Layered, broken highlights approximate a planar water reflection while
	# keeping the pixel grid crisp and avoiding an expensive second viewport.
	var rows := 2 if _mobile_rendering else 3
	for row in rows:
		var row_length := maxf(1.0, length * (1.0 - row * 0.19))
		var ripple_offset := sin(_time * (2.7 + row * 0.6) + float(seed % 17)) * (0.7 + row * 0.35)
		var start := clampf(line_center - row_length / 2.0 + row * 1.0 + ripple_offset, 0.0, 16.0 - row_length)
		var position := base + Vector2(start, 1.0 + float(seed % 8) + row * 3.0)
		var reflection_alpha := strength * shimmer / float(row + 1)
		_overlay.draw_rect(Rect2(position, Vector2(row_length, 1.0)), Color(tint, reflection_alpha))
	# A narrow specular glint appears only on the brightest part of the ripple.
	if wave > 0.72 and strength > 0.18:
		var glint := base + Vector2(clampf(line_center + sin(_time * 4.1 + seed) * 2.0, 1.0, 14.0), 1.0 + float(seed % 8))
		_overlay.draw_rect(Rect2(glint, Vector2(2.0, 1.0)), Color(tint.lightened(0.42), strength * 0.34))

func _draw_art_prop(foot:Vector2,index:int,size:Vector2,tint:Color=Color.WHITE)->void:
	var rect:=Rect2(foot-Vector2(size.x*.5,size.y),size)
	_overlay.draw_texture_rect_region(ArtDirection.PROPS,rect,ArtDirection.prop_region(index),tint)

func _covers_actor(rect:Rect2,foot:Vector2)->bool:
	var hero:=_foot(_at(_state.get("player",{})))
	for actor in _actors:
		if actor.kind not in ["hero","guest","ally","enemy","npc"]:continue
		var body:Vector2=actor.foot
		if body.y<foot.y and (actor.kind=="hero" or hero.distance_to(body)<100) and rect.has_point(body-Vector2(0,12)):return true
	return false

func _draw_building(actor:Dictionary)->void:
	var rect:Rect2=actor.rect
	var foot:Vector2=actor.foot
	var player:=_foot(_at(_state.get("player",{})))
	# Roofs fade only if they would genuinely cover a player behind them.
	var tint:=Color("#d1cfc6")
	if player.y<foot.y and rect.has_point(player):
		tint.a=.55 if is_walkable(_map_id,int(player.x/TILE),int(player.y/TILE)) else .86
	if actor.get("regional",false):
		var height:=maxf(rect.size.y,32.0)
		var width:=maxf(rect.size.x,24.0)
		rect=Rect2(foot-Vector2(width*.5,height+3),Vector2(width,height+3))
		if _covers_actor(rect,foot):tint.a=.48
		_overlay.draw_texture_rect_region(RegionalArt.prop_texture(actor.art),rect,RegionalArt.prop_cell(actor.art),tint)
	else:_overlay.draw_texture_rect_region(ArtDirection.PROPS,rect,ArtDirection.prop_region(actor.art),tint)

func _draw_regional_prop(foot:Vector2,index:int,size:Vector2,tint:Color=Color.WHITE)->void:
	var rect:=Rect2(foot-Vector2(size.x*.5,size.y),size)
	_overlay.draw_texture_rect_region(RegionalArt.prop_texture(index),rect,RegionalArt.prop_cell(index),tint)

func _draw_new_prop(foot:Vector2,token:String,seed:int)->void:
	var map:Dictionary=CONTENT.MAPS[_map_id]
	if not RegionalArt.original(map) and token in ["T","^","b","o","x","c"]:
		var index:=RegionalArt.prop_index(map,token,seed)
		var size:=RegionalArt.prop_size(index,seed)
		var hero:=_foot(_at(_state.get("player",{})))
		var tint:=Color("#cac6bb")
		if _covers_actor(Rect2(foot-Vector2(size.x*.5,size.y),size),foot):tint.a=.46
		if token in ["T","^","b"] and (not _safe_rendering or (_scenery_anim_count<10 and hero.distance_to(foot)<96)):
			_scenery_anim_count+=1
			var sway:=sin(_time*1.55+float(seed%101)*.11)*.024
			_overlay.draw_set_transform_matrix(Transform2D(Vector2.RIGHT,Vector2(sway,1),foot))
			_draw_regional_prop(Vector2.ZERO,index,size,tint)
			_overlay.draw_set_transform_matrix(Transform2D.IDENTITY)
		else:_draw_regional_prop(foot,index,size,tint)
		return
	var art:=ArtDirection.prop_index(_map_id,token,seed)
	var size:=ArtDirection.prop_size(art,seed)
	var hero:=_foot(_at(_state.get("player",{})))
	var tint:=Color("#d4d0c5")
	if art in [0,1,12,15] and _covers_actor(Rect2(foot-size*Vector2(.5,1),size),foot):
		tint.a=.44
	if art in [0,1,2] and (not _safe_rendering or (_scenery_anim_count<10 and hero.distance_to(foot)<96)):
		_scenery_anim_count+=1
		var sway:=sin(_time*1.55+float(seed%101)*.11)*.032
		_overlay.draw_set_transform_matrix(Transform2D(Vector2.RIGHT,Vector2(sway,1),foot))
		_draw_art_prop(Vector2.ZERO,art,size,tint)
		_overlay.draw_set_transform_matrix(Transform2D.IDENTITY)
	else:_draw_art_prop(foot,art,size,tint)

func _draw_scenery_shadows() -> void:
	if uses_new_art():
		for actor in _actors:
			if actor.kind=="building":
				var size:Vector2=actor.rect.size
				_overlay.draw_texture_rect(_contact_shadow,Rect2(actor.foot-Vector2(size.x*.57,7),Vector2(size.x*1.14,17)),false,Color(1,1,1,.75))
			elif actor.kind=="prop":
				var index:=ArtDirection.prop_index(_map_id,actor.token,int(actor.seed))
				var size:=ArtDirection.prop_size(index,int(actor.seed))
				if not RegionalArt.original(CONTENT.MAPS[_map_id]) and actor.token in ["T","^","b","o","x","c"]:
					size=RegionalArt.prop_size(RegionalArt.prop_index(CONTENT.MAPS[_map_id],actor.token,int(actor.seed)),int(actor.seed))
				_overlay.draw_texture_rect(_contact_shadow,Rect2(actor.foot-Vector2(size.x*.42,5),Vector2(size.x*.84,13)),false,Color(1,1,1,.73))
		return
	var tint := Color("#0d15276c")
	for actor in _actors:
		var kind: String = actor.kind
		if kind != "prop" and kind != "detail":
			continue
		var row := int(PROP_IDS[actor.token]) if kind == "prop" else int(actor.row)
		if row not in SHADOW_ROWS:
			continue
		var foot: Vector2 = actor.foot

		_overlay.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-0.58, -0.31), foot))
		_draw_atlas(SCENERY, Vector2.ZERO, int(actor.seed) % 10, row, tint)
	_overlay.draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_path() -> void:
	var route: Array = _state.get("path", [])
	if route.is_empty():
		return
	var end = route.back()
	var position := _at(end) if end is Dictionary else Vector2(end)
	var center := _foot(position) - Vector2(0, 6)
	var color := Color("#efd0979b")
	_overlay.draw_rect(Rect2(center - Vector2(3, 1), Vector2(6, 2)), color)
	_overlay.draw_rect(Rect2(center - Vector2(1, 3), Vector2(2, 6)), color)


func _draw_prop(foot: Vector2, token: String, seed: int) -> void:
	if uses_new_art():
		_draw_new_prop(foot,token,seed)
		return
	var frame := seed % 10
	if token == "!":
		frame = (int(_time * 9.1) + seed) % 3
	elif token == "c":
		frame = seed % 10
	var tint := Color.WHITE
	var weather: String = CONTENT.MAPS[_map_id].get("weather", "clear")
	if token in ["T", "^", "b"]:
		if weather == "snow": tint = Color("#bbdce8")
		elif weather == "sand": tint = Color("#e6bf8b")
		elif weather == "mist": tint = Color("#b3caba")
		var hero: Vector2 = _foot(_at(_state.get("player", {})))
		if token in ["T", "^"] and hero.y < foot.y and Rect2(foot - Vector2(19, 35), Vector2(38, 32)).has_point(hero):
			tint.a = 0.43
		if token in ["T","^","b"] and (not _safe_rendering or (_scenery_anim_count<10 and hero.distance_to(foot)<96)):
			_scenery_anim_count+=1
			var sway := sin(_time * (2.5 if weather in ["rain","storm"] else 1.55) + float(seed % 101) * 0.11) * (0.034 if _safe_rendering else 0.057)
			_overlay.draw_set_transform_matrix(Transform2D(Vector2.RIGHT, Vector2(sway, 1.0), foot))
			_draw_atlas(SCENERY, Vector2.ZERO, frame, int(PROP_IDS[token]), tint)
			_overlay.draw_set_transform_matrix(Transform2D.IDENTITY)
			return
	_draw_atlas(SCENERY, foot, frame, int(PROP_IDS[token]), tint)


func _draw_atlas(atlas: Texture2D, foot: Vector2, column: int, row: int, tint := Color.WHITE, magnify:=1.0,pose:Dictionary={}) -> void:
	var frame := Rect2(Vector2(column * 96, row * 96), Vector2(96, 96))
	var stretch:Vector2=pose.get("scale",Vector2.ONE)*magnify
	var body_foot:Vector2=foot+Vector2(pose.get("offset",Vector2.ZERO))
	var mirrored:bool=bool(pose.get("mirror",false))
	var size:Vector2=(Vector2(48,48)*stretch).round()
	var destination := Rect2(body_foot - size*Vector2(.5,35.0/48.0),size)
	if mirrored:
		_overlay.draw_set_transform(body_foot,0,Vector2(-1,1))
		destination.position-=body_foot
	if atlas==ENEMIES and tint.a>.74:
		for outline in ([Vector2(0,.75)] if _safe_rendering else [Vector2(-0.75,0),Vector2(0.75,0),Vector2(0,0.75)]):
			_overlay.draw_texture_rect_region(atlas,Rect2(destination.position+outline,destination.size),frame,Color("#172128"))
	_overlay.draw_texture_rect_region(_relief.get(atlas, atlas) if tint.a > 0.7 else atlas, destination, frame, tint)
	if mirrored:_overlay.draw_set_transform(Vector2.ZERO)


func _identity_marker(foot:Vector2,kind:String,radius:float=7.0)->void:
	var hue:Color={"hero":Color("#f3d78d"),"ally":Color("#88d9bd"),"npc":Color("#9dc7ec"),"enemy":Color("#f07870"),"neutral":Color("#bab6a1")}.get(kind,Color.WHITE)
	var points:=PackedVector2Array()
	for i in range(25):
		var angle:=float(i)*TAU/24
		points.append(foot+Vector2(cos(angle)*radius,sin(angle)*radius*.38))
	_overlay.draw_polyline(points,Color("#151923b8"),2.3)
	_overlay.draw_polyline(points,Color(hue,.72),.9)
	var mark:=foot+Vector2(0,3.6)
	if kind=="hero":
		_overlay.draw_colored_polygon(PackedVector2Array([mark+Vector2(-3,0),mark+Vector2(0,-3),mark+Vector2(3,0),mark+Vector2(0,3)]),hue)
	elif kind=="enemy":
		_overlay.draw_colored_polygon(PackedVector2Array([mark+Vector2(-2.5,-2),mark+Vector2(2.5,-2),mark+Vector2(0,2)]),hue)
	elif kind=="npc":_overlay.draw_circle(mark,1.4,hue)
	elif kind=="ally":_overlay.draw_rect(Rect2(mark-Vector2.ONE,Vector2(2,2)),hue)

# Shared texture, two connected strips. The upper body moves independently
# while the boots remain planted; no new textures, nodes or animation clocks.
func _draw_hero_layers(texture:Texture2D,rect:Rect2,tint:Color,appearance:Dictionary,facing:String,frame:int,pose:Dictionary,form_scale:float)->void:
	var torso:=Vector2(pose.get("torso",Vector2.ZERO))
	var grip:=Vector2(pose.get("grip",Vector2.ZERO))
	var off:=Vector2(pose.get("off_grip",Vector2.ZERO))
	if torso.length_squared()+grip.length_squared()+off.length_squared()<.04:
		_overlay.draw_texture_rect(texture,rect,false,tint)
		return
	# Explicit vertices at both hands, shoulders and feet keep drawn weapons
	# attached to the limbs. Shared vertices prevent seams in the painted art.
	var a:=HeroArt.hand_pixel(appearance,facing,frame,false)/112.0
	var b:=HeroArt.hand_pixel(appearance,facing,frame,true)/112.0
	var xs:Array[float]=[0.0,a.x,b.x,.5,1.0]
	var ys:Array[float]=[0.0,.34,a.y,b.y,.82,1.0]
	xs.sort()
	ys.sort()
	var vx:Array[float]=[]
	var vy:Array[float]=[]
	for x in xs:
		if vx.is_empty() or absf(x-vx[-1])>.0001:vx.append(x)
	for y in ys:
		if vy.is_empty() or absf(y-vy[-1])>.0001:vy.append(y)
	var vertices:=PackedVector2Array()
	var texcoords:=PackedVector2Array()
	for y in vy:
		for x in vx:
			var uv:=Vector2(x,y)
			texcoords.append(uv)
			vertices.append(rect.position+rect.size*uv+HeroArt.articulated_offset(appearance,facing,frame,uv,pose)*form_scale)
	for iy in range(vy.size()-1):
		for ix in range(vx.size()-1):
			var j:=iy*vx.size()+ix
			var ids:=[j,j+1,j+1+vx.size(),j+vx.size()]
			var points:=PackedVector2Array()
			var uv:=PackedVector2Array()
			for k in ids:
				points.append(vertices[k])
				uv.append(texcoords[k])
			_overlay.draw_primitive(points,PackedColorArray([tint,tint,tint,tint]),uv,texture)

func _draw_hero(foot: Vector2, appearance: Dictionary, facing: String, frame: int, form_scale:float=1.0,pose:Dictionary={},worn:Dictionary={}) -> void:
	_shadow(foot + Vector2(1, 0), 7.0)
	var modern:=art_mode!="classic"
	var texture:=_art_frame(appearance,facing,clampi(frame,0,2),worn) if modern else _avatar_frame(appearance,facing,clampi(frame,0,2))
	var stretch:Vector2=pose.get("scale",Vector2.ONE)*form_scale
	var body_foot:Vector2=foot+Vector2(pose.get("offset",Vector2.ZERO))
	var size:=Vector2(46,46)*ACTOR_SCALE*HeroArt.height_factor(str(appearance.get("race","human"))) if modern else Vector2(24,28)
	size=(size*stretch).round()
	var destination:=Rect2(body_foot-Vector2(size.x*.5,size.y*.965),size)
	# Avoid an unanimated duplicate silhouette during articulated attacks.
	var moving_limbs:bool=Vector2(pose.get("torso",Vector2.ZERO)).length_squared()+Vector2(pose.get("grip",Vector2.ZERO)).length_squared()+Vector2(pose.get("off_grip",Vector2.ZERO)).length_squared()>=.04
	if not modern or not moving_limbs:
		for outline in ([Vector2(0,1)] if _safe_rendering else [Vector2(-1,0),Vector2(1,0),Vector2(0,1)]):
			_overlay.draw_texture_rect(texture,Rect2(destination.position+outline,destination.size),false,Color("#152129"))
	var tint:=Color.WHITE.lerp(Color("#ff9b84"),float(pose.get("flash",0)))
	if modern:_draw_hero_layers(texture,destination,tint,appearance,facing,clampi(frame,0,2),pose,form_scale)
	else:_overlay.draw_texture_rect(texture,destination,false,tint)


func _draw_mine_creature(foot:Vector2,row:int,frame:int,tint:Color,pose:Dictionary)->void:
	var region:Rect2=ArtDirection.CREATURE_RECTS[row*4+clampi(frame,0,3)]
	var limit:Vector2=ArtDirection.CREATURE_SIZES[row]
	var size:Vector2=(region.size*minf(limit.x/region.size.x,limit.y/region.size.y)*Vector2(pose.get("scale",Vector2.ONE))*CREATURE_SCALE).round()
	var body:=foot+Vector2(pose.get("offset",Vector2.ZERO))
	var rect:=Rect2(body-Vector2(size.x*.5,size.y*.96),size)
	if bool(pose.get("mirror",false)):
		_overlay.draw_set_transform(body,0,Vector2(-1,1));rect.position-=body
	_overlay.draw_texture_rect_region(ArtDirection.CREATURES,rect,region,tint)
	if bool(pose.get("mirror",false)):_overlay.draw_set_transform(Vector2.ZERO)

func _draw_regional_enemy(foot:Vector2,kind:String,boss:bool,tint:Color,pose:Dictionary,fallen:bool=false)->bool:
	var art:=RegionalArt.enemy_art(kind)
	var redesigned:=AnimationArt.has_redesign(kind,fallen)
	var drawn_texture:Texture2D=AnimationArt.REDESIGNED if redesigned else AnimationArt.creature_texture(kind)
	if art.is_empty() and drawn_texture==null:return false
	var stretch:Vector2=pose.get("scale",Vector2.ONE)
	var base_size:=RegionalArt.enemy_size(kind,boss)
	var mine_index:=ArtDirection.CREATURE_IDS.find(kind)
	if mine_index>=0:
		var limit:Vector2=ArtDirection.CREATURE_SIZES[mine_index]
		base_size=Vector2.ONE*maxf(limit.x,limit.y)
	base_size*=CREATURE_SCALE if not boss else 0.88
	var size:Vector2=(base_size*stretch).round()
	var body:=foot+Vector2(pose.get("offset",Vector2.ZERO))
	var rect:=Rect2(body-Vector2(size.x*.5,size.y*.96),size)
	var mirrored:bool=pose.get("mirror",false)
	if mirrored:
		_overlay.draw_set_transform(body,0,Vector2(-1,1))
		rect.position-=body
	var drawn:=AnimationArt.redesigned_region(kind,AnimationArt.redesigned_frame(kind,pose)) if redesigned else AnimationArt.creature_region(kind,AnimationArt.creature_frame(pose,fallen,kind))
	if drawn.has_area() and drawn_texture!=null:
		# Fallen drawing is already anatomically collapsed; don't squash it again.
		if fallen:
			size=base_size.round()
			rect=Rect2((Vector2.ZERO if mirrored else body)-Vector2(size.x*.5,size.y*.96),size)
		var active:=float(pose.get("progress",1))<.88 or float(pose.get("gesture",0))>.12
		if redesigned or fallen or (_safe_rendering and not active):
			_overlay.draw_texture_rect_region(drawn_texture,Rect2(rect.position+Vector2(0,.9),rect.size),drawn,Color("#151b22"))
			_overlay.draw_texture_rect_region(drawn_texture,rect,drawn,tint)
		else:
			if not _safe_rendering:AnimationArt.articulated(_overlay,drawn_texture,drawn,Rect2(rect.position+Vector2(0,.9),rect.size),Color("#151b22"),kind,pose,_time)
			AnimationArt.articulated(_overlay,drawn_texture,drawn,rect,tint,kind,pose,_time)
	else:
		AnimationArt.articulated(_overlay,art.texture,art.rect,rect,tint,kind,pose,_time)
	if mirrored:_overlay.draw_set_transform(Vector2.ZERO)
	return true

func _draw_fallen(foot:Vector2,effect:Dictionary)->void:
	var kind:String=str(effect.fallenType)
	var row:=Visuals.monster_row(kind)
	if row<0:return
	var age:=clampf((.84-float(effect.ttl))/.54,0,1)
	var fall:=sin(age*PI*.5)
	var species:=CreatureIdentity.motion(kind)
	var pose:Dictionary={"scale":Vector2(1.0+fall*.12,1.0-fall*.76),"offset":Vector2(Motion.facing_vector(str(effect.get("fallenFacing","down"))).x*fall*3,0)}
	if species=="float":pose={"scale":Vector2.ONE*(1.0-age*.35),"offset":Vector2(0,-age*12)}
	elif species=="flight":pose={"scale":Vector2(1.0+.14*fall,1.0-.7*fall),"offset":Vector2(0,age*4)}
	elif species=="coil" or species=="crawl":pose.scale=Vector2(1.0-fall*.24,1.0-fall*.58)
	var new_row:=ArtDirection.CREATURE_IDS.find(kind)
	if uses_new_art() and _draw_regional_enemy(foot,kind,_is_boss(kind),Color(.77,.65,.63,(1.0-age)*.76),pose,true):return
	if uses_new_art() and new_row>=0:_draw_mine_creature(foot,new_row,3,Color(.77,.65,.63,(1.0-age)*.76),pose)
	else:_draw_atlas(ENEMIES,foot,posmod(row,2)*4+3,floori(float(row)/2),Color(.77,.65,.63,(1.0-age)*.76),_dragon_scale(kind),pose)


var _npc_pose_sources:Dictionary={}
var _npc_pose_order:Array[int]=[]

func _npc_texture(index:int,appearance:Dictionary,frame:int=0,variant:int=-1)->Texture2D:
	var key:=str(index)+":"+str(frame)+":"+str(appearance.get("tunic",""))+":"+str(appearance.get("accent",""))+":"+str(variant)
	if _npc_textures.has(key):
		_npc_order.erase(key);_npc_order.append(key)
		return _npc_textures[key]
	while _npc_textures.size()>=(64 if _safe_rendering else 128) and not _npc_order.is_empty():
		_npc_textures.erase(_npc_order.pop_front())
	var source:Image
	var page:=floori(float(index)/6)
	if not _npc_pose_sources.has(page):
		var atlas:=AnimationArt.npc_texture(index)
		if atlas!=null:
			while _npc_pose_sources.size()>=4:_npc_pose_sources.erase(_npc_pose_order.pop_front())
			_npc_pose_sources[page]=atlas.get_image()
	if _npc_pose_sources.has(page):
		_npc_pose_order.erase(page);_npc_pose_order.append(page)
		source=_npc_pose_sources[page].get_region(AnimationArt.npc_region(index,frame))
	var image:=RegionalArt.npc_image(index,appearance,source)
	if variant>=0:RegionalArt.resident_detail(image,appearance,variant)
	image=HeroArt.refine_readability(image)
	var texture:=ImageTexture.create_from_image(image)
	_npc_textures[key]=texture
	_npc_order.append(key)
	return texture

func _draw_detailed_npc(foot:Vector2,npc:Dictionary,appearance:Dictionary,pose:Dictionary={})->void:
	var index:=RegionalArt.npc_index(CONTENT.MAPS[_map_id],npc,appearance)
	var race:String=appearance.get("race","human")
	var stretch:Vector2=pose.get("scale",Vector2.ONE)
	var size:=Vector2(43,43)*stretch*ACTOR_SCALE
	if race=="forgekin" or race=="goblin":size*=.88
	elif race=="troll":size*=1.12
	var body_type:String=str(appearance.get("bodyType","1"))
	size.x*=.92 if body_type=="0" else (1.08 if body_type=="2" else 1.0)
	size=size.round()
	var body:Vector2=foot+Vector2(pose.get("offset",Vector2.ZERO))
	var rect:=Rect2(body-Vector2(size.x*.5,size.y*.97),size)
	_shadow(foot,7.0)
	var mirrored:bool=npc.get("facing","down")=="left"
	if mirrored:
		_overlay.draw_set_transform(body,0,Vector2(-1,1))
		rect.position-=body
	var frame:=AnimationArt.npc_frame(npc,pose,_time)
	var variant:=AnimationArt.resident_variant(str(npc.get("id","")))
	var texture:=_npc_texture(index,appearance,frame,variant)
	# Generic residents can wear an alternate full racial silhouette, not merely a recolor.
	# Specialists keep their painted profession tools, uniforms and gestures.
	var casual:bool=bool(npc.get("ambient_resident",false)) and Residents.outfit(npc) in ["citizen","commoner","traveler"] and variant>=3
	if casual:
		var citizen:=appearance.duplicate()
		citizen.silhouette="graceful" if variant%2==0 else "rugged"
		citizen.hairStyle=["long","braid","cropped","classic","tied","crest","classic","long"][variant]
		citizen.detail=["brooch","cloak","beard","earring","circlet","scar","cloak","mark"][variant]
		citizen.trimStyle="embroidered" if variant%2==0 else "contrast"
		citizen.bodyType=str(variant%3)
		var direction:=str(npc.get("facing","down"))
		texture=_art_frame(citizen,"right" if mirrored else direction,1 if float(pose.get("progress",1))<.88 else 0,{})
	var npc_pose:=AnimationArt.resident_pose(npc,pose,_time)
	var source:=Rect2(Vector2.ZERO,Vector2(texture.get_size()))
	var hero:Dictionary=_state.get("player",{})
	var near:=Residents.dist(Residents.point(hero),Residents.point(npc))<=4
	if _safe_rendering and (not near or (float(npc_pose.get("work",0))<.12 and float(pose.get("progress",1))>=.88)):
		_overlay.draw_texture_rect(texture,rect,false)
	else:
		if not _safe_rendering:AnimationArt.articulated(_overlay,texture,source,Rect2(rect.position+Vector2(0,.85),rect.size),Color("#1a2028"),"",npc_pose,_time)
		AnimationArt.articulated(_overlay,texture,source,rect,Color.WHITE,"",npc_pose,_time)
	if mirrored:_overlay.draw_set_transform(Vector2.ZERO)

func _draw_npc(foot: Vector2, npc: Dictionary,frame:int=0,pose:Dictionary={}) -> void:
	var merchant: bool = npc.get("kind", "") == "merchant"
	var story: bool=npc.get("kind")=="story" and Living.QUESTS.has(npc.id)
	var appearance:Dictionary=npc.get("appearance",MERCHANT if merchant else ELDER)
	if not npc.has("appearance") and story:
		appearance=ELDER.duplicate()
		appearance.race=Living.QUESTS[npc.id].race
		appearance.tunic=Living.RACES[appearance.race].color
	if npc.get("caravan",false):
		_shadow(foot+Vector2(-10,0),12)
		_overlay.draw_rect(Rect2(foot+Vector2(-19,-13),Vector2(19,10)),Color("745239"))
		_overlay.draw_rect(Rect2(foot+Vector2(-18,-15),Vector2(17,7)),Color("b5a16e"))
		for offset in [-16,-4]:
			_overlay.draw_circle(foot+Vector2(offset,-2),4,Color("28252b"))
			_overlay.draw_arc(foot+Vector2(offset,-2),3,_time*3.0,_time*3.0+PI*1.7,12,Color("a48357"),1.0)
	_identity_marker(foot,"npc",6.0)
	if uses_new_art():_draw_detailed_npc(foot,npc,appearance,pose)
	else:_draw_hero(foot, appearance, str(npc.get("facing","down")), frame,1.0,pose)
	var nearby_player:Dictionary=_state.get("player",{})
	var npc_distance:=Residents.dist(Residents.point(nearby_player),Residents.point(npc))
	if not nearby_player.is_empty() and npc_distance<=2 and _nearest_npc_id==str(npc.id):
		var font:=ThemeDB.fallback_font
		var name:String=str(npc.name)
		_world_string(font,foot-Vector2(65,47 if art_mode!="classic" else 38),name,HORIZONTAL_ALIGNMENT_CENTER,130,10,Color("#e9d5ac"))
	if npc.get("ambient_resident",false):
		var distance:int=Residents.dist(Residents.point(nearby_player),Residents.point(npc))
		var marker:String="!" if npc.get("alert",false) else str(npc.get("requestMark",""))
		if not marker.is_empty() and distance<=5:
			var badge:=foot-Vector2(0,30)
			var hue:=Color("#f18f79") if npc.get("alert",false) else Color("#f2d18f")
			_overlay.draw_rect(Rect2(badge-Vector2(5,7),Vector2(10,12)),Color("#151e24ed"))
			_world_string(ThemeDB.fallback_font,badge+Vector2(-5,2),marker,HORIZONTAL_ALIGNMENT_CENTER,10,9,hue)
		# One speaker at a time per pair; at most two readable lines nearby.
		if npc.has("socialWith") and distance>2 and distance<5 and _speech_count<1:
			var first:bool=str(npc.id)<str(npc.socialWith)
			if first==(int(float(_state.get("time",0))/2.5)%2==0):
				_speech_count+=1
				var line:String=str(npc.get("socialLine",""))
				_world_string(ThemeDB.fallback_font,foot+Vector2(-67,-40),line,HORIZONTAL_ALIGNMENT_CENTER,134,8,Color("#e1d6ba"))
		return
	if npc.has("city_role"):
		if npc_distance>5 and not npc.has("localquest"):return
		var badge:=foot-Vector2(0,31)
		_overlay.draw_rect(Rect2(badge-Vector2(7,7),Vector2(14,12)),Color("#151e24ed"))
		_overlay.draw_rect(Rect2(badge-Vector2(7,7),Vector2(14,12)),Color(npc.color),false,1)
		_world_string(ThemeDB.fallback_font,badge+Vector2(-3,2),("$" if Residents.shop_open(npc,nearby_player) else "×") if merchant else ("!" if npc.has("localquest") and _state.get("player",{}).get("cityQuests",{}).get(npc.localquest,{}).get("stage")!="complete" else "i"),HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color(npc.color))
		return
	var stage: String = _state.get("quest", {}).get("stage", "available")
	if npc.id == "elder" and stage == "complete":
		return
	if _state.get("quest",{}).get("expeditions",{}).get(_map_id,{}).get("stage") == "complete" and not merchant and not story and npc.id != "elder":
		return
	var position := foot - Vector2(0, 27 + int(_time * 2.5) % 2)
	_overlay.draw_rect(Rect2(position - Vector2(5, 6), Vector2(10, 10)), Color("#151e24df"))
	var gold := Color("#f2d18f")
	var quest: Dictionary = _state.get("quest",{})
	var player: Dictionary = _state.get("player",{})
	var marker := "!"
	if story:
		var progress: Dictionary=player.get("sideQuests",{}).get(npc.id,{})
		var q: Dictionary=Living.QUESTS[npc.id]
		if progress.get("stage")=="complete": return
		if progress.get("stage")=="active":
			var ready: bool=Lore.task_ready(q[progress.branch].task,player,progress)
			gold=Color("#9ce5a2") if ready else Color("#9fcee5")
			marker="?" if ready else "…"
		elif player.get("level",1)<q.level: gold=Color("#b2b9c3")
		else: gold=Color("#cdb0ef")
	elif CONTENT.QUESTS.has(_map_id) and CONTENT.QUESTS[_map_id].npc==npc.id:
		var task: Dictionary = CONTENT.QUESTS[_map_id]
		var progress: Dictionary = quest.get("expeditions",{}).get(_map_id,{})
		if player.get("level",1)<task.level and progress.is_empty():
			gold=Color("#b2b9c3")
			marker="!"
		elif progress.get("stage")=="hunt":
			if progress.get("kills",0)>=task.count and player.get("inventory",{}).has(task.token):
				gold=Color("#9ce5a2")
				marker="?"
			else:
				gold=Color("#9fcee5")
				marker="…"
	elif npc.id=="elder" and ((quest.get("stage")=="hunt" and quest.get("kills",0)>=3) or (quest.get("stage")=="warden" and player.get("inventory",{}).has("relic"))):
		gold=Color("#9ce5a2")
		marker="?"
	if merchant and not Residents.shop_open(npc,player):
		_world_string(ThemeDB.fallback_font,position+Vector2(-3,3),"×",HORIZONTAL_ALIGNMENT_LEFT,-1,10,gold)
	elif merchant:
		_overlay.draw_rect(Rect2(position - Vector2(3, 3), Vector2(6, 5)), gold)
		_overlay.draw_line(position + Vector2(0, -4), position + Vector2(0, 3), Color("#97714d"), 1.0)
	else:
		_world_string(ThemeDB.fallback_font,position+Vector2(-3,3),marker,HORIZONTAL_ALIGNMENT_LEFT,-1,10,gold)


func _draw_loot(foot: Vector2, loot: Dictionary) -> void:
	var quality := 0
	for n in loot.get("rolls",{}).values(): quality = clampi(maxi(quality,int(n)),0,3)
	if loot.get("rareCorpse",false): quality=3
	var rarity:int=LootRules.spoils_rarity(loot,CONTENT.ITEMS)
	if quality>0 or rarity>0:
		var hue := Color(LootRules.COLORS[rarity]) if rarity>0 else [Color.TRANSPARENT,Color("#a8e18b"),Color("#a2d7ff"),Color("#efbbff")][quality] as Color
		_overlay.draw_circle(foot+Vector2(0,-3),8,Color(hue,0.20+sin(_time*4)*0.04))
		_overlay.draw_line(foot+Vector2(0,-8),foot+Vector2(0,-22-maxi(quality,rarity)*3),Color(hue,0.70 if rarity>0 else 0.55),2.0 if rarity>0 else 1.8)
		if rarity>=4:
			_overlay.draw_arc(foot+Vector2(0,-3),10,0,TAU,24,Color(hue,0.85),1.4)
			_draw_fx_diamond(foot+Vector2(0,-29-rarity*3),3.0,hue)
	if CONTENT.ENEMY_TYPES.has(loot.get("corpseType")):
		var spec: Dictionary=CONTENT.ENEMY_TYPES[loot.corpseType]
		var shade:=Color(spec.get("tint","#9c8f71")).darkened(0.35)
		var large:bool=_is_boss(loot.corpseType)
		var width:float=24.0 if large else 15.0
		_shadow(foot,width*0.6)
		_overlay.draw_rect(Rect2(foot-Vector2(width*0.5,5),Vector2(width,4)),shade.darkened(0.45))
		_overlay.draw_rect(Rect2(foot-Vector2(width*0.43,9),Vector2(width*0.82,6)),shade)
		_overlay.draw_rect(Rect2(foot+Vector2(width*0.28,-8),Vector2(4,4)),shade.lightened(0.20))
		_overlay.draw_line(foot+Vector2(-width*0.4,-2),foot+Vector2(width*0.4,-2),Color("#593f36"),1)
		_overlay.draw_circle(foot+Vector2(0,-11),2.2,Color("#f3cd85"))
		return
	_shadow(foot, 5.0)
	_overlay.draw_rect(Rect2(foot - Vector2(4, 6), Vector2(8, 6)), Color("#45322f"))
	_overlay.draw_rect(Rect2(foot - Vector2(3, 5), Vector2(6, 4)), Color("#be8a56"))
	_overlay.draw_rect(Rect2(foot - Vector2(2, 7), Vector2(4, 2)), Color("#e2b776"))
	if int(_time * 3.0 + foot.x) % 3 == 0:
		_overlay.draw_rect(Rect2(foot + Vector2(4, -8), Vector2(2, 1)), Color("#ffe3a1"))


func _draw_danger_tiles()->void:
	var view:=Rect2(_camera,_viewport_size/_zoom).grow(24.0)
	for enemy in _state.get("enemies",[]):
		if not enemy.get("alive",false) or float(enemy.get("warning",0))<=0: continue
		var progress:float=clampf(float(enemy.warning)/maxf(0.01,float(enemy.get("warningTotal",1.4))),0,1)
		var kind:String=enemy.get("warningKind","")
		var element:String=AI.tactic_element(kind,enemy.type)
		if kind=="breath":element=Rules.attack_element(enemy.type)
		elif kind=="acid":element="poison"
		var hue:Color=Color(0.83,0.20,0.16) if element in ["","physical"] else Color(Rules.ELEMENTS.get(element,Rules.ELEMENTS.physical).color)
		for tile in enemy.get("warningTiles",[]):
			var base:=_at(tile)*TILE
			if not view.has_point(base): continue
			var rect:=Rect2(base+Vector2.ONE,Vector2(TILE-2,TILE-2))
			# Amber perimeter means danger regardless of the elemental palette.
			_overlay.draw_rect(rect,Color(hue,0.17+0.23*(1.0-progress)))
			_overlay.draw_rect(rect,Color("#ffb477"),false,1.1)
			var inner:=rect.grow(-3.0)
			_overlay.draw_rect(Rect2(inner.position+Vector2(0,inner.size.y-2),Vector2(inner.size.x*(1.0-progress),2)),Color("#ffd69a"))
			var center:=rect.get_center()
			_overlay.draw_line(center-Vector2(3,3),center+Vector2(3,3),Color("#ffd69a99"),1)
			_overlay.draw_line(center+Vector2(-3,3),center+Vector2(3,-3),Color("#ffd69a99"),1)
		var focus:=_foot(Vector2(enemy.warningX,enemy.warningY))-Vector2(0,6)
		if view.has_point(focus):
			_overlay.draw_arc(focus,6, -PI*.5,-PI*.5+TAU*(1.0-progress),16,Color("#ffda9e"),1.6,true)


func _dragon_scale(id:String)->float:
	return CreatureIdentity.magnify(id)


func _draw_enemy(foot: Vector2, enemy: Dictionary, stride: int) -> void:
	var enemy_kind := str(enemy.get("type", "mushling"))
	var targeted: bool = enemy.get("id") == _state.get("targetId")
	var elite: bool=enemy.get("elite",false)
	var rare: bool=enemy.get("rare",false)
	var challenge: bool=Biomes.challenge(enemy)
	var boss: bool = elite or rare or challenge or _is_boss(enemy_kind)
	var minion:bool=enemy.get("rank","")=="minion"
	var marker:="ally" if _state.get("possessions",{}).has(enemy.id) else ("neutral" if Biomes.neutral(enemy) else "enemy")
	_identity_marker(foot,marker,10 if boss else (6 if minion else 7.5))
	if float(enemy.get("counterWindow",0))>0:
		_overlay.draw_arc(foot+Vector2(0,-3),9,0,TAU,20,Color("#a8e9dd"),1.4,true)
		_overlay.draw_circle(foot+Vector2(0,-17),1.8,Color("#fff1b1"))
	if targeted:
		var radius := 12.0 if boss else 7.5
		var arc := PackedVector2Array()
		for index in 25:
			var angle := float(index) / 24.0 * TAU
			arc.append(foot + Vector2(cos(angle) * radius, sin(angle) * 3.0))
		_overlay.draw_polyline(arc, Color("#f29d72"), 1.0)
	var pose:=_pose(enemy,"enemy:"+str(enemy.id),stride,true)
	if minion:pose.scale=Vector2(pose.get("scale",Vector2.ONE))*.78
	# Profile creatures in the atlas face right; mirror only those silhouettes.
	var art:String=CONTENT.ENEMY_TYPES[enemy_kind].get("art","")
	pose.mirror=enemy.get("facing","down")=="left" and (art in ["dragon","beast","serpent","boar","lizard","fox","eel","worm","centipede","larva","leech"] or enemy_kind in ["rat","wolf"])
	var frame:int=pose.frame
	var row: int = Visuals.monster_row(str(enemy.get("art_type",enemy_kind)))
	if row>=0:
		_shadow(foot,10.0 if boss else (5.5 if minion else 7.0))
		var tint:=Color("#c19269") if enemy.has("legendaryEvent") else (Color("#dcb3ff") if rare else (Color("#d2a3ef") if elite else (Color.WHITE.lerp(Biomes.color(enemy),0.28) if challenge else Color.WHITE)))
		tint=tint.lerp(Color("#ff9b84"),float(pose.flash))
		var new_row:=ArtDirection.CREATURE_IDS.find(str(enemy.get("art_type",enemy_kind)))
		if new_row>=0:pose.mirror=enemy.get("facing","down")=="left"
		if uses_new_art() and _draw_regional_enemy(foot,str(enemy.get("art_type",enemy_kind)),boss,tint,pose):pass
		elif uses_new_art() and new_row>=0:_draw_mine_creature(foot,new_row,frame,tint,pose)
		else:_draw_atlas(ENEMIES,foot,posmod(row,2)*4+clampi(frame,0,3),floori(float(row)/2),tint,_dragon_scale(enemy_kind),pose)
	else:
		var spec: Dictionary = CONTENT.ENEMY_TYPES[enemy_kind]
		_draw_new_monster(foot+pose.offset,spec,boss,frame)
	_motion_feedback(foot,pose,Color(Rules.ELEMENTS.get(Rules.attack_element(enemy_kind),Rules.ELEMENTS.physical).color))
	if enemy.id=="era-conclave-general":
		var phase:int=3 if enemy.hp<=enemy.maxHp*.25 else (2 if enemy.hp<=enemy.maxHp*.5 else 1)
		var hue:Color=[Color("#f1dc72"),Color("#fff3bc"),Color("#a5c88d")][phase-1]
		_overlay.draw_arc(foot-Vector2(0,11),18,0,TAU,24,Color(hue,.6),1.8)
		for n in phase:_draw_fx_diamond(foot+Vector2((n-(phase-1)*.5)*7,-46),2.5,hue)
	if enemy.get("aiSummoned",false):
		_overlay.draw_arc(foot-Vector2(0,4),10,0,TAU,24,Color("#9bccb0"),1.0)
		_world_string(ThemeDB.fallback_font,foot+Vector2(-36,-31),"INVOCADO · %ds"%ceili(enemy.get("aiLife",0)),HORIZONTAL_ALIGNMENT_CENTER,72,8,Color("#a9d8ba"))
	if _state.get("possessions",{}).has(enemy.id):
		if uses_new_art():MagicArt.ring(_overlay,foot,14,MagicArt.hue("possess"),.65,_time*.3)
		_overlay.draw_arc(foot-Vector2(0,4),12,0,TAU,24,Color("#e086ec"),1.5)
		_world_string(ThemeDB.fallback_font,foot+Vector2(-35,-40),"POSSESSÃO · %ds"%ceili(_state.possessions[enemy.id].left),HORIZONTAL_ALIGNMENT_CENTER,70,8,Color("#e3a3ee"))
	if enemy.has("trialEvent"):
		_overlay.draw_arc(foot-Vector2(0,4),13,0,TAU,24,Color("#72cecb"),1.6)
		_world_string(ThemeDB.fallback_font,foot+Vector2(-30,-48),"PROVAÇÃO",HORIZONTAL_ALIGNMENT_CENTER,60,8,Color("#a6e8e2"))
	elif enemy.has("legendaryEvent"):
		_overlay.draw_arc(foot-Vector2(0,4),15,0,TAU,28,Color("#f9cb77"),2.0)
		_world_string(ThemeDB.fallback_font,foot+Vector2(-35,-48),"LENDÁRIO",HORIZONTAL_ALIGNMENT_CENTER,70,8,Color("#ffe0a6"))
	elif enemy.get("eventEnemy",false):
		_overlay.draw_arc(foot-Vector2(0,4),11,0,TAU,24,Color("#ddaa7b"),1.4)
		_world_string(ThemeDB.fallback_font,foot+Vector2(-14,-30),"AMEAÇA",HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color("#ffd3a6"))
	if rare:
		_overlay.draw_arc(foot-Vector2(0,4),12,0,TAU,24,Color("#c998f6"),1.5)
		_world_string(ThemeDB.fallback_font,foot+Vector2(-11,-39),"RARO",HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color("#e9baff"))
	elif challenge:
		var hue: Color=Biomes.color(enemy)
		_overlay.draw_arc(foot-Vector2(0,4),13 if enemy.rank=="elite" else 10,0,TAU,24,hue,1.6)
		var tag: String=Biomes.rank_name(enemy).to_upper()
		_world_string(ThemeDB.fallback_font,foot+Vector2(-40,-39),tag,HORIZONTAL_ALIGNMENT_CENTER,80,8,hue)
	elif minion:
		var hue:=Biomes.color(enemy)
		_overlay.draw_arc(foot-Vector2(0,2),6.5,0,TAU,18,Color(hue,.8),1.2)
		_world_string(ThemeDB.fallback_font,foot+Vector2(-25,-30),"MINION",HORIZONTAL_ALIGNMENT_CENTER,50,8,hue)
	elif elite:
		_overlay.draw_arc(foot-Vector2(0,4),10,0,TAU,20,Color("#d2a3ef"),1.3)
		_world_string(ThemeDB.fallback_font,foot+Vector2(-10,-38),"VIGIA",HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color("#d2a3ef"))
	if enemy.get("enraged",false):
		_overlay.draw_arc(foot+Vector2(0,-10),14,0,TAU,20,Color("#e7564b9c"),1.3)
		for i in 4:
			var spark := foot+Vector2(sin(_time*5+i)*12,-8-fposmod(_time*25+i*8,30))
			_overlay.draw_rect(Rect2(spark.floor(),Vector2(2,2)),Color("#ffb067"))
	_draw_afflictions(foot,enemy)
	if float(enemy.get("shotTimer",0))>0:
		var aim := _foot(Vector2(enemy.shotX,enemy.shotY))-Vector2(0,3)
		var hue := Color(Rules.ELEMENTS[Rules.attack_element(enemy_kind)].color)
		_overlay.draw_circle(aim,7,Color(hue,0.19))
		_overlay.draw_arc(aim,9,0,TAU,24,hue,1.5)
		_overlay.draw_line(foot-Vector2(0,10),aim,Color(hue,0.60),1)
	if enemy.get("dot",0.0)>0:
		_overlay.draw_rect(Rect2(foot+Vector2(-3,-28),Vector2(6,3)),Color("#f5ae65"))
	var channeling:bool=float(enemy.get("aiCastTime",0))>0
	if channeling or (float(enemy.get("warning",0))>0 and enemy.has("warningKind")):
		var kind:String=enemy.get("aiCastKind","") if channeling else enemy.warningKind
		var label:String=AI.MOVES.get(kind,AI.MOVES.burst).name
		var progress:float=clampf(float(enemy.get("aiCastTime",0) if channeling else enemy.warning)/maxf(0.01,float(enemy.get("aiCastTotal",1.4) if channeling else enemy.get("warningTotal",1.4))),0,1)
		var meter:=Rect2(foot+Vector2(-13,-49 if boss else -32),Vector2(26,3))
		_overlay.draw_rect(meter,Color("#391e24"))
		_overlay.draw_rect(Rect2(meter.position,Vector2(meter.size.x*progress,3)),Color("#a6dfb0") if channeling else Color("#ffb66c"))
		_world_string_outline(ThemeDB.fallback_font,meter.position+Vector2(-22,-3),label,HORIZONTAL_ALIGNMENT_CENTER,70,8,2,Color("#21191b"))
		_world_string(ThemeDB.fallback_font,meter.position+Vector2(-22,-3),label,HORIZONTAL_ALIGNMENT_CENTER,70,8,Color("#ffd6a4"))
	if targeted or enemy.hp < enemy.maxHp:
		var width := 22.0 if boss else 15.0
		var height:float=(40.0 if boss else 24.0)*_dragon_scale(enemy_kind)
		var mine_index:=ArtDirection.CREATURE_IDS.find(str(enemy.get("art_type",enemy_kind)))
		if uses_new_art() and mine_index>=0:height=maxf(height,ArtDirection.CREATURE_SIZES[mine_index].y+4)
		elif uses_new_art():height=maxf(height,RegionalArt.enemy_size(enemy_kind,boss).y+2)
		var bar := Rect2(foot - Vector2(width / 2,height), Vector2(width, 3))
		var fraction := clampf(float(enemy.hp) / maxf(1.0, float(enemy.maxHp)), 0.0, 1.0)
		_overlay.draw_rect(bar, Color("#211c24"))
		_overlay.draw_rect(Rect2(bar.position + Vector2.ONE, Vector2((width - 2.0) * fraction, 1)), Color("#d8585b"))


func _shadow(foot: Vector2, radius: float) -> void:
	var stretch := Vector2(radius * 2.75, radius * 0.95)
	_overlay.draw_texture_rect(_contact_shadow, Rect2(foot + Vector2(1.5, 0.75) - stretch / 2.0, stretch), false)

func _create_fog() -> void:
	_fog = ColorRect.new()
	_fog.name = "BrumaEmCamadas"
	_fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fog.z_index = 2
	add_child(_fog)
	# Screen-sampling shaders require a screen-size GPU copy every frame.
	# On Android use a normal alpha overlay with the same regional palette.
	if _safe_rendering:
		_fog.color=Color(0,0,0,0)
		return
	var clouds := FastNoiseLite.new()
	clouds.seed = 647
	clouds.frequency = 0.021
	clouds.fractal_octaves = 4
	var pattern := NoiseTexture2D.new()
	pattern.noise = clouds
	pattern.width = 256
	pattern.height = 256
	pattern.seamless = true
	_fog_material = ShaderMaterial.new()
	_fog_material.shader = FOG_SHADER
	_fog_material.set_shader_parameter("cloud_pattern", pattern)
	_fog_material.set_shader_parameter("fine_wisps", not _mobile_rendering)
	_fog.material = _fog_material

func _torch_active(player: Dictionary) -> bool:
	return bool(player.get("torchLit", false)) and float(player.get("torchTime", 0)) > 0


func _update_fog(foot: Vector2, weather: String) -> void:
	var visible := _visible_playfield()
	_fog.position = visible.position
	_fog.size = visible.size
	var density: float = FOG_DENSITY.get(weather, 0.18)
	_horror = _regional_horror(_map_id,weather)
	if _safe_rendering:
		var color:Color=FOG_COLOR.get(weather,FOG_COLOR.clear)
		var lit:=not _menu and _torch_active(_state.get("player",{}))
		color.a=density*(0.18 if lit else 0.38)
		_fog.color=color
		return
	_fog_material.set_shader_parameter("camera_origin", _camera)
	_fog_material.set_shader_parameter("camera_extent", _viewport_size / _zoom)
	_fog_material.set_shader_parameter("traveler", foot - _camera)
	_fog_material.set_shader_parameter("fog_color", FOG_COLOR.get(weather, FOG_COLOR.clear))
	_fog_material.set_shader_parameter("haze", maxf(density, 0.28) if _menu else density)
	_fog_material.set_shader_parameter("tunnel", 1.0 if weather == "cave" else 0.0)
	var lit := not _menu and _torch_active(_state.get("player", {}))
	_fog_material.set_shader_parameter("torchlit", lit)
	_fog_material.set_shader_parameter("torch_origin", foot + TORCH_OFFSET - _camera)
	_fog_material.set_shader_parameter("torch_radius", TORCH_RADIUS)
	var darkness := 1.0 if weather in ["cave", "ash", "storm"] else 1.0 - _daylight
	_fog_material.set_shader_parameter("torch_strength", lerpf(0.22, 1.0, darkness))
	_fog_material.set_shader_parameter("torch_edge_strength", darkness)
	var sky_strength := 0.76 if _mobile_rendering else 1.0
	if weather in ["ash", "cave", "sand", "storm"]:
		sky_strength = 0.0
	_fog_material.set_shader_parameter("sky_strength", sky_strength)
	_fog_material.set_shader_parameter("daylight", _daylight)
	_fog_material.set_shader_parameter("elapsed", _time)
	_horror = _regional_horror(_map_id, weather)
	_fog_material.set_shader_parameter("horror", _horror)
	# Regional grading follows the existing biome/weather palette; it is
	# deliberately subtle and has no effect on simulation or saved state.
	var grade_warmth := 0.018 if weather in ["sand", "ash"] else (0.010 if weather in ["clear", "coast"] else -0.006)
	_fog_material.set_shader_parameter("grade_strength", 0.11 + _horror * 0.055)
	_fog_material.set_shader_parameter("grade_contrast", 1.025 + _horror * 0.018)
	_fog_material.set_shader_parameter("grade_saturation", 1.045 if weather not in ["ash", "cave"] else 0.96)
	_fog_material.set_shader_parameter("grade_warmth", grade_warmth)
	_fog_material.set_shader_parameter("volumetric_strength", 0.82 if weather in ["mist", "rain", "coast"] else 0.68)
	_fog_material.set_shader_parameter("fine_glow", true)
	var full := get_viewport_rect().size
	var inset := Vector2.ONE / full
	_fog_material.set_shader_parameter("screen_min", visible.position / full + inset)
	_fog_material.set_shader_parameter("screen_max", visible.end / full - inset)


func _draw_weather() -> void:
	var dimensions := _viewport_size / _zoom
	var weather: String = Calendar.weather(CONTENT.MAPS[_map_id],_state.get("player",{}))
	if weather in ["snow", "rain", "storm", "sand", "ash"]:
		var tint := Color("#d8e9eea0") if weather == "snow" else (Color("#e0ad6b88") if weather in ["sand", "ash"] else Color("#93c9e588"))
		for i in (40 if _mobile_rendering else 78):
			var pos := _camera + Vector2(fposmod(i * 47.0 + _time * (23.0 if weather in ["sand", "ash"] else 8.0), dimensions.x), fposmod(i * 73.0 + _time * (12.0 if weather in ["snow", "sand", "ash"] else 125.0), dimensions.y))
			if weather in ["rain", "storm"]:
				_overlay.draw_line(pos, pos + Vector2(-2, 7), tint, 0.65)
				if i%5==0:
					var ripple:float=fposmod(_time*2.0+float(i)*.13,1.0)
					_overlay.draw_arc(pos,1.0+ripple*2.0,0,TAU,8,Color(tint,(1.0-ripple)*0.22),0.5)
			else:
				_overlay.draw_rect(Rect2(pos.round(), Vector2.ONE * (2 if i % 3 == 0 else 1)), tint)
	var hue: Color = FOG_COLOR.get(weather, FOG_COLOR.clear)
	if weather in ["mist","cave","ash","storm"]:
		for band in (3 if _safe_rendering else 5):
			var x:=fposmod(float(band)*83.0+_time*4.5,dimensions.x)
			var y:=fposmod(float(band)*53.0+cos(_time*.55+band)*9.0,dimensions.y)
			var wide:=Vector2(34.0+band*5.0,3.0)
			_overlay.draw_texture_rect(_lamp_halo,Rect2(_camera+Vector2(x,y)-wide*.5,wide),false,Color(hue,.09))
	for index in (12 if _mobile_rendering else 24):
		var depth := 0.45 + float(index % 4) * 0.18
		var origin := Vector2(83.0 * index + 11.0, index * 59.0 + 17.0)
		var motion := Vector2(_time * 3.5, cos(_time * 0.72 + index) * 9.0)
		var drift := origin + motion * depth - _camera * depth
		var position := _camera + Vector2(fposmod(drift.x, dimensions.x), fposmod(drift.y, dimensions.y))
		var opacity := (0.09 + 0.4 * pow(maxf(0.0, sin(_time + index)), 2.0)) * depth
		_overlay.draw_rect(Rect2(position.round(), Vector2.ONE), Color(hue.lightened(0.35), opacity))

func _draw_lamp_particles() -> void:
	for lamp in _visible_lamps:
		var cold: bool = lamp.cold
		var foot := _foot(Vector2(lamp.cell)) - Vector2(0, 12)
		var tint := Color("#a0e0e0") if cold else Color("#ffce92")
		for index in (2 if cold else 5):
			var age := fposmod(_time * (0.3 if cold else 0.64) + index * 0.23 + foot.x * 0.017, 1.0)
			var bend := sin(age * 3.5 + index * 5.0) * (2.0 + age * 6.0)
			var location := (foot + Vector2(bend, - age * (15.0 + index * 3.0))).round()
			_overlay.draw_rect(Rect2(location, Vector2.ONE), Color(tint, sin(age * PI) * 0.84))

func _draw_lamp_halos() -> void:
	var visible := Rect2(_camera, _viewport_size / _zoom).grow(24.0)
	for lamp in _map_lamps[_map_id]:
		var origin := _foot(Vector2(lamp.cell)) - Vector2(0, 15)
		if not visible.has_point(origin):
			continue
		var cold: bool = lamp.cold
		var pulse := 1.0 if cold else 0.87 + 0.13 * sin(_time * 8.7 + origin.x)
		var radius := Vector2(23.0, 19.0) * pulse
		var light := Color("#66bdd83b") if cold else Color("#fbad525e")
		_overlay.draw_texture_rect(_lamp_halo, Rect2(origin - radius, radius * 2.0), false, light)


func _draw_effect(foot: Vector2, effect: Dictionary) -> void:
	var kind := str(effect.get("kind", ""))
	# Exact affected cells from the authoritative local executor, not a second hit calculation.
	var cells:Array=effect.get("vocationCells",[])
	if not cells.is_empty():
		var hue:Color=Color(Rules.ELEMENTS.get(str(effect.get("element","physical")),Rules.ELEMENTS.physical).color)
		var fade:float=clampf(float(effect.get("ttl",0))/.5,0.0,1.0)
		for cell in cells:
			if not cell is Dictionary:continue
			var tile:Vector2=Vector2(float(cell.x),float(cell.y))*TILE
			_overlay.draw_rect(Rect2(tile+Vector2(1,1),Vector2(TILE-2,TILE-2)),Color(hue,.16*fade))
			_overlay.draw_rect(Rect2(tile+Vector2(1,1),Vector2(TILE-2,TILE-2)),Color(hue,.60*fade),false,1.0)
	if not cells.is_empty() and int(effect.get("area",0))>0:
		VocationArt.draw_area(_overlay,foot,str(effect.get("visualSpellId","")),1.0-clampf(float(effect.ttl)/.5,0,1),float(32+int(effect.area)*16))
	if str(effect.get("visualSpellId",""))=="vocation_dragonkin_mystic_4" and effect.has("originX"):
		var source:Vector2=_foot(Vector2(float(effect.originX),float(effect.originY)))
		var age:float=1.0-clampf(float(effect.ttl)/.5,0,1)
		var head:Vector2=source.lerp(foot,age)
		var dir:Vector2=source.direction_to(foot)
		if dir==Vector2.ZERO:dir=Vector2.RIGHT
		var cross:Vector2=dir.orthogonal()
		var dragon:PackedVector2Array=PackedVector2Array([head+dir*9,head-dir*2+cross*5,head-dir*12+cross*10,head-dir*7,head-dir*12-cross*10,head-dir*2-cross*5])
		_overlay.draw_colored_polygon(dragon,Color("#faaa64",.85*(1.0-age)))
		_overlay.draw_circle(head+dir*4,2,Color("#ffeab0",1.0-age))
	if kind=="motion":
		if effect.get("motionAction","")=="dodge" and effect.has("endX"):
			var age:=1.0-clampf(float(effect.ttl)/.38,0,1)
			var end:=_foot(Vector2(effect.endX,effect.endY))-Vector2(0,5)
			var start:=foot-Vector2(0,5)
			var direction:=start.direction_to(end)
			for i in range(3):
				var offset:=direction.orthogonal()*(i-1)*3.0
				_overlay.draw_line(start.lerp(end,age*.48)+offset,end-direction*(7+i*3)+offset,Color("#b9e4db",(1.0-age)*.55),1.2,true)
			return
		if effect.get("motionAction","")=="strike":
			var age:=1.0-clampf(float(effect.ttl)/maxf(.01,float(effect.motionDuration)),0,1)
			var aim:=Vector2(float(effect.motionDX),float(effect.motionDY)).normalized()
			if aim!=Vector2.ZERO:
				_draw_blade_sweep(foot-Vector2(0,8)+aim*8,aim.angle(),16,age,false)
		return
	if kind=="weapon_trait":
		var age:=1.0-clampf(float(effect.ttl)/.64,0,1)
		var hue:=Color(Rules.ELEMENTS.get(effect.get("element","physical"),Rules.ELEMENTS.physical).color)
		_draw_spell_impact(foot-Vector2(0,9),str(effect.element),hue,6+age*16,age)
		_world_string_outline(ThemeDB.fallback_font,foot+Vector2(-60,-35-age*8),str(effect.text),HORIZONTAL_ALIGNMENT_CENTER,120,8,2,Color("#161c24"))
		_world_string(ThemeDB.fallback_font,foot+Vector2(-60,-35-age*8),str(effect.text),HORIZONTAL_ALIGNMENT_CENTER,120,8,Color(hue,1.0-age*.8))
		return
	if kind in ["rune_burst", "enemy_bolt"]:
		_draw_spell(foot, effect, kind == "rune_burst")
		return
	if kind=="enemy_impact":
		var alpha:float=clampf(float(effect.ttl)/0.34,0,1)
		var hue:Color=Color(Rules.ELEMENTS[effect.element].color) if Rules.ELEMENTS.has(effect.get("element","")) else Color("#ff7a40")
		var view:=Rect2(_camera,_viewport_size/_zoom).grow(24)
		for tile in effect.get("tiles",[]):
			if not view.has_point(_at(tile)*TILE):continue
			var rect:=Rect2(_at(tile)*TILE+Vector2.ONE,Vector2(TILE-2,TILE-2))
			_overlay.draw_rect(rect,Color(hue,alpha*0.38) if Rules.ELEMENTS.has(effect.get("element","")) else Color(1,0.48,0.25,alpha*0.38))
			_overlay.draw_rect(rect,Color(hue.lerp(Color.WHITE,0.35),alpha) if Rules.ELEMENTS.has(effect.get("element","")) else Color(1,0.78,0.48,alpha),false,1.5)
		return
	if kind == "blast":
		var age := 1.0 - clampf(float(effect.get("ttl", 0.84)) / 0.84, 0.0, 1.0)
		var radius := lerpf(8.0, 52.0, 1.0 - (1.0 - age) * (1.0 - age))
		var dust := PackedVector2Array()
		for i in range(25):
			var offset := Vector2.from_angle(TAU * i / 24.0) * radius
			dust.append(foot + offset * Vector2(1, 0.72))
		_overlay.draw_polyline(dust, Color(0.38, 0.12, 0.12, (1.0 - age) * 0.56), 3.1, true)
		_overlay.draw_polyline(dust, Color(0.9, 0.49, 0.31, (1.0 - age) * 0.78), 1.1, true)
		return
	if kind in ["strike", "ability"]:
		_draw_strike(foot, effect, kind == "ability")
		return
	if effect.has("blood"):
		var life := clampf(float(effect.get("ttl", 0.0)) / 0.84, 0.0, 1.0)
		var age_blood := 1.0-life
		for i in 8:
			var direction := Vector2.from_angle(float(i) * 2.39996)
			var point := (foot + Vector2(0, -9) + direction * age_blood * 18.0 + Vector2(0, age_blood*age_blood*15.0)).round()
			_overlay.draw_rect(Rect2(point, Vector2(2, 2 if i%3 == 0 else 1)), Color(0.67, 0.055, 0.085, life))
	var vocation_id:String=str(effect.get("visualSpellId",""))
	if vocation_id.begins_with("vocation_"):
		var spec:Dictionary=VocationArt.profile(vocation_id)
		var hue:Color=Color(Rules.ELEMENTS.get(str(spec.get("element","physical")),Rules.ELEMENTS.physical).color)
		VocationArt.draw_signature(_overlay,vocation_id,foot,foot-Vector2(0,8),1.0-clampf(float(effect.get("ttl",.84))/.84,0.0,1.0),hue,_safe_rendering)
	var phrase := str(effect.get("text", ""))
	var age := 1.0 - clampf(float(effect.get("ttl", 0.8)) / 0.84, 0.0, 1.0)
	var tint := Color("#ffc389")
	if kind in ["heal", "level", "loot", "reward"]:
		tint = Color("#e7dd8f") if kind == "loot" else Color("#bce39b")
	elif kind == "skill":
		tint = Color("#bce5e9")
	elif kind == "hurt":
		tint = Color("#fa8183")
	var element := str(effect.get("element", ""))
	if uses_new_art():
		var magic:String=str(effect.get("visualSpell",""))
		if magic.is_empty() and kind=="heal" and effect.get("motionAction","")=="heal":magic="heal"
		if not magic.is_empty() and MagicArt.supported(magic):
			MagicArt.burst(_overlay,_lamp_halo,foot-Vector2(0,3),magic,age,1,_safe_rendering,str(effect.get("visualSpellId","")))
	if Rules.ELEMENTS.has(element) and not (kind == "hurt" and element == "physical"):
		tint = Color(Rules.ELEMENTS[element].color)
	if kind=="heal" and effect.get("motionAction","")=="heal":
		var center:=foot-Vector2(0,5)
		for i in (3 if _safe_rendering else 5):
			var phi:=i*TAU/(3 if _safe_rendering else 5)+age*4
			var point:Vector2=(center+Vector2(cos(phi)*7,sin(phi)*4-age*16)).round()
			_overlay.draw_rect(Rect2(point,Vector2(2,2)),Color(Color("#b5efb2"),1.0-age))
	if age < 0.5 and(kind in ["hurt", "skill", "heal"] or(kind == "damage" and element not in ["", "physical"])):
		var flow := Vector2.UP if kind == "heal" else Vector2.DOWN
		_draw_impact(foot - Vector2(0, 8), flow, tint, age * 2.0)
	if phrase.is_empty():
		return
	var font := ThemeDB.fallback_font
	var size := 9 if kind == "loot" else 11
	var width := font.get_string_size(phrase, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var origin := (foot - Vector2(width / 2.0, 23.0 + age * 13.0)).round()
	var alpha := Color(tint, 1.0 - age * age)
	_world_string_outline(font, origin, phrase, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 2, Color(0.07, 0.07, 0.1, alpha.a))
	_world_string(font, origin, phrase, HORIZONTAL_ALIGNMENT_LEFT, -1, size, alpha)

func _draw_strike(foot: Vector2, effect: Dictionary, ability: bool) -> void:
	var origin := _foot(Vector2(float(effect.get("originX", effect.x)), float(effect.get("originY", effect.y)))) - Vector2(0, 10)
	var target := foot - Vector2(0, 10)
	var age := 1.0 - clampf(float(effect.get("ttl", 0.25)) / maxf(.01,float(effect.get("motionDuration",.25))), 0.0, 1.0)
	var class_id := str(effect.get("classId", "guardian"))
	var branch:String=CONTENT.ITEMS.get(effect.get("weaponId",""),{}).get("branch","sword" if class_id=="guardian" else ("bow" if class_id=="scout" else "staff"))
	var direction := origin.direction_to(target)
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	var shade:=GearIdentity.hue(CONTENT.ITEMS.get(effect.get("weaponId",""),{}))
	var spell_id:String=str(effect.get("visualSpellId",""))
	if not spell_id.is_empty():
		var design:=MagicArt.signature(spell_id)
		MagicArt.ring(_overlay,target,6.0+float(design%5),shade,(1.0-age)*.65,age+float(design%17)*.13)
	if class_id == "guardian":
		match branch:
			"spear":
				var tip:=origin.lerp(target,minf(1.0,age*2.3))
				_overlay.draw_line(origin,tip,Color("d5c5a3"),2.8*(1.0-age))
				_draw_fx_diamond(tip,3.5,Color("e2d6bf"))
			"dagger":
				_draw_blade_sweep(origin.lerp(target,.35)+direction.orthogonal()*3,direction.angle()-.35,7.0,age,false)
				_draw_blade_sweep(origin.lerp(target,.6)-direction.orthogonal()*3,direction.angle()+.35,7.0,age,false)
			"axe":
				_draw_blade_sweep(origin.lerp(target,.5),direction.angle()+.35,origin.distance_to(target)+5,age,true)
				_overlay.draw_circle(target,4.0*(1.0-age),Color("d6aa75"))
			"greatsword":
				_draw_blade_sweep(origin.lerp(target,.5),direction.angle()-.22,origin.distance_to(target)+10,age,true)
			_:_draw_blade_sweep(origin.lerp(target, 0.46), direction.angle(), origin.distance_to(target), age, ability)
		_draw_impact(target, direction, shade, age)
		return
	var head := origin.lerp(target, minf(1.0, age / 0.59))
	var tail := head - direction * minf(head.distance_to(origin), 17.0 if ability else 10.0)
	var opacity := lerpf(0.9, 0.0, smoothstep(0.55, 1.0, age))
	_overlay.draw_line(tail, head, Color(shade.darkened(0.45), opacity * 0.7), 3.0 if ability else 2.0, true)
	if class_id == "scout":
		var wing := direction.orthogonal()
		if branch=="crossbow":
			_overlay.draw_line(head-direction*7,head,Color("c8d9de"),2.2)
			_overlay.draw_line(head-direction*3-wing*2,head-direction*3+wing*2,Color("86b5c3"),1.5)
		_overlay.draw_line(tail, head, Color(shade, opacity), 1.0, true)
		_overlay.draw_colored_polygon(PackedVector2Array([
			head + direction * 3.0, head - direction * 1.8 + wing * 1.6,
			head - direction * 1.8 - wing * 1.6,
		]), Color("#f8dfb8", opacity))
	else:
		_overlay.draw_line(tail, head, Color(shade, opacity), 1.5, true)
		_draw_fx_diamond(head, 3.0 if ability else 2.1, Color(shade.lightened(0.32), opacity))
	if age > 0.53:
		var impact_age := (age - 0.53) / 0.47
		_draw_impact(target, direction, shade, impact_age)
		if ability and class_id == "mystic":
			_overlay.draw_arc(target, 3.0 + impact_age * 8.0, 0.0, TAU, 15, Color(shade, (1.0 - impact_age) * 0.62), 1.0, true)

func _draw_blade_sweep(center: Vector2, heading: float, reach: float, age: float, ability: bool) -> void:
	var sweep := heading - 1.25 + age * 1.65
	var radius := clampf(reach * 0.53, 7.0, 19.0) + age * 2.0 + (2.0 if ability else 0.0)
	var edge := PackedVector2Array()
	var back := PackedVector2Array()
	for i in range(9):
		var t := i / 8.0
		var unit := Vector2.from_angle(sweep + t * 1.87)
		var width := 0.4 + sin(t * PI) * (5.0 if ability else 3.15)
		edge.append(center + unit * radius)
		back.append(center + unit * (radius - width))
	var ribbon := edge.duplicate()
	back.reverse()
	ribbon.append_array(back)
	var remaining := 1.0 - age
	_overlay.draw_arc(center, radius - 2.4, sweep - 0.35, sweep + 1.22, 8, Color(0.66, 0.34, 0.21, remaining * 0.42), 2.3, true)
	_overlay.draw_colored_polygon(ribbon, Color(0.89, 0.51, 0.28, remaining * 0.68))
	_overlay.draw_polyline(edge, Color(1.0, 0.87, 0.68, remaining * 0.94), 1.15, true)

func _draw_impact(center: Vector2, direction: Vector2, shade: Color, age: float) -> void:
	if age >= 1.0:
		return
	var alpha := (1.0 - age) * 0.82
	var count := 3 if _mobile_rendering else 4
	for i in range(count):
		var angle := (i - (count - 1) * 0.5) * 0.53
		var ray := direction.rotated(angle)
		var tip := center + ray * (2.0 + age * (12.0 + float(i % 2) * 5.0))
		_overlay.draw_line(tip - ray * (2.0 + age * 2.0), tip, Color(shade, alpha), 1.0, true)

func _draw_spell(foot: Vector2, effect: Dictionary, rune: bool) -> void:
	var element := str(effect.get("element", "physical"))
	var hue := Color(Rules.ELEMENTS.get(element, Rules.ELEMENTS.physical).color)
	var lifespan := 0.5 if rune else 0.3
	var age := 1.0 - clampf(float(effect.get("ttl", lifespan)) / lifespan, 0.0, 1.0)
	var source := _foot(Vector2(effect.originX, effect.originY)) - Vector2(0, 12)
	var target := foot - Vector2(0, 9)
	var vocation_id:String=str(effect.get("visualSpellId",""))
	if vocation_id.begins_with("vocation_"):
		VocationArt.draw_signature(_overlay,vocation_id,source,target,age,hue,_safe_rendering)
	if uses_new_art() and MagicArt.supported(element):
		MagicArt.cast(_overlay,_lamp_halo,source,target,element,age,int(effect.get("area",0)),_safe_rendering,str(effect.get("visualSpellId","")))
		return
	var direction := source.direction_to(target)
	var orb := source.lerp(target, minf(1.0, age / 0.43))
	var trail := orb - direction * minf(orb.distance_to(source), 21.0 if rune else 14.0)
	var alpha := 1.0 - smoothstep(0.35, 0.86, age)
	if age < 0.86:
		if element == "lightning" and trail.distance_squared_to(orb) > 1.0:
			var bolt := PackedVector2Array([trail])
			for i in range(1, 6):
				var t := i / 6.0
				var branch := sin(t * PI) * (2.8 if i % 2 == 0 else -2.8)
				bolt.append(trail.lerp(orb, t) + direction.orthogonal() * branch)
			bolt.append(orb)
			_overlay.draw_polyline(bolt, Color(hue.darkened(0.5), alpha * 0.72), 3.0, true)
			_overlay.draw_polyline(bolt, Color(hue, alpha * 0.93), 1.35, true)
		else:
			_overlay.draw_line(trail, orb, Color(hue.darkened(0.26), alpha * 0.56), 3.3, true)
			_overlay.draw_line(trail.lerp(orb, 0.35), orb, Color(hue, alpha * 0.88), 1.2, true)
			match element:
				"fire":
					_overlay.draw_colored_polygon(PackedVector2Array([orb+direction*4,orb-direction*4+direction.orthogonal()*3,orb-direction*2,orb-direction*4-direction.orthogonal()*3]),Color(hue,alpha))
					_overlay.draw_rect(Rect2(orb.round()-Vector2.ONE,Vector2(2,2)),Color("#ffe5a3"))
				"ice":
					_draw_fx_diamond(orb,4.3,Color(hue,alpha));_draw_fx_diamond(orb-direction*4,2.4,Color("#e6fbff",alpha))
				"poison":
					_overlay.draw_circle(orb,3,Color(hue,.8*alpha));_overlay.draw_circle(orb-direction*3+direction.orthogonal()*2,1.4,Color(hue.lightened(.3),alpha))
				"shadow":
					_overlay.draw_circle(orb,3.5,Color("#241932"));_overlay.draw_arc(orb,4.5,age*8,age*8+PI*1.6,12,Color(hue,alpha),1.4)
				"earth":
					_overlay.draw_rect(Rect2(orb.round()-Vector2(3,3),Vector2(6,5)),Color(hue.darkened(.28),alpha));_overlay.draw_rect(Rect2(orb.round()-Vector2(2,3),Vector2(3,2)),Color(hue,alpha))
				_:_draw_fx_diamond(orb,3.4 if rune else 2.4,Color(hue.lightened(.28),alpha*.86))
	if age<.50 and direction!=Vector2.ZERO:
		for i in (2 if _safe_rendering else 4):
			var point:Vector2=(orb-direction*(3+i*3)+direction.orthogonal()*sin(age*15+i*2)*(2+i*.6)).round()
			_overlay.draw_rect(Rect2(point,Vector2(1.5,1.5)),Color(hue,alpha*(1.0-i*.13)))
	if age > 0.33:
		var impact_age := (age - 0.33) / 0.67
		var radius := lerpf(4.0, 23.0 if int(effect.get("area", 0)) > 0 else 13.0, impact_age)
		_draw_spell_impact(target, element, hue, radius, impact_age)

func _draw_spell_impact(center: Vector2, element: String, hue: Color, radius: float, age: float) -> void:
	if uses_new_art() and MagicArt.supported(element):
		MagicArt.burst(_overlay,_lamp_halo,center,element,age,1 if radius>15 else 0,_safe_rendering)
		return
	var alpha := (1.0 - age) * 0.8
	match element:
		"ice", "light":
			var scale := 0.46 if element == "ice" else 0.59
			var rotation := -0.3 if element == "ice" else 0.0
			for i in range(4):
				var ray := Vector2.from_angle(i * PI / 2.0 + rotation)
				var base := center + ray * (radius * 0.34)
				var wing := ray.orthogonal() * (1.0 + (1.0 - age) * 1.1)
				_overlay.draw_colored_polygon(PackedVector2Array([
					base - wing, base + ray * radius * scale, base + wing, base - ray * 1.7,
				]), Color(hue, alpha))
			_overlay.draw_arc(center, radius * 0.55, 0.0, TAU, 16, Color(hue, alpha * 0.48), 1.0, true)
		"earth":
			_overlay.draw_arc(center, radius*.7,0,TAU,16,Color(hue,alpha*.55),1)
			for i in (3 if _safe_rendering else 5):
				var ray:=Vector2.from_angle(i*2.39996)
				var point:Vector2=(center+ray*radius*.75-Vector2(0,sin(age*PI)*5)).round()
				_overlay.draw_rect(Rect2(point,Vector2(3,2)),Color(hue.darkened(.24),alpha))
				_overlay.draw_rect(Rect2(point,Vector2(2,1)),Color(hue.lightened(.32),alpha))
		"shadow":
			_overlay.draw_circle(center, radius * 0.49, Color(0.15, 0.11, 0.22, alpha * 0.7))
			_overlay.draw_arc(center, radius, age, age + 4.4, 19, Color(hue, alpha * 0.85), 1.2, true)
			_overlay.draw_arc(center, radius * 0.69, - age - 0.8, - age + 2.7, 12, Color(hue, alpha * 0.53), 1.0, true)
		"poison":
			var count := 3 if _mobile_rendering else 5
			for i in range(count):
				var bubble := center + Vector2.from_angle(i * TAU / count + 0.24) * radius * 0.84 - Vector2(0, age * 3.0)
				_overlay.draw_circle(bubble, 2.1 + i % 2, Color(hue.darkened(0.25), alpha * 0.39))
				_overlay.draw_arc(bubble, 2.1 + i % 2, PI, TAU, 5, Color(hue, alpha * 0.85), 1.0)
		"fire":
			_overlay.draw_arc(center, radius * 0.77, 0.24, 3.01, 12, Color(hue.darkened(0.14), alpha * 0.72), 1.2, true)
			for i in range(3):
				var base := center + Vector2((i - 1) * radius * 0.43, 1.5)
				var lift := radius * (0.83 if i == 1 else 0.57)
				_overlay.draw_colored_polygon(PackedVector2Array([
					base - Vector2(1.4, 0), base + Vector2(-1.7, - lift * 0.55),
					base + Vector2(2.4, - lift), base + Vector2(1.8, - lift * 0.28),
				]), Color(hue if i != 1 else hue.lightened(0.31), alpha))
		_:
			_overlay.draw_arc(center, radius, -0.3, 4.25, 18, Color(hue, alpha * 0.74), 1.25, true)
			_draw_impact(center, Vector2.UP, hue, age)

func _draw_fx_diamond(center: Vector2, radius: float, tint: Color) -> void:
	_overlay.draw_colored_polygon(PackedVector2Array([
		center + Vector2.UP * radius, center + Vector2.RIGHT * radius,
		center + Vector2.DOWN * radius, center + Vector2.LEFT * radius,
	]), tint)


func _is_boss(id: String) -> bool:
	return CONTENT.ENEMY_TYPES.get(id,{}).get("boss",id in ["warden","treant","colossus","eclipse_lord"])


func _draw_resource(foot: Vector2, data: Dictionary) -> void:
	var available: bool = _state.get("player",{}).get("resourceCooldowns",{}).get(data.id,0) <= Time.get_unix_time_from_system()
	if uses_new_art() and data.kind in ["mining","woodcutting","herbalism"]:
		var map:Dictionary=CONTENT.MAPS[_map_id]
		var token:String={"mining":"c","woodcutting":"T","herbalism":"b"}[data.kind]
		var shade:=Color.WHITE if available else Color(.55,.58,.55,.7)
		if RegionalArt.original(map):
			var art:=ArtDirection.prop_index(_map_id,token,0)
			_draw_art_prop(foot,art,ArtDirection.prop_size(art,0)*.68,shade)
		else:
			var art:=RegionalArt.prop_index(map,token,0)
			_draw_regional_prop(foot,art,RegionalArt.prop_size(art,0)*.68,shade)
		if available:_overlay.draw_rect(Rect2(foot+Vector2(4,-12),Vector2(2,2)),Color("#f7e6a0"))
		return
	var color := Color(data.get("color",CONTENT.PROFESSIONS[data.kind].color))
	if not available:
		color = Color("#696f68")
	_shadow(foot,5)
	match data.kind:
		"mining":
			_overlay.draw_colored_polygon(PackedVector2Array([foot+Vector2(-6,0),foot+Vector2(-4,-7),foot+Vector2(1,-10),foot+Vector2(6,-4),foot+Vector2(5,0)]),Color("#414851"))
			_overlay.draw_rect(Rect2(foot+Vector2(-2,-8),Vector2(3,4)),color)
			_overlay.draw_rect(Rect2(foot+Vector2(2,-3),Vector2(3,2)),color.lightened(0.2))
		"woodcutting":
			_overlay.draw_rect(Rect2(foot+Vector2(-2,-10),Vector2(4,10)),Color("#795039"))
			for off in [Vector2(-4,-12),Vector2(3,-13),Vector2(0,-16)]:
				_overlay.draw_circle(foot+off,5,color.darkened(0.18))
		"herbalism":
			for i in 3:
				_overlay.draw_line(foot,foot+Vector2(i*4-4,-6-i%2*3),color,2)
				_overlay.draw_rect(Rect2(foot+Vector2(i*4-5,-8-i%2*3),Vector2(3,3)),color.lightened(0.4))
		"fishing":
			_overlay.draw_circle(foot+Vector2(0,-3),6,Color("#4197b9"))
			_overlay.draw_arc(foot+Vector2(0,-3),4,0,TAU,12,color,1)
			_overlay.draw_rect(Rect2(foot+Vector2(0,-6),Vector2(2,4)),Color("#f4dca3"))
	if available:
		_overlay.draw_rect(Rect2(foot+Vector2(5,-10-int(_time*2)%2),Vector2(2,2)),color.lightened(0.35))


func _draw_gear_sprite(id:String,destination:Rect2,tint:Color=Color.WHITE)->void:
	var region:=Visuals.gear_region(id)
	if region.has_area():_overlay.draw_texture_rect_region(Visuals.EQUIPPED_MODERN if art_mode!="classic" else Visuals.EQUIPMENT_CLASSIC,destination,region,tint)
	elif CONTENT.ITEMS.has(id):
		var texture:=Visuals.item_texture(id,CONTENT.ITEMS[id])
		_overlay.draw_texture_rect_region(texture.atlas,destination,texture.region,tint)


func _draw_equipment(foot: Vector2, actor: Dictionary,weapon_angle:float=0.0,pose:Dictionary={},form_scale:float=1.0) -> void:
	var worn:Dictionary=actor.get("equipment",{})
	var weapon_id:String=worn.get("weapon","sword")
	var item:Dictionary=CONTENT.ITEMS.get(weapon_id,{})
	var branch:String=item.get("branch","sword")
	var facing:String=actor.get("facing","down")
	var side:int=-1 if facing=="left" else 1
	# Atlas regions are shared between inventory and in-world gear; no runtime
	# textures. Short blades, polearms, bows and staves have distinct silhouettes.
	var modern:bool=art_mode!="classic"
	var scale:Vector2=Vector2(pose.get("scale",Vector2.ONE))*form_scale
	if modern:scale*=HeroArt.height_factor(str(actor.get("avatar",{}).get("race","human")))
	var frame:=clampi(int(pose.get("frame",0)),0,2)
	var stride:float=float(frame%2)
	var appearance:Dictionary=actor.get("avatar",{})
	var hand:Vector2=Vector2(8.0*side,-21.0+stride) if modern else Vector2(7*side,-9)
	if modern and facing in ["left","right"]:hand=Vector2(6.5*side,-22.0+stride)
	if modern and facing=="up":hand=Vector2(8.0,-23.0+stride)
	var off_hand:=Vector2(-hand.x,hand.y)
	if modern:
		hand=_hero_hand_offset(appearance,facing,frame,false,scale,pose,form_scale)
		off_hand=_hero_hand_offset(appearance,facing,frame,true,scale,pose,form_scale)
	if worn.has("shield") and branch=="sword":
		var shield_size:Vector2=(Vector2(16,19)*scale*ACTOR_SCALE) if modern else Vector2(12,14)
		var shield_hand:Vector2=off_hand if modern else Vector2(-6*side,-9)
		_draw_gear_sprite(worn.shield,Rect2(foot+shield_hand-shield_size*.5,shield_size))
	var color:=GearIdentity.hue(item)
	var base:Vector2=foot+(hand if modern else hand*scale)
	var refinement:int=int(actor.get("refinements",{}).get(weapon_id,0))
	var rarity:String=item.get("rarity","")
	var legendary:bool=rarity in ["Lendário","Mítico"]
	if refinement>0 or item.has("element") or legendary:
		var aura:=Color(color,.14+.035*minf(5,refinement))
		_overlay.draw_circle(base-Vector2(0,6),5+sin(_time*4),aura)
	var wand:bool=item.get("weapon_form","")=="wand"
	var length:float=11.0 if wand else float({"staff":22,"greatsword":23,"spear":24,"bow":21,"crossbow":18,"axe":19,"dagger":12}.get(branch,17))
	if modern:length*=1.18*scale.y*ACTOR_SCALE
	var angle:=weapon_angle
	if branch=="spear":angle=weapon_angle*.65
	elif branch=="dagger":angle=weapon_angle*1.3
	elif branch in ["bow","crossbow"]:angle=weapon_angle*.65-0.22*side
	_overlay.draw_set_transform(base,angle)
	var pivot:=HeroArt.weapon_pivot(branch) if modern else Vector2(.5,.89)
	if wand:
		var tip:=Vector2(2,-length*.70)
		var grip:=Vector2(-1,length*.18)
		_overlay.draw_line(grip,tip,Color("#242129"),3.0)
		_overlay.draw_line(grip,tip,Color("#bda078"),1.4)
		_overlay.draw_circle(tip,2.2,color.darkened(.40))
		_overlay.draw_circle(tip,1.2,color.lightened(.35))
	else:_draw_gear_sprite(weapon_id,Rect2(-pivot*length,Vector2.ONE*length))
	if legendary:
		var tip:=Vector2((.5-pivot.x)*length,(.10-pivot.y)*length)
		_overlay.draw_rect(Rect2((tip+Vector2(sin(_time*5),-2)).round(),Vector2.ONE),Color(color,.8))
	_overlay.draw_set_transform(Vector2.ZERO)
	if branch=="dagger":
		_overlay.draw_set_transform(foot+(off_hand if modern else Vector2(-hand.x,hand.y)*scale),-angle*.84)
		_draw_gear_sprite(weapon_id,Rect2(-pivot*length,Vector2.ONE*length))
		_overlay.draw_set_transform(Vector2.ZERO)


# Apply the same two-band torso deformation used by _draw_hero_layers.
# The grip stays attached to the painted hand even during an attack.
func _hero_hand_offset(appearance:Dictionary,facing:String,frame:int,offhand:bool,scale:Vector2,pose:Dictionary,form_scale:float)->Vector2:
	var cell:=HeroArt.hand_pixel(appearance,facing,frame,offhand)/112.0
	var size:Vector2=(Vector2(46,46)*ACTOR_SCALE*scale).round()
	return (cell-Vector2(.5,.965))*size+HeroArt.articulated_offset(appearance,facing,frame,cell,pose)*form_scale

func _draw_new_monster(foot: Vector2, spec: Dictionary, boss: bool, frame: int) -> void:
	var scale_factor: float = 1.5 if boss else 1.0
	var color := Color(spec.get("tint","#81948b"))
	var origin := foot+Vector2(0,-9*scale_factor+frame%2)
	var dark := color.darkened(0.65)
	var light := color.lightened(0.32)
	_shadow(foot,10 if boss else 7)
	match spec.art:
		"spider":
			for side in [-1,1]:
				for i in 3:
					_overlay.draw_line(origin+Vector2(side*3,i*3-3)*scale_factor,origin+Vector2(side*(7+i),i*5-3)*scale_factor,dark,2)
			_overlay.draw_circle(origin,6*scale_factor,dark)
			_overlay.draw_circle(origin+Vector2(0,-2)*scale_factor,4*scale_factor,color)
		"dragon", "serpent":
			_overlay.draw_line(origin+Vector2(-11,4)*scale_factor,origin+Vector2(3,0)*scale_factor,dark,5*scale_factor)
			_overlay.draw_colored_polygon(PackedVector2Array([origin+Vector2(-4,1)*scale_factor,origin+Vector2(-10,-13)*scale_factor,origin+Vector2(5,-4)*scale_factor]),color)
			_overlay.draw_circle(origin+Vector2(4,-2)*scale_factor,6*scale_factor,color)
			_overlay.draw_rect(Rect2(origin+Vector2(5,-7)*scale_factor,Vector2(5,6)*scale_factor),light)
		"beast":
			_overlay.draw_rect(Rect2(origin+Vector2(-7,-4)*scale_factor,Vector2(14,9)*scale_factor),dark)
			_overlay.draw_rect(Rect2(origin+Vector2(-5,-6)*scale_factor,Vector2(10,10)*scale_factor),color)
			for x in [-5,4]:
				_overlay.draw_rect(Rect2(origin+Vector2(x,3)*scale_factor,Vector2(3,6)*scale_factor),dark)
			_overlay.draw_rect(Rect2(origin+Vector2(-4,-9)*scale_factor,Vector2(8,5)*scale_factor),light)
		_:
			_overlay.draw_rect(Rect2(origin+Vector2(-6,-5)*scale_factor,Vector2(12,14)*scale_factor),dark)
			_overlay.draw_rect(Rect2(origin+Vector2(-4,-8)*scale_factor,Vector2(8,13)*scale_factor),color)
			_overlay.draw_rect(Rect2(origin+Vector2(-4,-13)*scale_factor,Vector2(8,7)*scale_factor),light)
			for side in [-1,1]:
				_overlay.draw_rect(Rect2(origin+Vector2(side*6-1,-5)*scale_factor,Vector2(3,7)*scale_factor),color)
			if spec.art == "mage":
				_overlay.draw_line(origin+Vector2(8,6)*scale_factor,origin+Vector2(8,-13)*scale_factor,light,2)
				_overlay.draw_circle(origin+Vector2(8,-13)*scale_factor,3*scale_factor,Color("#ba88ff"))
	for i in [-2,2]:
		_overlay.draw_rect(Rect2(origin+Vector2(i,-5)*scale_factor,Vector2(2,2)*scale_factor),Color("#ffcf7b"))
	_overlay.draw_line(origin+Vector2(-3,0)*scale_factor,origin+Vector2(3,0)*scale_factor,light,1.2)
	if spec.art in ["dragon","serpent","beast"]:
		for i in 3:
			_overlay.draw_rect(Rect2(origin+Vector2(-4+i*3,-3-i%2)*scale_factor,Vector2(2,1)*scale_factor),light)
	if spec.art in ["golem","humanoid","mage"]:
		_overlay.draw_rect(Rect2(origin+Vector2(-2,2)*scale_factor,Vector2(4,3)*scale_factor),dark)
		_overlay.draw_rect(Rect2(origin+Vector2(-1,3)*scale_factor,Vector2(2,1)*scale_factor),light)
	if boss:
		_overlay.draw_arc(origin+Vector2(0,-18),7,PI,TAU,10,Color("#efb963"),1.2)

func _radial_texture(diameter: int, colors: PackedColorArray) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	g.colors = colors
	var texture := GradientTexture2D.new()
	texture.gradient = g
	texture.width = diameter
	texture.height = diameter
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture

func _new_light(diameter: int, tint: Color) -> PointLight2D:
	var light := PointLight2D.new()
	light.texture = _radial_texture(diameter, PackedColorArray([
		Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0),
	]))
	light.color = tint
	light.energy = 0.7
	light.height = 0.65
	light.enabled = false
	_overlay.add_child(light)
	return light

func _configure_light_shadow(light: PointLight2D) -> void:
	light.shadow_enabled = not _safe_rendering
	light.shadow_color = Color("#131a2985")
	light.shadow_filter = Light2D.SHADOW_FILTER_NONE if _mobile_rendering else Light2D.SHADOW_FILTER_PCF5
	light.shadow_filter_smooth = 1.4

func _update_light_occluders(focus: Vector2) -> void:
	if _safe_rendering: return
	var anchor := focus.snapped(Vector2.ONE * 32.0)
	if anchor == _shadow_anchor:
		return
	_shadow_anchor = anchor
	var view := Rect2(_camera, _viewport_size / _zoom).grow(74.0)
	var candidates: Array[Rect2] = []
	for bounds in _occluder_bounds:
		if view.intersects(bounds):
			candidates.append(bounds)
	candidates.sort_custom(func(a: Rect2, b: Rect2) -> bool:
		return a.get_center().distance_squared_to(anchor) < b.get_center().distance_squared_to(anchor)
	)
	var count := mini(candidates.size(), 28 if _mobile_rendering else 72)
	while _occluders.size() < count:
		var occluder := LightOccluder2D.new()
		occluder.sdf_collision = false
		occluder.occluder = OccluderPolygon2D.new()
		_overlay.add_child(occluder)
		_occluders.append(occluder)
	for i in _occluders.size():
		var occluder := _occluders[i]
		occluder.visible = i < count
		if not occluder.visible:
			continue
		var bounds := candidates[i]
		occluder.position = bounds.position
		occluder.occluder.polygon = PackedVector2Array([
			Vector2.ZERO, Vector2(bounds.size.x, 0), bounds.size, Vector2(0, bounds.size.y),
		])


func _update_lighting(player: Dictionary, hero: Vector2, weather: String) -> void:
	var minutes: float = float(player.get("worldMinutes", 540))
	var sunlight := clampf((sin((minutes - 360.0) / 1440.0 * TAU) + 0.18) / 0.55, 0, 1)
	_daylight = 0.3 if _menu else sunlight
	var day := Color("#e4e8df")
	var night := Color("#7482a0")
	var color := night.lerp(day, sunlight)
	if minutes>=1020.0 and minutes<=1200.0:
		color=color.lerp(Color("#c6a090"),sin((minutes-1020.0)/180.0*PI)*0.30)
	match weather:
		"cave": color = Color("#7184a5")
		"storm", "ash": color = color.lerp(Color("#92859d"), 0.55)
		"mist", "rain": color = color.lerp(Color("#8ca8b4"), 0.46)
		"snow": color = color.lerp(Color("#a6c3e3"), 0.3)
		"sand": color = color.lerp(Color("#ceab85"), 0.4)
	if not _menu and weather!="cave" and CONTENT.MAPS.has(_map_id):
		var biome:String=CONTENT.MAPS[_map_id].get("biome","safe")
		var regional:Dictionary={"forest":"#c3d4ad","marsh":"#91b6aa","ruins":"#b7b0c4","caverns":"#a1b1ca","ice":"#b4d7e4","coast":"#b7d7df","desert":"#dfc7a5","volcano":"#c99c93","void":"#b7a2d4"}
		if regional.has(biome):color=color.lerp(Color(regional[biome]),.16)
	if _menu:
		color = Color("#bdc6d5")
	_ambient.color = color
	_sun.enabled = not _safe_rendering and not _menu and weather not in ["cave", "ash"]
	_sun.energy = 0.045 + sunlight * 0.055 if _sun.enabled else 0.0
	var lit := not _menu and _torch_active(player)
	var dark: bool = sunlight < 0.65 or weather in ["cave", "ash", "storm"]
	var torch_gain := 1.0 if weather in ["cave", "ash", "storm"] else lerpf(1.0, 0.18, sunlight)
	_hero_light.enabled = not _menu and (dark or lit)
	# Mobile's hard shadow filter used to obscure the illuminated path.
	# Keep desktop shadows, but use a soft portable light on mobile.
	_hero_light.shadow_enabled = not _safe_rendering and _hero_light.enabled and (not _mobile_rendering or not lit)
	_hero_light.position = _foot(hero) + (TORCH_OFFSET if lit else Vector2(0, -12))
	_hero_light.texture_scale = 1.86 if lit else 0.65
	_hero_light.energy = (1.14 + sin(_time * 10.0) * 0.035 + sin(_time * 7.7) * 0.035) * torch_gain if lit else 0.44
	_hero_light.color = Color("#ffd09a") if lit else Color("#a8bdd9")
	for i in _gate_lights.size():
		var light: PointLight2D = _gate_lights[i]
		var gates: Array = CONTENT.MAPS[_map_id].exits
		light.enabled = not _menu and dark and i < gates.size()
		if light.enabled:
			light.position = _foot(Vector2(gates[i].x, gates[i].y)) - Vector2(0, 8)
			light.energy = 0.58 + sin(_time * 4 + i) * 0.1
	_update_scene_lights(hero, dark or _menu)
	_update_spell_lights()



func _draw_pet(foot: Vector2, actor: Dictionary, frame: int) -> void:
	var pet: String = actor.get("pet","")
	if pet.is_empty(): return
	var base := foot+Vector2(-13,3+frame%2)
	_shadow(base,5)
	match pet:
		"fox", "lynx":
			var body := Color("#d68a4b") if pet=="fox" else Color("#a6b3bc")
			var dark := body.darkened(0.55)
			_overlay.draw_rect(Rect2(base+Vector2(-5,-6),Vector2(11,6)),dark)
			_overlay.draw_rect(Rect2(base+Vector2(-4,-7),Vector2(9,5)),body)
			_overlay.draw_rect(Rect2(base+Vector2(2,-10),Vector2(5,5)),body.lightened(0.2))
			for x in [-3,3]: _overlay.draw_rect(Rect2(base+Vector2(x,-2),Vector2(2,3)),dark)
			_overlay.draw_line(base+Vector2(-4,-3),base+Vector2(-10,-8),body,3)
			_overlay.draw_rect(Rect2(base+Vector2(5,-9),Vector2.ONE),Color("#17262b"))
		"owl":
			base.y -= 10+sin(_time*4)*2
			_overlay.draw_circle(base,5,Color("#c5b1df"))
			for side in [-1,1]:
				_overlay.draw_rect(Rect2(base+Vector2(side*5-2,-2-sin(_time*6)*2),Vector2(4,4)),Color("#72688d"))
				_overlay.draw_circle(base+Vector2(side*2,-1),1.5,Color("#ffeacd"))


func _draw_mount(foot: Vector2, actor: Dictionary, frame: int) -> void:
	var mount: String = actor.get("mount","")
	if mount.is_empty(): return
	for enemy in _state.get("enemies",[]):
		if enemy.alive and absf(enemy.x-actor.x)+absf(enemy.y-actor.y)<=5:
			return
	var base := foot+Vector2(0,5)
	var coat := Color("#ba8a61") if mount=="pony" else Color("#b5c6c9")
	_shadow(base,10)
	_overlay.draw_rect(Rect2(base+Vector2(-10,-10),Vector2(19,9)),coat.darkened(0.5))
	_overlay.draw_rect(Rect2(base+Vector2(-9,-12),Vector2(17,9)),coat)
	_overlay.draw_rect(Rect2(base+Vector2(5,-15),Vector2(7,9)),coat.lightened(0.17))
	for i in 4:
		var offset := -8+i*5
		_overlay.draw_rect(Rect2(base+Vector2(offset,-4),Vector2(3,6+((frame+i)%2))),coat.darkened(0.48))
	_overlay.draw_rect(Rect2(base+Vector2(-4,-13),Vector2(9,3)),Color("#704d43"))
	if mount=="elk":
		_overlay.draw_line(base+Vector2(8,-14),base+Vector2(5,-22),Color("#e3d8be"),1.5)
		_overlay.draw_line(base+Vector2(8,-14),base+Vector2(12,-22),Color("#e3d8be"),1.5)


func _draw_farm() -> void:
	var farm: Dictionary = _state.get("player",{}).get("farm",{})
	for plot in 4:
		var cell := Vector2(16+(plot%2)*4,20+(plot/2)*3)
		var position := cell*TILE
		_overlay.draw_rect(Rect2(position,Vector2(44,31)),Color("#68472f"))
		_overlay.draw_rect(Rect2(position+Vector2(2,2),Vector2(40,27)),Color("#986a47"))
		for i in 3:
			_overlay.draw_line(position+Vector2(4,5+i*9),position+Vector2(39,5+i*9),Color("#51382d"),2)
		if farm.has(str(plot)):
			var crop: Dictionary = farm[str(plot)]
			var mature: bool = float(crop.ready)<=Time.get_unix_time_from_system()
			for i in 6:
				var at := position+Vector2(7+(i%3)*13,9+(i/3)*14)
				_overlay.draw_line(at,at+Vector2(0,-6 if mature else -3),Color("#396d45"),2)
				_overlay.draw_circle(at+Vector2(0,-6 if mature else -3),4 if mature else 2,Color("#9eca6e") if crop.crop=="herb" else Color("#77945e"))

func _draw_torch(foot: Vector2) -> void:
	var at := foot+Vector2(-8,-16)
	_overlay.draw_line(at+Vector2(0,10),at+Vector2(2,0),Color("#a17143"),2.3)
	var flame := PackedVector2Array([at+Vector2(-3,0),at+Vector2(-4,-5),at+Vector2(0,-10-sin(_time*12)*2),at+Vector2(4,-5),at+Vector2(3,0)])
	_overlay.draw_colored_polygon(flame,Color("#f79c34"))
	_overlay.draw_rect(Rect2(at+Vector2(-1,-5),Vector2(3,5)),Color("#ffecab"))
	for i in 3:
		var spark := at+Vector2(sin(_time*7+i)*3,-fposmod(_time*12+i*4,13))
		_overlay.draw_rect(Rect2(spark,Vector2.ONE),Color("#ffd7a0"))

# Native pixel-aligned exploration props; secret entrances remain subtle until visited.
func _road_label(foot:Vector2,text:String)->void:
	var font:=ThemeDB.fallback_font
	_world_string(font,foot-Vector2(65,24),text,HORIZONTAL_ALIGNMENT_CENTER,130,10,Color("#e4cd9e"))

func _draw_feature(foot: Vector2, data: Dictionary) -> void:
	if data.kind=="adventure":
		_draw_adventure_site(foot,data)
		return
	var flags: Dictionary = _state.get("player",{}).get("exploration",{}).get("flags",{})
	var used: bool = flags.get(data.id,false)
	var origin := foot.round()
	var dark := Color("#292831")
	var metal := Color("#c4ba94")
	var gold := Color("#e2ba62")
	match data.kind:
		"era_ending":
			_shadow(origin,12)
			_overlay.draw_rect(Rect2(origin+Vector2(-13,-11),Vector2(26,9)),Color("#6e5344"))
			_overlay.draw_rect(Rect2(origin+Vector2(-11,-15),Vector2(22,6)),Color("#c3a76f"))
			for x in [-8,0,8]:_draw_fx_diamond(origin+Vector2(x,-17),3,Color("#e7d49b"))
		"civilization":
			var spec:Dictionary=CONTENT.CIVILIZATIONS.SITES[data.civilization]
			var hue:=Color(spec.color)
			_shadow(origin,10)
			match spec.style:
				"tent":
					_overlay.draw_colored_polygon(PackedVector2Array([origin+Vector2(-12,-2),origin+Vector2(-2,-19),origin+Vector2(12,-2)]),hue.darkened(.35))
					_overlay.draw_line(origin+Vector2(-12,-2),origin+Vector2(-2,-19),hue,2)
					_overlay.draw_colored_polygon(PackedVector2Array([origin+Vector2(-3,-2),origin+Vector2(-2,-15),origin+Vector2(4,-2)]),dark)
				"palisade":
					for x in [-11,-6,6,11]:
						_overlay.draw_rect(Rect2(origin+Vector2(x,-12),Vector2(4,12)),Color("#6d5944"))
						_overlay.draw_colored_polygon(PackedVector2Array([origin+Vector2(x,-12),origin+Vector2(x+2,-17),origin+Vector2(x+4,-12)]),metal)
				"stone","crypt":
					for x in [-9,5]:
						_overlay.draw_rect(Rect2(origin+Vector2(x,-15),Vector2(5,15)),Color("#505b62"))
						_overlay.draw_rect(Rect2(origin+Vector2(x-1,-17),Vector2(7,3)),hue.darkened(.35))
					_overlay.draw_rect(Rect2(origin+Vector2(-9,-17),Vector2(19,3)),metal.darkened(.3))
				"nest":
					_overlay.draw_arc(origin-Vector2(0,3),11,0,TAU,20,Color("#766e52"),3)
					_overlay.draw_circle(origin-Vector2(-4,5),4,hue)
					_overlay.draw_circle(origin-Vector2(4,6),3,hue.darkened(.2))
				"altar":
					_overlay.draw_rect(Rect2(origin+Vector2(-9,-5),Vector2(18,5)),dark)
					_overlay.draw_colored_polygon(PackedVector2Array([origin+Vector2(-7,-6),origin+Vector2(0,-17),origin+Vector2(7,-6)]),hue.darkened(.3))
			_overlay.draw_line(origin,origin+Vector2(0,-22),metal,1.5)
			_overlay.draw_colored_polygon(PackedVector2Array([origin+Vector2(0,-22),origin+Vector2(8,-21),origin+Vector2(6,-16),origin+Vector2(0,-17)]),hue)
			if used:_overlay.draw_circle(origin+Vector2(0,-23),2,Color("#d4e6b6"))
		"trial":
			_shadow(origin,7)
			_overlay.draw_circle(origin-Vector2(0,5),7,Color("#314a4c"))
			_overlay.draw_arc(origin-Vector2(0,5),6,0,TAU,24,Color("#89d8c9"),1.6)
			for n in 3:
				_overlay.draw_line(origin+Vector2(-4+n*4,-9),origin+Vector2(-4+n*4,-2),Color("#bcebdd"),1.2)
		"legendary":
			_shadow(origin,7)
			_overlay.draw_colored_polygon(PackedVector2Array([origin+Vector2(0,-13),origin+Vector2(7,-7),origin+Vector2(0,0),origin+Vector2(-7,-7)]),Color("#664d31"))
			_overlay.draw_polyline(PackedVector2Array([origin+Vector2(0,-13),origin+Vector2(7,-7),origin+Vector2(0,0),origin+Vector2(-7,-7),origin+Vector2(0,-13)]),Color("#ffce7c"),1.5)
			_overlay.draw_circle(origin+Vector2(0,-7),2,Color("#ffdb93"))
		"mystery_clue":
			_shadow(origin,7)
			_overlay.draw_rect(Rect2(origin+Vector2(-5,-11),Vector2(10,10)),Color("#626975"))
			_overlay.draw_rect(Rect2(origin+Vector2(-5,-12),Vector2(10,2)),metal)
			for y in [-9,-6,-3]: _overlay.draw_line(origin+Vector2(-3,y),origin+Vector2(3,y),Color("#81cdb9") if used else gold,1)
		"mystery_seal":
			_shadow(origin,8)
			_overlay.draw_circle(origin-Vector2(0,5),7,dark)
			_overlay.draw_arc(origin-Vector2(0,5),6,0,TAU,20,Color("#81cdb9") if used else gold,1.5)
			_overlay.draw_polyline(PackedVector2Array([origin+Vector2(0,-9),origin+Vector2(4,-5),origin+Vector2(0,-1),origin+Vector2(-4,-5),origin+Vector2(0,-9)]),Color("#81cdb9") if used else metal,1.5)
		"passage":
			var mode: String = data.mode
			if data.get("secret",false) and not used:
				_overlay.draw_polyline(PackedVector2Array([origin+Vector2(-6,-3),origin+Vector2(-2,-6),origin+Vector2(1,-4),origin+Vector2(5,-8)]),Color("#6b5c4b"),2)
				_overlay.draw_rect(Rect2(origin+Vector2(5,-7),Vector2(2,2)),Color("#b4a68a"))
				return
			if mode=="gate":
				_overlay.draw_rect(Rect2(origin+Vector2(-8,-18),Vector2(16,18)),dark)
				_overlay.draw_rect(Rect2(origin+Vector2(-9,-18),Vector2(18,19)),metal,false,2)
				for i in [-5,0,5]: _overlay.draw_rect(Rect2(origin+Vector2(i,-16),Vector2(2,15)),Color("#827784"))
				_overlay.draw_rect(Rect2(origin+Vector2(-2,-8),Vector2(4,4)),gold if not used else Color("#8be0bb"))
			elif mode=="road":
				_overlay.draw_rect(Rect2(origin+Vector2(-6,-14),Vector2(3,14)),Color("#70533b"))
				_overlay.draw_rect(Rect2(origin+Vector2(-8,-15),Vector2(15,7)),Color("#8d7150"))
				_overlay.draw_rect(Rect2(origin+Vector2(-8,-15),Vector2(15,1)),gold)
				_overlay.draw_line(origin+Vector2(-4,-11),origin+Vector2(4,-11),gold,2)
				_overlay.draw_line(origin+Vector2(1,-13),origin+Vector2(4,-11),gold,1)
				_overlay.draw_line(origin+Vector2(4,-11),origin+Vector2(1,-9),gold,1)
				if _at(_state.get("player",{})).distance_to(Vector2(data.x,data.y))<=4: _road_label(origin,CONTENT.MAPS[data.to].name)
			elif mode=="rope":
				_overlay.draw_circle(origin-Vector2(0,4),8,metal)
				_overlay.draw_circle(origin-Vector2(0,4),6,dark)
				_overlay.draw_line(origin+Vector2(-3,-12),origin+Vector2(3,1),gold,2)
			else:
				_overlay.draw_rect(Rect2(origin+Vector2(-8,-12),Vector2(16,12)),dark)
				for i in 4: _overlay.draw_rect(Rect2(origin+Vector2(-7,-11+i*3),Vector2(14,2)),metal.darkened(i*.13))
			_overlay.draw_circle(origin+Vector2(0,-17),2,gold if not used else Color("#9ce7bd"))
		"buried":
			_overlay.draw_rect(Rect2(origin+Vector2(-6,-5),Vector2(12,5)),Color("#665641").darkened(.18 if used else 0.0))
			_overlay.draw_polyline(PackedVector2Array([origin+Vector2(-5,-3),origin+Vector2(-2,-5),origin+Vector2(2,-2),origin+Vector2(5,-5)]),Color("#a39370") if not used else Color("#514c3b"),1)
			if not used: _overlay.draw_rect(Rect2(origin+Vector2(1,-7),Vector2(2,2)),Color("#c1ad79"))
		"chest":
			_shadow(origin,8)
			_overlay.draw_rect(Rect2(origin+Vector2(-7,-8),Vector2(14,8)),Color("#745139"))
			_overlay.draw_rect(Rect2(origin+Vector2(-8,-9),Vector2(16,9)),Color("#bb8f53"),false,1)
			_overlay.draw_rect(Rect2(origin+Vector2(-8,-15 if used else -11),Vector2(16,5)),Color("#95673e"))
			_overlay.draw_rect(Rect2(origin+Vector2(-2,-9),Vector2(4,4)),metal if used else gold)
			if not used:
				_overlay.draw_circle(origin+Vector2(0,-14-2*sin(_time*2.5)),1.5,gold)
		"local_site":
			var hue:=Color(CONTENT.MAPS[_map_id].get("color","#b9dcf3"))
			_shadow(origin,8)
			_overlay.draw_rect(Rect2(origin+Vector2(-6,-14),Vector2(12,14)),Color("#333441"))
			_overlay.draw_rect(Rect2(origin+Vector2(-8,-16),Vector2(16,5)),hue.darkened(.2))
			_overlay.draw_circle(origin+Vector2(0,-9),3,hue)
			if _at(_state.get("player",{})).distance_to(Vector2(data.x,data.y))<=4:_road_label(origin,data.name)
		"survey":
			var ink:=Color("#90d8b1") if used else gold
			_overlay.draw_rect(Rect2(origin+Vector2(-5,-16),Vector2(10,16)),Color("#686d79"))
			_overlay.draw_rect(Rect2(origin+Vector2(-7,-12),Vector2(14,10)),Color("#725d3c"))
			_overlay.draw_arc(origin+Vector2(0,-7),4,0,TAU,16,ink,1.5)
			_overlay.draw_circle(origin+Vector2(0,-7),1.5,ink)
			if CONTENT.MAPS[_map_id].has("city_quests") and _at(_state.get("player",{})).distance_to(Vector2(data.x,data.y))<=4:_road_label(origin,data.name)
		"inscription":
			_overlay.draw_rect(Rect2(origin+Vector2(-6,-15),Vector2(12,14)),Color("#78838a"))
			for y in [-12,-9,-6]: _overlay.draw_line(origin+Vector2(-4,y),origin+Vector2(2,y),gold,1)
		"rune":
			var puzzle: Dictionary = CONTENT.PUZZLES[data.puzzle]
			var progress: int = int(_state.get("player",{}).get("exploration",{}).get("sequence",{}).get(data.puzzle,0))
			var lit: bool = flags.get(puzzle.flag,false) or puzzle.order.find(data.id)<progress
			var glow := Color("#9ae9d8") if lit else gold
			_overlay.draw_circle(origin-Vector2(0,6),7,dark)
			_overlay.draw_arc(origin-Vector2(0,6),6,0,TAU,24,glow,1.3)
			if data.symbol=="sun":
				_overlay.draw_circle(origin-Vector2(0,6),3,glow)
			elif data.symbol=="moon":
				_overlay.draw_circle(origin-Vector2(0,6),4,glow)
				_overlay.draw_circle(origin+Vector2(2,-7),3,dark)
			else:
				_overlay.draw_line(origin+Vector2(-4,-6),origin+Vector2(4,-6),glow,2)
				_overlay.draw_line(origin+Vector2(0,-10),origin+Vector2(0,-2),glow,2)
		"switch":
			_overlay.draw_rect(Rect2(origin+Vector2(-5,-5),Vector2(10,5)),metal)
			var end := origin+Vector2(5 if used else -5,-13)
			_overlay.draw_line(origin+Vector2(0,-4),end,gold,3)
			_overlay.draw_circle(end,2,Color("#86d9aa") if used else Color("#dc8063"))
		"trap":
			var safe: bool = flags.get(data.disabled_by,false)
			_overlay.draw_rect(Rect2(origin+Vector2(-7,-8),Vector2(14,8)),dark)
			for x in [-5,0,5]:
				_overlay.draw_colored_polygon(PackedVector2Array([origin+Vector2(x-2,-2),origin+Vector2(x,-4 if safe else -8),origin+Vector2(x+2,-2)]),Color("#7aac97") if safe else Color("#cb7369"))




func _update_scene_lights(hero: Vector2, dark: bool) -> void:
	var lamps: Array = _map_lamps.get(_map_id, [])
	var nearby: Array = lamps.filter(func(lamp: Dictionary): return Vector2(lamp.cell).distance_squared_to(hero) < 225.0)
	nearby.sort_custom(func(a: Dictionary, b: Dictionary): return Vector2(a.cell).distance_squared_to(hero) < Vector2(b.cell).distance_squared_to(hero))
	_visible_lamps.clear()
	for i in _scene_lights.size():
		var light: PointLight2D = _scene_lights[i]
		light.enabled = i < nearby.size()
		light.shadow_enabled = not _safe_rendering and not _mobile_rendering and dark and i < 2 and light.enabled
		if not light.enabled:
			continue
		var lamp: Dictionary = nearby[i]
		_visible_lamps.append(lamp)
		light.position = _foot(Vector2(lamp.cell)) - Vector2(0, 15)
		light.color = Color("#78bdd7") if lamp.cold else Color("#ffb266")
		light.energy = 0.52 if lamp.cold else 0.94 + sin(_time * 6.7 + i * 2.4) * 0.09
		light.energy *= 1.0 if dark else 0.61
		light.texture_scale = 0.88 if lamp.cold else 1.12


func _draw_afflictions(foot: Vector2, actor: Dictionary) -> void:
	var status: Dictionary=actor.get("afflictions",{})
	if float(actor.get("wardTime",0))>0:
		_overlay.draw_arc(foot-Vector2(0,7),13,0,TAU,24,Color("#a7e4cd99"),1.2)
	var index := 0
	for code in status:
		if not Rules.STATUS.has(code): continue
		var color := Color(Rules.STATUS[code].color)
		var center := foot+Vector2(-7+index*5,-20)
		_overlay.draw_rect(Rect2(center,Vector2(4,4)),Color("#202330"))
		_overlay.draw_rect(Rect2(center+Vector2.ONE,Vector2(2,2)),color)
		if code in ["burn","venom"]:
			for i in 2:
				var spark := foot+Vector2(sin(_time*5+i*3)*7,-4-fposmod(_time*17+i*7,17))
				_overlay.draw_rect(Rect2(spark.floor(),Vector2(2,2)),Color(color,0.86))
		index += 1


func _draw_adventure_site(foot: Vector2, site: Dictionary) -> void:
	var origin:=foot.round()
	var pulse:=sin(_time*3.0)*0.7
	var violet:=Color("#dbb8ff")
	var scene: String=site.get("scene_kind","caravan")
	var wood:=Color("#745a44")
	var brass:=Color("#c4a371")
	var dark:=Color("#3e3a38")
	if site.person:
		var appearance: Dictionary=ELDER.duplicate()
		var colors: Array=["#6b668d","#8f7457","#527d64","#87676e","#617c8f","#9b8250"]
		appearance.tunic=colors[posmod(hash(site.get("character",""))+hash(scene),colors.size())]
		appearance.hair=["#4c3f3a","#c7b39b","#66564a"][posmod(hash(site.get("character","")),3)]
		appearance.skin=["#b89470","#805b50","#d4af87"][posmod(hash(scene),3)]
		appearance.classId="scout" if scene in ["hunter","courier"] else ("mystic" if scene in ["shrine","night"] else "guardian")
		if uses_new_art():
			appearance.race=CONTENT.MAPS[_map_id].get("dominant_race","human")
			appearance.outfit="merchant" if scene=="caravan" else ("robe" if scene in ["shrine","night"] else "citizen")
			_draw_detailed_npc(origin,site,appearance)
		else:_draw_hero(origin,appearance,"down",0)
		if scene=="caravan" and site.stage=="offer":
			_overlay.draw_rect(Rect2(origin+Vector2(-8,-8),Vector2(3,3)),Color("#a34846"))
		var pos:=origin+Vector2(0,-31-pulse)
		_overlay.draw_rect(Rect2(pos-Vector2(6,6),Vector2(12,12)),Color("#252032e6"))
		_overlay.draw_rect(Rect2(pos-Vector2(6,6),Vector2(12,12)),violet,false,1)
		_world_string(ThemeDB.fallback_font,pos+Vector2(-3,4),"?" if site.stage=="return" else "!",HORIZONTAL_ALIGNMENT_LEFT,-1,10,violet)
	else:
		_shadow(origin,9)
		if site.stage=="offer":
			_overlay.draw_rect(Rect2(origin+Vector2(-7,-7),Vector2(14,6)),Color("#5a5146"))
			if scene=="night":
				_overlay.draw_rect(Rect2(origin+Vector2(-4,-12),Vector2(8,8)),brass)
				_overlay.draw_rect(Rect2(origin+Vector2(-2,-10),Vector2(4,4)),Color("#e5c38a"))
			else:
				_overlay.draw_rect(Rect2(origin+Vector2(-5,-9),Vector2(10,7)),Color("#b6a487"))
				for y in [-8,-6,-4]: _overlay.draw_line(origin+Vector2(-3,y),origin+Vector2(3,y),dark,1)
		elif site.stage=="detour":
			for i in 3:
				_overlay.draw_rect(Rect2(origin+Vector2(-6+i*5,-6-i*2),Vector2(5,4)),Color("#747772").darkened(i*.11))
			_overlay.draw_polyline(PackedVector2Array([origin+Vector2(-8,0),origin+Vector2(-2,-5),origin+Vector2(4,-3),origin+Vector2(8,-7)]),brass,1)
		else:
			match scene:
				"caravan":
					_overlay.draw_rect(Rect2(origin+Vector2(-11,-11),Vector2(21,9)),wood)
					_overlay.draw_line(origin+Vector2(-12,-13),origin+Vector2(8,-4),brass,2)
					for x in [-8,7]:
						_overlay.draw_circle(origin+Vector2(x,-4),4,brass.darkened(.3))
						_overlay.draw_circle(origin+Vector2(x,-4),2,dark)
				"shrine":
					_overlay.draw_rect(Rect2(origin+Vector2(-8,-5),Vector2(16,5)),dark)
					_overlay.draw_rect(Rect2(origin+Vector2(-5,-18),Vector2(10,14)),Color("#686f78"))
					_overlay.draw_circle(origin+Vector2(0,-11),4,Color("#8c69bd"))
					_overlay.draw_line(origin+Vector2(-3,-13),origin+Vector2(3,-9),violet,1)
				"night":
					_overlay.draw_colored_polygon(PackedVector2Array([origin+Vector2(-2,-16),origin+Vector2(3,-16),origin+Vector2(7,-5),origin+Vector2(-7,-5)]),brass)
					_overlay.draw_rect(Rect2(origin+Vector2(-8,-5),Vector2(16,3)),dark)
					_overlay.draw_circle(origin+Vector2(0,-1),2,brass)
				"hunter","fallout":
					_overlay.draw_rect(Rect2(origin+Vector2(-9,-3),Vector2(18,4)),Color("#554a3b"))
					_overlay.draw_rect(Rect2(origin+Vector2(-6,-9),Vector2(13,6)),Color("#6b826a"))
					_overlay.draw_rect(Rect2(origin+Vector2(5,-9),Vector2(4,4)),Color("#bf9474"))
					_overlay.draw_line(origin+Vector2(-9,-12),origin+Vector2(7,-4),wood,3)
				"courier":
					_overlay.draw_rect(Rect2(origin+Vector2(-6,-9),Vector2(12,9)),wood)
					_overlay.draw_rect(Rect2(origin+Vector2(-5,-11),Vector2(10,5)),brass)
					_overlay.draw_rect(Rect2(origin+Vector2(-1,-8),Vector2(2,2)),Color("#b45958"))
				"cave":
					_overlay.draw_rect(Rect2(origin+Vector2(-6,-7),Vector2(12,7)),wood)
					_overlay.draw_line(origin+Vector2(-7,-11),origin+Vector2(6,-2),brass,2)
					_overlay.draw_line(origin+Vector2(-5,-14),origin+Vector2(-10,-8),Color("#b5b6b0"),3)
				_:
					_overlay.draw_rect(Rect2(origin+Vector2(-7,-9),Vector2(14,9)),wood)
					_overlay.draw_rect(Rect2(origin+Vector2(-8,-12),Vector2(16,4)),brass)
					_overlay.draw_rect(Rect2(origin+Vector2(-2,-8),Vector2(4,4)),dark)
		_overlay.draw_arc(origin-Vector2(0,3),10,0,TAU,24,violet,1.2)
		var point:=origin+Vector2(0,-22-pulse)
		_overlay.draw_colored_polygon(PackedVector2Array([point+Vector2(0,-4),point+Vector2(4,0),point+Vector2(0,4),point+Vector2(-4,0)]),violet)


func set_playfield(area: Rect2) -> void:
	if _playfield_rect == area: return
	_playfield_rect = area
	if not _menu and not _state.is_empty() and is_instance_valid(_overlay):
		_update_view(_state,0.0)


func _visible_playfield() -> Rect2:
	var full := get_viewport_rect()
	if not _menu and _playfield_rect.has_area():
		var clipped := full.intersection(_playfield_rect)
		if clipped.has_area(): return clipped
	return full


func accepts_map_input(point: Vector2) -> bool:
	return _visible_playfield().has_point(point)


# Rendering-only atmosphere; does not persist to save data.
func _regional_horror(id: String, weather: String) -> float:
	if id in ["village", "home"] or CONTENT.MAPS.get(id,{}).get("public_city",false):
		return 0.08 if weather not in ["cave","ash"] else 0.25
	if id.contains("eclipse") or id.contains("void") or id.contains("crypt") or id.contains("root_vault"):
		return 0.88
	if weather in ["cave", "ash"] or id.contains("ruins"):
		return 0.56
	if weather in ["mist", "rain", "storm"]:
		return 0.40
	return 0.22


func _relief_texture(diffuse: Texture2D, normal: Texture2D) -> CanvasTexture:
	var texture := CanvasTexture.new()
	texture.diffuse_texture = diffuse
	texture.normal_texture = normal
	texture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Normal maps provide tactile relief; restrained specular keeps the
	# material readable without turning pixel-art surfaces into glossy plastic.
	texture.specular_color = Color("#b5a58f")
	texture.specular_shininess = 0.30
	return texture


func _create_motes() -> void:
	_motes = GPUParticles2D.new()
	_motes.name = "EsporosAtmosfericos"
	_motes.amount = 18 if _mobile_rendering else 36
	_motes.lifetime = 4.0
	_motes.local_coords = false
	_motes.visibility_rect = Rect2(-360,-240,720,480)
	_motes.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var pixel := Image.create(2,2,false,Image.FORMAT_RGBA8)
	pixel.fill(Color.WHITE)
	_motes.texture = ImageTexture.create_from_image(pixel)
	var material := ParticleProcessMaterial.new()
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	material.emission_box_extents = Vector3(150,95,0)
	material.direction = Vector3(0.6,-0.8,0)
	material.spread = 30.0
	material.initial_velocity_min = 2.0
	material.initial_velocity_max = 6.0
	material.gravity = Vector3(0,-1.2,0)
	material.scale_min = 0.5
	material.scale_max = 1.0
	_motes.process_material = material
	_motes.emitting = false
	_overlay.add_child(_motes)


func _update_motes(foot: Vector2, weather: String) -> void:
	if not is_instance_valid(_motes): return
	_motes.position = foot - Vector2(0,24)
	_motes.emitting = not _menu and (weather in ["cave","mist","ash","sand"] or _horror >= 0.56)
	_motes.modulate = Color("#b6a8a34a") if weather == "ash" else Color("#b8c7a348")


func _clear_blood() -> void:
	for entry in _blood:
		if is_instance_valid(entry.get("node")): entry.node.free()
	_blood.clear()
	_blood_seen.clear()


func _update_blood() -> void:
	if _menu:
		_clear_blood()
		return
	# Track transient IDs; cooperative snapshots copy their dictionaries.
	var current: Dictionary = {}
	for effect in _state.get("effects", []):
		if not effect.has("blood"):
			continue
		var key := int(effect.get("bloodId", 0))
		if key <= 0:
			continue
		current[key] = true
		if _blood_seen.has(key):
			continue
		if _safe_rendering:
			_blood.append({"foot":_foot(_at(effect)),"strength":float(effect.blood),"born":_time})
			if _blood.size()>MAX_BLOOD: _blood.pop_front()
			continue
		var decal := ColorRect.new()
		decal.name = "Sangue"
		decal.size = Vector2(20,12) * (0.65 + float(effect.blood)*0.55 + _horror*0.25)
		decal.position = (_foot(_at(effect))-decal.size/2.0).round()
		decal.mouse_filter = Control.MOUSE_FILTER_IGNORE
		decal.show_behind_parent = true
		var material := ShaderMaterial.new()
		material.shader = BLOOD_SHADER
		material.set_shader_parameter("seed", fposmod(_time*31.0 + decal.position.x*0.7, 1000.0))
		material.set_shader_parameter("intensity", 0.68 + _horror*0.27)
		decal.material = material
		_overlay.add_child(decal)
		_blood.append({"node":decal,"born":_time})
		if _blood.size() > MAX_BLOOD:
			_blood.pop_front().node.free()
	_blood_seen = current
	for i in range(_blood.size()-1,-1,-1):
		var entry: Dictionary = _blood[i]
		var age := _time-float(entry.born)
		if age > 40.0:
			if is_instance_valid(entry.get("node")): entry.node.free()
			_blood.remove_at(i)
		elif not _safe_rendering:
			entry.node.material.set_shader_parameter("freshness", clampf(1.0-age/14.0,0.0,1.0))
			entry.node.material.set_shader_parameter("opacity",1.0-smoothstep(30.0,40.0,age))

func _draw_lightweight_blood() -> void:
	for entry in _blood:
		var age:=_time-float(entry.born)
		var alpha:=1.0-smoothstep(30.0,40.0,age)
		var foot:Vector2=entry.foot
		var radius:=2.0+clampf(float(entry.strength),0.0,1.0)*3.0
		_overlay.draw_circle(foot,radius,Color(0.38,0.065,0.075,alpha*0.75))
		_overlay.draw_rect(Rect2(foot+Vector2(-radius-2,1),Vector2(3,2)),Color(0.5,0.08,0.09,alpha*0.65))


func _update_spell_lights()->void:
	var active:Array=[]
	for effect in _state.get("effects",[]):
		if (effect.get("kind") in ["rune_burst","enemy_bolt","enemy_impact"] and Rules.ELEMENTS.has(effect.get("element",""))) or effect.has("visualSpell"):active.append(effect)
	for i in _spell_lights.size():
		var light:PointLight2D=_spell_lights[i]
		light.enabled=not _menu and i<active.size()
		if not light.enabled:continue
		var effect:Dictionary=active[active.size()-1-i]
		light.position=_foot(_at(effect))-Vector2(0,5)
		var hue_key:String=str(effect.get("visualSpell",effect.get("element","light")))
		light.color=MagicArt.hue(hue_key) if uses_new_art() else Color(Rules.ELEMENTS.get(hue_key,Rules.ELEMENTS.light).color)
		light.energy=clampf(float(effect.ttl)*1.6,0.0,0.85)
		light.texture_scale=0.9+minf(0.6,float(effect.get("area",0))*0.18)

# Transformations alter visible silhouette as well as statistics, with a
# different pixel motif for each race. No external texture allocation per frame.
func _draw_form(foot:Vector2,actor:Dictionary)->void:
	var spec:Dictionary=Evolution.form(actor)
	var race:String=Evolution.race_of(actor)
	var hue:=Color(Living.RACES[race].color)
	var dark:=hue.darkened(.55)
	var center:=foot-Vector2(0,15)
	var pulse:float=0.8+sin(_time*4.0)*.2
	_overlay.draw_arc(foot,13,0,TAU,24,Color(hue,.8),2.0)
	match spec.motif:
		"wings","horns":
			for side in [-1,1]:
				_overlay.draw_colored_polygon(PackedVector2Array([center,center+Vector2(8*side,-8),center+Vector2(19*side,-14),center+Vector2(15*side,0),center+Vector2(6*side,8)]),dark)
				_overlay.draw_line(center,center+Vector2(19*side,-14),hue,2)
		"branches","moss":
			for side in [-1,1]:
				_overlay.draw_line(center,center+Vector2(side*15,-8),dark,5)
				for j in 3:_overlay.draw_rect(Rect2(center+Vector2(side*(8+j*3),-7-j*3),Vector2(4,4)),hue)
		"stone":
			for side in [-1,1]:
				_overlay.draw_rect(Rect2(center+Vector2(side*11-3,-4),Vector2(7,15)),dark)
				_overlay.draw_rect(Rect2(center+Vector2(side*11-2,-5),Vector2(5,5)),hue)
		"mist":
			for i in 4:_overlay.draw_circle(center+Vector2(sin(_time+i)*10,i*3),6+i,Color(hue,.13))
		"waves":
			for i in 4:_overlay.draw_arc(center+Vector2(0,i*3),9+i*2,0,PI,20,Color(hue,.28+.1*pulse),2.0)
		"bones":
			for side in [-1,1]:
				for i in 3:_overlay.draw_line(center+Vector2(side*3,i*4-3),center+Vector2(side*13,i*4-1),Color("d8cfb6"),2)
		"rage":
			for side in [-1,1]:_overlay.draw_rect(Rect2(center+Vector2(side*12-3,-4),Vector2(7,12)),Color("a44139"))
		"stars","elements","bubbles":
			for i in 6:
				var pos:Vector2=center+Vector2.from_angle(_time*1.4+i*TAU/6.0)*16
				var shade:Color=hue if spec.motif!="elements" else [Color("f08a61"),Color("8fcbeb"),Color("e9d574")][i%3]
				if spec.motif=="bubbles":_overlay.draw_arc(pos,3.0*pulse,0,TAU,12,shade,1.0)
				elif spec.motif=="stars":
					_overlay.draw_line(pos-Vector2(3,0),pos+Vector2(3,0),shade,1.5)
					_overlay.draw_line(pos-Vector2(0,3),pos+Vector2(0,3),shade,1.5)
				else:_draw_fx_diamond(pos,2.5*pulse,shade)

func _draw_form_head(foot:Vector2,actor:Dictionary)->void:
	var spec:Dictionary=Evolution.form(actor)
	var hue:=Color(Living.RACES[Evolution.race_of(actor)].color)
	var top:=foot-Vector2(0,30)
	match spec.motif:
		"horns","wings","branches":
			for side in [-1,1]:
				_overlay.draw_colored_polygon(PackedVector2Array([top+Vector2(side*5,4),top+Vector2(side*10,-7),top+Vector2(side*2,0)]),hue)
		"bones","stars","elements":
			_overlay.draw_arc(top,7,PI,TAU,12,hue,2)
		"stone","rage","moss":
			_overlay.draw_rect(Rect2(top+Vector2(-6,-2),Vector2(12,3)),hue)
		_:_overlay.draw_arc(top,6,0,TAU,16,Color(hue,.7),1.5)
