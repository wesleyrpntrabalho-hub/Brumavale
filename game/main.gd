extends Node

const Model = preload("res://game/model.gd")
const WorldView = preload("res://game/world_view.gd")
const GameUI = preload("res://game/game_ui.gd")
const Network = preload("res://game/network.gd")
const Sound = preload("res://game/audio.gd")
const RuntimeHealth=preload("res://game/runtime_health.gd")

const SAVE_INTERVAL := 3.0
const ANDROID_SAVE_INTERVAL := 8.0
const ANDROID_HUD_INTERVAL := 0.10
const BOOT_PENDING := "user://brumavale-boot-pending.json"
const SAVE_MAX_BYTES := 4 * 1024 * 1024
const DIRECTIONS := {
	KEY_W: Vector2i.UP, KEY_UP: Vector2i.UP,
	KEY_A: Vector2i.LEFT, KEY_LEFT: Vector2i.LEFT,
	KEY_S: Vector2i.DOWN, KEY_DOWN: Vector2i.DOWN,
	KEY_D: Vector2i.RIGHT, KEY_RIGHT: Vector2i.RIGHT,
}

const SLOT_PATHS=["user://brumavale-save.json","user://brumavale-save-2.json"]
var save_path := "user://brumavale-save.json"
var _active_slot:int=0
var _slot_root:String=""
const GRAPHICS_PREFS="user://brumavale-graphics.cfg"
var model = Model.new()
var world = WorldView.new()
var ui = GameUI.new()
var network = Network.new()
var audio = Sound.new()
var _android_runtime:=OS.has_feature("android")
var _health:=RuntimeHealth.new()
var _heartbeat:=0.0
var _hud_wait:=0.0
var _recovered_session:=false
var _last_runtime_action:="none"
var _app_suspended:=false
var _primary_trusted:=false
var _save_count:=0
var _last_save_ms:=0
var _last_save_bytes:=0
var _peak_memory_mb:=0.0
var _peak_video_mb:=0.0
var _peak_frame_ms:=0.0
var _memory_warnings:=0
var _background_count:=0
var _last_save_failed:=false

var _playing := false
var _boot_stable_time := 0.0
var _boot_frames := 0
var _boot_pending := false
var _has_save := false
var _autosave := 0.0
var _directions: Dictionary = {}
var _notice: Dictionary = {}
var _seen_log: Dictionary = {}
var _file_dialog: FileDialog
var _file_operation := ""
var _confirm: ConfirmationDialog
var _pending_avatar: Dictionary = {}
var _pending_import: Dictionary = {}


func _ready() -> void:
	if _android_runtime:
		# Export override reduces actual pixel workload on high-DPI phones.
		Engine.max_fps=30
		# Also applies when this script arrives as a content pack in an older APK.
		if OS.has_feature("android"):
			get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
			# Slightly denser UI raster, still far below native phone resolution.
			get_window().content_scale_size=Vector2i(480,768)
		_recovered_session=_health.recover()
		if _recovered_session:
			audio.session_silent=true
	network.name = "Coop"
	add_child(network)
	add_child(audio)
	var graphics:=ConfigFile.new()
	if graphics.load(GRAPHICS_PREFS)==OK:
		world.set_art_mode(str(graphics.get_value("graphics","art","modern")))
		world.set_zoom_index(int(graphics.get_value("graphics","zoom",1)))
	add_child(world)
	model.terrain_override = world.is_walkable
	ui.avatar_texture_provider = world.display_avatar_texture
	ui.action.connect(handle_action)
	ui.playfield_changed.connect(world.set_playfield)
	var interface_layer := CanvasLayer.new()
	interface_layer.name = "Interface"
	add_child(interface_layer)
	interface_layer.add_child(ui)
	if OS.has_feature("android"):
		get_viewport().size_changed.connect(_fit_android_ui)
		_fit_android_ui.call_deferred()
	_build_dialogs()
	_show_save_menu("Sessão interrompida. Áudio temporariamente desligado." if _recovered_session else "")
	ui.show_title()
	_boot_pending = not OS.has_feature("editor") and FileAccess.file_exists(BOOT_PENDING)


