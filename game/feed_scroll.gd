extends ScrollContainer
## Finger-friendly vertical lists. Intercept the emulated pointer before GUI
## buttons so a swipe starting on Equipar/Comprar never activates that button.
const DRAG_THRESHOLD := 7.0
const MAX_SPEED := 2400.0
const FRICTION := 7.0
var capture_allowed: Callable
var _captured := false
var _dragging := false
var _stop_only := false
var _origin := Vector2.ZERO
var _last := Vector2.ZERO
var _offset := 0.0
var _velocity := 0.0
var _last_motion := 0
var _generation := 0

func _ready() -> void:
	scroll_deadzone = 7
	follow_focus = true # Keep keyboard navigation accessible; drags never focus a button.
	visibility_changed.connect(_on_visibility_changed)

func gesture_active() -> bool:
	return _captured

func reset_gesture() -> void:
	_generation+=1
	_captured = false
	_dragging = false
	_stop_only = false
	_velocity = 0.0

func _on_visibility_changed() -> void:
	if not is_visible_in_tree():
		reset_gesture()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
		reset_gesture()

func _can_capture() -> bool:
	return is_visible_in_tree() and (not capture_allowed.is_valid() or capture_allowed.call())

func _input(event: InputEvent) -> void:
	# Godot emits a mouse event with DEVICE_ID_EMULATION for the primary touch
	# before emitting the original ScreenTouch/ScreenDrag. Keep regular mouse
	# clicks, the wheel and keyboard navigation native.
	if event.device != InputEvent.DEVICE_ID_EMULATION:
		if _captured and (event is InputEventScreenTouch or event is InputEventScreenDrag):
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			if not _can_capture() or not get_global_rect().has_point(event.position):
				return
			_stop_only = absf(_velocity)>100.0
			_captured = true
			_dragging = false
			_origin = event.position
			_last = event.position
			_offset = float(scroll_vertical)
			_velocity = 0.0
			_last_motion = Time.get_ticks_usec()
		elif not _captured:
			return
		else:
			var replay: bool = not _dragging and not _stop_only and _can_capture() and get_global_rect().has_point(event.position) and event.position.distance_to(_origin)<DRAG_THRESHOLD
			if not _dragging or Time.get_ticks_usec()-_last_motion>100000:
				_velocity=0.0
			_captured=false
			_dragging=false
			if replay:
				_replay_tap.call_deferred(event.position,_generation)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _captured:
		var delta: Vector2 = event.position-_last
		if not _dragging and event.position.distance_to(_origin)>=DRAG_THRESHOLD:
			_dragging=true
			delta=event.position-_origin
		if _dragging:
			var now := Time.get_ticks_usec()
			var seconds := clampf(float(now-_last_motion)/1000000.0,0.012,0.12)
			_velocity=lerpf(_velocity,clampf(-delta.y/seconds,-MAX_SPEED,MAX_SPEED),0.65)
			_scroll_to(_offset-delta.y)
			_last_motion=now
		_last=event.position
		get_viewport().set_input_as_handled()

func _scroll_to(value: float) -> void:
	var bar := get_v_scroll_bar()
	var maximum := maxf(0.0,bar.max_value-bar.page)
	_offset=clampf(value,0.0,maximum)
	scroll_vertical=roundi(_offset)
	if (value<0.0 and _velocity<0.0) or (value>maximum and _velocity>0.0):
		_velocity=0.0

func _process(dt: float) -> void:
	if not _can_capture():
		reset_gesture()
		return
	if not _captured and absf(_velocity)>12.0:
		# Exponential deceleration behaves consistently at varying refresh rates.
		_scroll_to(_offset+_velocity*minf(dt,0.05))
		_velocity*=exp(-FRICTION*dt)
	elif not _captured:
		_velocity=0.0

func _replay_tap(point: Vector2, generation: int) -> void:
	if generation!=_generation or not _can_capture() or not get_global_rect().has_point(point):
		return
	# Only a deliberate tap is sent to normal Godot GUI hit-testing. A distinct
	# device ID keeps the synthesized click out of this touch recognizer.
	for down in [true,false]:
		var click := InputEventMouseButton.new()
		click.device=0
		click.position=point
		click.global_position=point
		click.button_index=MOUSE_BUTTON_LEFT
		click.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
		click.pressed=down
		get_viewport().push_input(click,true)
