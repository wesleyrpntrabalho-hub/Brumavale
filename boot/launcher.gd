extends Control
## The launcher must never preload game scripts: resource packs mount before main.tscn.
const BASE_REVISION := 2
const REPOSITORY := "https://github.com/wesleyrpntrabalho-hub/Brumavale"
const UPDATE_MANIFEST := REPOSITORY + "/releases/latest/download/brumavale-update.json"
const CACHE_MANIFEST := "user://brumavale-content.json"
const PACK_LIMIT := 64 * 1024 * 1024
const PACK_NAME := "brumavale.pck"
var _status: Label
var _request: HTTPRequest
var _started := false
var _skipped := false
var _cached: Dictionary = {}

func _ready() -> void:
	var background := ColorRect.new()
	background.color = Color("151b16")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 260
	center.add_child(box)
	var title := Label.new()
	title.text = "BRUMAVALE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",32)
	title.add_theme_color_override("font_color",Color("edc481"))
	box.add_child(title)
	_status = Label.new()
	_status.text = "Carregando o vale..."
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_status)
	var skip := Button.new()
	skip.text = "Jogar offline"
	skip.custom_minimum_size.y = 42
	skip.pressed.connect(_skip)
	box.add_child(skip)
	# Development always uses the checked-out source.
	if OS.has_feature("editor"):
		_launch.call_deferred()
		return
	_cached = _read_cached()
	_request = HTTPRequest.new()
	add_child(_request)
	_request.timeout = 5.0
	_request.body_size_limit = 16384
	_check_update.call_deferred()

func _skip() -> void:
	_skipped = true
	if is_instance_valid(_request):
		_request.cancel_request()
	_mount_cached()
	_launch()

func _read_cached() -> Dictionary:
	if not FileAccess.file_exists(CACHE_MANIFEST):
		return {}
	var file := FileAccess.open(CACHE_MANIFEST,FileAccess.READ)
	if file == null or file.get_length() > 16384:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if not _valid_manifest(parsed):
		return {}
	var pack := _pack_path(int(parsed.revision))
	if not FileAccess.file_exists(pack) or FileAccess.get_sha256(pack) != parsed.sha256:
		return {}
	return parsed

func _pack_path(revision: int) -> String:
	return "user://brumavale-content-%d.pck" % revision

func _valid_manifest(data: Variant) -> bool:
	if not data is Dictionary or data.get("protocol") != 1:
		return false
	var raw = data.get("revision")
	if not (raw is int or raw is float) or not is_finite(float(raw)) or raw != floor(raw) or raw <= BASE_REVISION or raw > 100000000:
		return false
	var hash_value = data.get("sha256")
	if not hash_value is String or hash_value.length() != 64 or not hash_value.is_valid_hex_number(false):
		return false
	var length = data.get("size")
	return (length is int or length is float) and is_finite(float(length)) and length == floor(length) and length > 0 and length <= PACK_LIMIT

func _check_update() -> void:
	_status.text = "Verificando novidades..."
	if _request.request(UPDATE_MANIFEST,["Accept: application/json"]) != OK:
		_mount_cached()
		_launch()
		return
	var response: Array = await _request.request_completed
	if _skipped or _started:
		return
	if response[0] != HTTPRequest.RESULT_SUCCESS or response[1] != 200:
		_mount_cached()
		_launch()
		return
	var remote = JSON.parse_string(response[3].get_string_from_utf8())
	if not _valid_manifest(remote) or int(remote.revision) <= int(_cached.get("revision",BASE_REVISION)):
		_mount_cached()
		_launch()
		return
	var revision: int = int(remote.revision)
	var destination := _pack_path(revision)
	var temporary := destination + ".part"
	_status.text = "Baixando novos mapas e missões..."
	_request.timeout = 40
	_request.body_size_limit = PACK_LIMIT
	_request.download_file = temporary
	# Construct the trusted asset address rather than accepting a URL from a manifest.
	var url := REPOSITORY + "/releases/download/content-%d/" % revision + PACK_NAME
	if _request.request(url) != OK:
		_mount_cached()
		_launch()
		return
	response = await _request.request_completed
	if _skipped or _started:
		return
	_request.download_file = ""
	var downloaded := FileAccess.open(temporary,FileAccess.READ)
	var valid: bool = response[0] == HTTPRequest.RESULT_SUCCESS and response[1] == 200 and downloaded != null and downloaded.get_length() == int(remote.size)
	downloaded = null
	if valid and FileAccess.get_sha256(temporary) == remote.sha256:
		var old_path := _pack_path(int(_cached.get("revision",BASE_REVISION)))
		if DirAccess.rename_absolute(temporary,destination) == OK and ProjectSettings.load_resource_pack(destination,true):
			# File and manifest are committed only after successful verification and mount.
			var file := FileAccess.open(CACHE_MANIFEST + ".tmp",FileAccess.WRITE)
			if file != null:
				file.store_string(JSON.stringify(remote))
				file.close()
				if DirAccess.rename_absolute(CACHE_MANIFEST+".tmp",CACHE_MANIFEST) == OK:
					if old_path != destination and FileAccess.file_exists(old_path):
						DirAccess.remove_absolute(old_path)
			_status.text = "Novidades instaladas!"
			_launch()
			return
	if FileAccess.file_exists(temporary):
		DirAccess.remove_absolute(temporary)
	_mount_cached()
	_launch()

func _mount_cached() -> void:
	if not _cached.is_empty():
		ProjectSettings.load_resource_pack(_pack_path(int(_cached.revision)),true)

func _launch() -> void:
	if _started:
		return
	_started = true
	# Dynamic load is deliberate; caching preloaded scripts prevents pack overrides.
	var scene := ResourceLoader.load("res://game/main.tscn") as PackedScene
	if scene == null:
		_started = false
		_status.text = "Falha ao abrir o jogo. Reinicie o aplicativo."
		return
	get_tree().change_scene_to_packed.call_deferred(scene)