func _process(delta: float) -> void:
	if _app_suspended:return
	if _android_runtime:
		_peak_frame_ms=maxf(_peak_frame_ms,delta*1000)
		# A resumed/slow frame never forces a long catch-up simulation.
		delta=minf(delta,0.12)
	_hud_wait=maxf(0.0,_hud_wait-delta)
	if _boot_pending:
		_boot_stable_time += minf(delta,0.1)
		_boot_frames += 1
		if _boot_stable_time>=8.0 and _boot_frames>=60:
			_finish_boot()
	if not _playing:
		world.show_menu(delta)
		audio.tick({})
		return
	var previous_mode:String=network.mode
	network.tick(model,delta)
	if previous_mode!="offline" and network.mode=="offline":
		_directions.clear()
		ui.show_toast(network.status)
	if network.mode in ["joining","client"]:
		if not _blocking_input() and not ui.is_inventory_open() and not ui.is_planner_open() and not _directions.is_empty():
			network.send("move",_directions.values().back())
		if not network.snapshot.is_empty():
			world._update_view(network.snapshot,delta)
			network.snapshot.muted = audio.muted or audio.session_silent
			audio.tick(network.snapshot)
			_update_hud(network.snapshot)
		else:
			model.state.network = network.info()
			_update_hud(model.state)
		_runtime_tick(delta)
		return
	model.state.network = network.info()
	model.state.muted = audio.muted or audio.session_silent
	var inventory_open: bool = ui.is_inventory_open()
	var planner_open: bool = ui.is_planner_open()
	var paused: bool = (inventory_open or planner_open) and network.mode=="offline"
	model.state.paused = paused
	if inventory_open or planner_open:
		_directions.clear()
		model.cancel_charge()
	if not _blocking_input() and not paused:
		if not _directions.is_empty():
			var direction: Vector2i = _directions.values().back()
			model.move(direction.x, direction.y)
		model.tick(delta)
	var changed_map:bool=world._map_id!=model.state.mapId
	var save_before:=_save_count
	if _android_runtime and changed_map:
		_runtime_sample("map_transition")
	world.update_world(model,0.0 if paused else delta)
	audio.tick(model.state)
	_sync_ui()
	_autosave += delta
	_runtime_tick(delta)
	if _save_count==save_before and ((_android_runtime and changed_map) or _autosave >= (ANDROID_SAVE_INTERVAL if _android_runtime else SAVE_INTERVAL)):
		_autosave = 0.0
		_save_game()


func _update_hud(state:Dictionary,force:bool=false)->void:
	state["artMode"]=world.art_mode
	state["zoomIndex"]=world.zoom_index
	# Simulation and touch commands remain realtime; only expensive HUD
	# rebuilding (tooltips, quest panel, hotbar labels) is throttled.
	if not _android_runtime or force or _hud_wait<=0:
		_hud_wait=ANDROID_HUD_INTERVAL
		ui.update_state(state)

func _runtime_sample(stage:String)->void:
	if not _android_runtime or not _health.active:return
	var memory_mb:=float(Performance.get_monitor(Performance.MEMORY_STATIC))/(1024.0*1024.0)
	var video_mb:=float(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED))/(1024.0*1024.0)
	_peak_memory_mb=maxf(_peak_memory_mb,memory_mb)
	_peak_video_mb=maxf(_peak_video_mb,video_mb)
	_health.sample(stage,{
		"version":Model.Content.CONTENT_VERSION,
		"map":str(model.state.get("mapId","")),
		"fps":Engine.get_frames_per_second(),
		"memory_mb":snappedf(memory_mb,0.1),
		"video_mb":snappedf(video_mb,0.1),
		"peak_memory_mb":snappedf(_peak_memory_mb,0.1),
		"peak_video_mb":snappedf(_peak_video_mb,0.1),
		"peak_frame_ms":snappedf(_peak_frame_ms,0.1),
		"save_ms":_last_save_ms,
		"save_bytes":_last_save_bytes,
		"save_count":_save_count,
		"save_failed":_last_save_failed,
		"memory_warnings":_memory_warnings,
		"background_count":_background_count,
		"nodes":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"chunks":world._ground_cache.size(),
		"avatars":world._hero_textures.size(),
		"effects":model.state.get("effects",[]).size(),
		"last_action":_last_runtime_action,
		"combat":float(model.state.get("cooldowns",{}).get("combat",0))>0,
		"audio_disabled":audio.muted or audio.session_silent,
		"profile":"android_152",
	})

func _runtime_tick(delta:float)->void:
	if not _android_runtime or not _health.active:return
	_heartbeat+=delta
	if _heartbeat>=3.0:
		_heartbeat=0.0
		_runtime_sample("playing")

func _runtime_start()->void:
	if not _android_runtime:return
	_health.begin()
	_heartbeat=0.0
	_runtime_sample("entering_world")

func _runtime_end(stage:String)->void:
	if not _android_runtime:return
	_health.finish(stage)

# Watch the first frames after a save is opened as well as the title screen.
func _guard_game_entry() -> void:
	if OS.has_feature("editor"): return
	var revision:=int(ProjectSettings.get_setting("brumavale/active_revision",0))
	if revision<=0: return
	var file:=FileAccess.open(BOOT_PENDING,FileAccess.WRITE)
	if file==null: return
	file.store_string(JSON.stringify({"revision":revision}))
	file.flush()
	file.close()
	_boot_pending=true
	_boot_stable_time=0.0
	_boot_frames=0


func _finish_boot() -> void:
	if not _boot_pending: return
	if not FileAccess.file_exists(BOOT_PENDING) or DirAccess.remove_absolute(BOOT_PENDING)==OK:
		_boot_pending=false


func _notification(what: int) -> void:
	if not is_node_ready():return
	if what==NOTIFICATION_OS_MEMORY_WARNING and _android_runtime:
		_memory_warnings+=1
		_runtime_sample("memory_warning")
		world.trim_runtime_caches()
		_runtime_sample("memory_trimmed")
		return
	# A clean background/exit after rendered frames is not a startup crash.
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_CLOSE_REQUEST] and _boot_frames>=3:
		_finish_boot()
	if _android_runtime:
		if what==NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			_directions.clear()
			if _playing:model.cancel_charge()
			return # actual pause/close below owns the save
		if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_CLOSE_REQUEST]:
			if _app_suspended:return
			_app_suspended=true
			_background_count+=1
			_directions.clear()
			if _playing:
				model.cancel_charge()
				_save_game()
				_runtime_sample("backgrounding")
				_runtime_end("backgrounded")
			audio.suspend_audio(true)
			world.trim_runtime_caches()
			return
		if what==NOTIFICATION_APPLICATION_RESUMED:
			if _app_suspended:
				_app_suspended=false
				audio.suspend_audio(false)
				_hud_wait=0.0
				if _playing and not _health.active:_runtime_start()
			if OS.has_feature("android"):_fit_android_ui.call_deferred()
			return
	if what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]:
		_directions.clear()
		if _playing:_save_game()


func _fit_android_ui() -> void:
	var window_pixels := Vector2(get_window().size)
	if window_pixels.x <= 0.0 or window_pixels.y <= 0.0:
		return
	var full := Rect2(Vector2.ZERO, window_pixels)
	var safe := full.intersection(Rect2(DisplayServer.get_display_safe_area()))
	if not safe.has_area():
		safe = full
	var logical_per_pixel := get_viewport().get_visible_rect().size / window_pixels
	var start := (safe.position * logical_per_pixel).ceil()
	var end := ((safe.end - window_pixels) * logical_per_pixel).floor()
	ui.offset_left = start.x
	ui.offset_top = start.y
	ui.offset_right = end.x
	ui.offset_bottom = end.y
	ui._layout()


func _unhandled_input(event: InputEvent) -> void:
	if not _playing or _app_suspended:
		return
	if event is InputEventKey and not event.pressed:
		_directions.erase(event.physical_keycode)
		if event.physical_keycode==KEY_C:handle_action("charge_release")
		return
	if ui.is_inventory_open() or ui.is_planner_open():
		if (event is InputEventKey and event.pressed and event.physical_keycode in [KEY_B,KEY_J,KEY_M]) or event.is_action_pressed("ui_cancel"):
			ui.cancel_top()
		get_viewport().set_input_as_handled()
		return
	if _blocking_input():
		if event.is_action_pressed("ui_cancel") and not _file_dialog.visible and not _confirm.visible:
			handle_action("close_notice")
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		# UI hit testing alone cannot prevent taps in gaps between actions.
		# The same viewport rectangle defines framing AND movement input.
		if not ui.accepts_map_input(event.position) or not world.accepts_map_input(event.position):
			get_viewport().set_input_as_handled()
			return
		if network.mode == "client":
			network.send("touch",world.interaction_tile(event.position))
		elif network.mode == "offline" or network.mode == "host":
			model.interact(world.interaction_tile(event.position))
		get_viewport().set_input_as_handled()
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var key: int = event.physical_keycode
	if DIRECTIONS.has(key):
		_start_move(key, DIRECTIONS[key])
	else:
		match key:
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6: ui._class_slot(key-KEY_1)
			KEY_7: ui._ascendance_slot()
			KEY_8: handle_action("class_skill",Model.Evolution.HEAL_ID)
			KEY_E: handle_action("interact")
			KEY_B: ui.toggle_panel("inventory")
			KEY_J: ui.toggle_panel("journal")
			KEY_K: ui.toggle_panel("skills")
			KEY_M: ui.toggle_panel("map")
			KEY_P: ui.toggle_panel("professions")
			KEY_F: ui.toggle_panel("factions")
			KEY_ESCAPE:
				if not ui.cancel_top():
					ui.toggle_panel("settings")
			KEY_H: handle_action("quick_potion", true)
			KEY_N: handle_action("quick_potion", false)
			KEY_U: handle_action("cast_rune")
			KEY_T: handle_action("torch")
			KEY_SPACE: handle_action("dodge",_directions.values().back() if not _directions.is_empty() else null)
			KEY_G: handle_action("guard")
			KEY_C: handle_action("charge_start")
			KEY_X: handle_action("activate_form")
			_: return
	get_viewport().set_input_as_handled()


func _blocking_input() -> bool:
	return ui.is_modal_open() or _file_dialog.visible or _confirm.visible or not _file_operation.is_empty()


func _start_move(key: Variant, direction: Vector2i) -> void:
	_directions[key] = direction
	if network.mode == "client":
		network.send("move",direction)
	elif network.mode in ["offline","host"]:
		model.move(direction.x, direction.y)


func handle_action(name: String, payload: Variant = null) -> void:
	if name in ["graphics_art","graphics_zoom"]:
		if name=="graphics_art":world.set_art_mode(str(payload))
		else:world.set_zoom_index(int(payload))
		var config:=ConfigFile.new()
		config.set_value("graphics","art",world.art_mode)
		config.set_value("graphics","zoom",world.zoom_index)
		config.save(GRAPHICS_PREFS)
		if _playing:
			if network.mode=="client" and not network.snapshot.is_empty():world._update_view(network.snapshot,0.0)
			else:world.update_world(model,0.0)
			_update_hud(network.snapshot if network.mode=="client" and not network.snapshot.is_empty() else model.state,true)
		return
	if _android_runtime and name!="copy_diagnostics":_last_runtime_action=name
	if name=="copy_diagnostics":
		DisplayServer.clipboard_set(_health.report())
		if _playing:ui.show_toast("Diagnóstico copiado. Cole no chat para enviar.")
		else:ui._front_status.text="Diagnóstico copiado. Cole no chat."
		return
	if name == "sound":
		audio.toggle()
		return
	if name=="coop_open":
		if _playing:network.refresh_directory()
		return
	if name in ["host","join","host_online","join_online"]:
		if not _playing or network.mode!="offline":return
		_directions.clear()
		if name in ["join","join_online"] and not _save_game():
			ui.show_toast("Não foi possível proteger o save solo. Tente novamente.")
			return
		match name:
			"host":network.host(model)
			"join":network.join(str(payload),model.state.player.avatar)
			"host_online":network.host_online(model,str(payload))
			"join_online":
				if payload is Dictionary:network.join_online(str(payload.get("code","")),model.state.player.avatar,str(payload.get("relay","")))
		model.state.network=network.info()
		_update_hud(model.state,true)
		ui.show_toast(network.status)
		return
	if name=="coop_copy":
		if not network.room_code.is_empty():
			DisplayServer.clipboard_set(network.room_code.left(5)+"-"+network.room_code.right(5))
			ui.show_toast("Código da sala copiado.")
		return
	if name == "disconnect":
		_directions.clear()
		network.stop()
		model.state.network=network.info()
		_update_hud(model.state,true)
		ui.show_toast("Grupo encerrado. Campanha solo preservada.")
		return
	if network.mode in ["joining","client"]:
		match name:
			"attack","skill","interact","class_skill","select_lineage","quick_potion","torch","guard","dodge": network.send(name,payload)
			"move_start": _start_move(payload,payload)
			"move_end": _directions.erase(payload)
			"return_menu":
				network.stop()
				_return_menu()
			_: ui.show_toast("No modo visitante, a campanha pertence ao anfitrião.")
		return
	match name:
		"select_save_slot":
			if payload is int:select_save_slot(payload)
		"start":
			if _slot_has_files(save_path):
				_pending_avatar = payload
				_confirm.dialog_text = "Substituir somente a aventura do espaço %d? O outro save permanece intacto."%(_active_slot+1)
				_confirm.popup_centered()
			else:
				_start_game(payload)
		"continue": _continue_game()
		"import_save": _choose_save_file(false)
		"export_save": _choose_save_file(true)
		"move_start":
			if _playing and not _blocking_input():
				_start_move(payload, payload)
		"move_end": _directions.erase(payload)
		"attack": _run_action(model.attack, "Aproxime-se de um monstro para atacar.")
		"skill": _run_action(model.skill, "A habilidade ainda está recarregando.")
		"class_skill":
			if _playing and not _blocking_input() and not ui.is_inventory_open():model.cast_class_skill(str(payload))
		"adopt_vocation":
			if _playing and network.mode not in ["host","client","joining"]:
				if model.adopt_vocation():_save_game()
				else:ui.show_toast("Adote a vocação na cidade, sem combate, ferimentos ou recargas.")
		"cast_skill":
			if not ui.is_inventory_open(): model.cast_skill(str(payload))
		"cast_advanced":
			if not ui.is_inventory_open(): model.cast_advanced(str(payload))
		"cast_rune":
			if _playing and not _blocking_input() and not ui.is_inventory_open():
				model.cast_rune()
				_save_game()
		"select_rune":
			model.select_rune(str(payload))
			_save_game()
		"toggle_auto_loot":
			if not _playing: return
			model.set_auto_loot(not model.state.player.autoLoot)
			_save_game()
		"torch":
			model.toggle_torch()
			_save_game()
		"quick_potion":
			model.quick_potion(bool(payload))
			_save_game()
		"interact": _run_action(model.interact, "Aproxime-se de algo para interagir.")
		"use_item":
			model.use_item(payload)
			_save_game()
		"unequip":
			model.unequip(str(payload))
			_save_game()
		"begin_hunt":
			model.begin_hunt()
			_save_game()
		"end_hunt":
			model.end_hunt()
			_save_game()
		"select_lineage":
			if model.select_lineage(str(payload)):
				_save_game()
			else:
				ui.show_toast("Caminho bloqueado. Vá à sua cidade natal e aguarde as recargas.")
		"select_discipline":
			if model.select_discipline(str(payload.get("branch","")),str(payload.get("path",""))):
				_save_game()
			else:
				ui.show_toast("Especialização bloqueada, incompatível ou em combate.")
		"select_skill":
			model.select_skill(payload)
			_save_game()
		"advanced": _run_action(model.advanced,"Técnica avançada ainda não está disponível.")
		"charge_start":
			if _playing and not _blocking_input() and not ui.is_planner_open() and not ui.is_inventory_open():model.start_charge()
		"charge_release":
			if _playing and not _blocking_input() and not ui.is_planner_open() and not ui.is_inventory_open():model.release_charge()
			else:model.cancel_charge()
		"activate_form":
			if not model.activate_form():ui.show_toast("Forma bloqueada, mana insuficiente ou recarga.")
			else:_save_game()
		"guard": _run_action(model.guard,"Vigor insuficiente ou bloqueio recarregando.")
		"dodge": _run_action(model.dodge.bind(payload),"Esquiva indisponível: verifique vigor, recarga e caminho.")
		"select_advanced":
			model.select_advanced(payload)
			_save_game()
		"refine":
			model.refine(payload)
			_save_game()
		"bank_move":
			model.bank_move(int(payload))
			_save_game()
		"claim_achievement":
			model.claim_achievement(payload)
			_save_game()
		"accept_regional_alert":
			model.accept_regional_alert(str(payload))
			_save_game()
		"claim_regional_alert":
			model.claim_regional_alert()
			_save_game()
		"regional_order":
			model.regional_order(str(payload))
			_save_game()
		"contract":
			model.contract(payload)
			_save_game()
		"ally":
			if model.ally_command(str(payload.get("id","")),str(payload.get("command","")),str(payload.get("value",""))): _save_game()
			else: ui.show_toast("Ação indisponível para este aliado.")
		"companion":
			model.companion(payload.id,payload.kind)
			_save_game()
		"customize":
			if _playing and payload is Dictionary and model.customize_appearance(str(payload.get("key","")),str(payload.get("value",""))):
				_save_game()
		"dye_tunic":
			model.dye_tunic(payload)
			_save_game()
		"buy_house":
			model.buy_house()
			_save_game()
		"visit_home":
			model.visit_home()
			_save_game()
		"plant":
			model.plant(int(payload.plot),payload.crop)
			_save_game()
		"harvest":
			model.harvest(int(payload))
			_save_game()
		"track_quest":
			if _playing and model.track_quest(str(payload)):
				_save_game()
				ui.update_state(model.state)
		"follow_quest":
			if _playing and not _blocking_input():
				model.follow_tracked_quest()
		"city_visit":
			if model.state.mapId=="village": model.talk(str(payload))
		"city_rest":
			model.rest_at_inn()
			_save_game()
		"craft":
			model.craft(payload)
			_save_game()
		"join_faction":
			model.join_faction(payload)
			_save_game()
		"accept_faction_service":
			model.accept_faction_service()
			_save_game()
		"claim_faction_service":
			model.claim_faction_service()
			_save_game()
		"claim_faction":
			model.claim_faction()
			_save_game()
		"ancestry":
			model.choose_ancestry(str(payload))
			_save_game()
		"abandon_adventure":
			model.abandon_adventure()
			_save_game()
		"dialogue_choice":
			model.dialogue_choice(str(payload))
			_save_game()
		"buy":
			model.buy(payload)
			_save_game()
		"sell":
			model.sell(payload)
			_save_game()
		"close_notice":
			model.dismiss_notice()
			_notice.clear()
			ui.show_notice({})
		"save":
			if _save_game():
				ui.show_toast("Progresso salvo neste dispositivo.")
			else:
				ui.show_toast("Não foi possível salvar. Tente exportar o progresso.")
		"return_menu": _return_menu()


func _run_action(callback: Callable, message: String) -> void:
	if not _playing or _blocking_input() or ui.is_inventory_open() or ui.is_planner_open():
		return
	var log: Array = model.state.log
	var before: Dictionary = log.front() if not log.is_empty() else {}
	if not callback.call() and (log.is_empty() or log.front() == before):
		ui.show_toast(message)


func _sync_ui() -> void:
	var state: Dictionary = model.state
	var notice = state.get("notice")
	if notice is Dictionary and not notice.is_empty() and notice != _notice:
		_notice = notice.duplicate(true)
		_directions.clear()
		ui.show_notice(notice)
		_save_game()
	elif (notice==null or (notice is Dictionary and notice.is_empty())) and not _notice.is_empty():
		_notice.clear()
		ui.show_notice({})
	if not state.log.is_empty() and state.log.front() != _seen_log:
		_seen_log = state.log.front().duplicate(true)
		if _notice.is_empty():
			ui.show_toast(str(_seen_log.get("text", "")))
	_update_hud(state)


func _start_game(avatar: Dictionary) -> void:
	_guard_game_entry()
	# A valid prior adventure can still be retained as the backup.
	_primary_trusted=_has_save and _primary_trusted
	model.start(avatar)
	_enter_game()


func _continue_game() -> void:
	_guard_game_entry()
	for path in _save_candidates():
		var saved = _read_save(path)
		if saved != null and model.restore(saved):
			_primary_trusted=path==save_path
			_enter_game()
			return
	_finish_boot()
	_show_save_menu("Não foi possível abrir o progresso salvo.")


func _enter_game() -> void:
	_playing = true
	_runtime_start()
	_directions.clear()
	_notice.clear()
	_seen_log = model.state.log.front().duplicate(true) if not model.state.log.is_empty() else {}
	_autosave = 0.0
	ui.show_play()
	world.set_playfield(ui.playfield_rect())
	world.update_world(model, 0.0)
	_hud_wait=0.0
	_sync_ui()
	_save_game()


func _return_menu() -> void:
	network.stop()
	var saved := _save_game()
	if not saved:
		ui.show_toast("Não foi possível salvar. Exporte o progresso antes de sair.")
		return
	_runtime_end("returned_to_menu")
	_playing = false
	_directions.clear()
	_notice.clear()
	_show_save_menu()


func _build_dialogs() -> void:
	_file_dialog = FileDialog.new()
	_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_file_dialog.use_native_dialog = true
	_file_dialog.mode_overrides_title = false
	_file_dialog.deleting_enabled = false
	_file_dialog.add_filter("*.json", "Progresso de Brumavale", "application/json")
	_file_dialog.file_selected.connect(_file_selected)
	_file_dialog.canceled.connect(func(): _file_operation = "")
	add_child(_file_dialog)

	_confirm = ConfirmationDialog.new()
	_confirm.title = "Substituir aventura"
	_confirm.dialog_autowrap = true
	_confirm.ok_button_text = "Confirmar"
	_confirm.cancel_button_text = "Cancelar"
	_confirm.confirmed.connect(_confirm_replace)
	_confirm.canceled.connect(_clear_pending)
	add_child(_confirm)


func _choose_save_file(exporting: bool) -> void:
	if exporting and not _playing:
		return
	_directions.clear()
	_file_operation = "export" if exporting else "import"
	_file_dialog.title = "Exportar progresso" if exporting else "Importar progresso"
	_file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE if exporting else FileDialog.FILE_MODE_OPEN_FILE
	var downloads := OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	if not downloads.is_empty() and DirAccess.dir_exists_absolute(downloads):
		_file_dialog.current_dir = downloads
	_file_dialog.current_file = "brumavale-save.json" if exporting else ""
	_file_dialog.popup_centered_ratio(0.86)


func _file_selected(path: String) -> void:
	var operation := _file_operation
	_file_operation = ""
	if operation == "export":
		var final_path := path
		if not final_path.begins_with("content://") and not final_path.to_lower().ends_with(".json"):
			final_path += ".json"
		var written := _write_json(final_path, model.save())
		ui.show_toast("Progresso exportado." if written else "Não foi possível exportar o progresso.")
	elif operation == "import":
		var data = _read_save(path)
		var candidate = Model.new()
		candidate.terrain_override = world.is_walkable
		if data == null or not candidate.restore(data):
			_show_save_menu("Arquivo de progresso inválido.")
			return
		if _slot_has_files(save_path):
			_pending_import = data
			_confirm.dialog_text = "Importar e substituir somente o espaço %d? O outro save permanece intacto."%(_active_slot+1)
			_confirm.popup_centered()
		else:
			_apply_import(data)


func _apply_import(data: Dictionary) -> void:
	if model.restore(data):
		_enter_game()
	else:
		_show_save_menu("Arquivo de progresso inválido.")


func _confirm_replace() -> void:
	if not _pending_import.is_empty():
		_apply_import(_pending_import)
	elif not _pending_avatar.is_empty():
		_start_game(_pending_avatar)
	_clear_pending()


func _clear_pending() -> void:
	_pending_import = {}
	_pending_avatar = {}


# Keep the legacy filename and all recovery copies in slot 1.
func _slot_paths()->Array[String]:
	var first:String=_slot_root if not _slot_root.is_empty() else save_path
	var paths:Array[String]=[]
	if first in SLOT_PATHS:paths.assign(SLOT_PATHS)
	else:paths.assign([first,first+"-slot2.json"])
	return paths

func _slot_has_files(path:String)->bool:
	for suffix in ["",".tmp",".bak",".write"]:
		if FileAccess.file_exists(path+suffix):return true
	return false

func _slot_info(path:String)->Dictionary:
	var validator=Model.new()
	validator.terrain_override=world.is_walkable
	for suffix in ["",".tmp",".bak"]:
		var data:Variant=_read_save(path+suffix)
		if data!=null and validator.restore(data):
			var p:Dictionary=validator.state.player
			return {"occupied":true,"valid":true,"trusted":suffix.is_empty(),"name":str(p.avatar.name),"race":str(p.avatar.race),"classId":str(p.avatar.classId),"level":int(p.level)}
	return {"occupied":_slot_has_files(path),"valid":false}

func _show_save_menu(message:String="")->void:
	var slots:Array=[]
	for path in _slot_paths():slots.append(_slot_info(path))
	_has_save=bool(slots[_active_slot].get("valid",false))
	_primary_trusted=bool(slots[_active_slot].get("trusted",false))
	ui.set_save_slots(slots,_active_slot)
	ui.show_menu(_has_save,message)

func select_save_slot(index:int)->bool:
	if _playing or index<0 or index>1 or _file_operation!="" or _confirm.visible:return false
	if _slot_root.is_empty():_slot_root=save_path if save_path not in SLOT_PATHS else SLOT_PATHS[0]
	var paths:Array[String]=_slot_paths()
	_clear_pending()
	_active_slot=index
	save_path=paths[index]
	_primary_trusted=false
	_show_save_menu()
	return true

func _save_candidates()->Array[String]:
	# Primary wins. A newly written temporary can rescue an interrupted
	# promotion, otherwise the last known-good backup remains available.
	return [save_path,save_path+".tmp",save_path+".bak"]


func _save_failure(start:int)->bool:
	_last_save_failed=true
	_last_save_ms=Time.get_ticks_msec()-start
	_runtime_sample("save_failed")
	return false


func _save_game() -> bool:
	if network.mode in ["joining","client"]:
		return true
	if not _playing:
		return false
	var started:=Time.get_ticks_msec()
	_runtime_sample("saving")
	# If the only recovered file was .tmp, first preserve it as a fallback.
	# A failed second write must not destroy that recovered adventure.
	var target:=ProjectSettings.globalize_path(save_path)
	var temporary:=target+".tmp"
	var backup:=target+".bak"
	var staging:=target+".write"
	if not _write_json(staging,model.save()):
		return _save_failure(started)
	if DirAccess.rename_absolute(staging,temporary)!=OK:
		return _save_failure(started)
	var moved_old:=false
	if _primary_trusted and FileAccess.file_exists(target):
		if DirAccess.rename_absolute(target,backup)!=OK:
			return _save_failure(started)
		moved_old=true
	if DirAccess.rename_absolute(temporary,target)!=OK:
		if moved_old:DirAccess.rename_absolute(backup,target)
		return _save_failure(started)
	_primary_trusted=true
	_has_save=true
	_autosave=0.0
	_save_count+=1
	_last_save_ms=Time.get_ticks_msec()-started
	var written:=FileAccess.open(target,FileAccess.READ)
	_last_save_bytes=written.get_length() if written!=null else 0
	_last_save_failed=false
	_runtime_sample("saved")
	return true


func _write_json(path: String, data: Dictionary) -> bool:
	var payload := JSON.stringify(data)
	if payload.to_utf8_buffer().size()>SAVE_MAX_BYTES:
		return false
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(payload)
	file.flush()
	var error := file.get_error()
	file.close()
	return error == OK


func _read_save(path: String) -> Variant:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > SAVE_MAX_BYTES:
		return null
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return null
	return parser.data if parser.data is Dictionary else null


func _has_valid_save() -> bool:
	_primary_trusted=false
	var validator = Model.new()
	validator.terrain_override = world.is_walkable
	for path in _save_candidates():
		var data = _read_save(path)
		if data != null and validator.restore(data):
			_primary_trusted=path==save_path
			return true
	return false
