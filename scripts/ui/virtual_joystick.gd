class_name VirtualJoystick
extends Control

const BASE_RADIUS := 34.0
const KNOB_RADIUS := 14.0
const DEADZONE := 0.12

var output: Vector2 = Vector2.ZERO
var _touch_index: int = -1
var _base_center: Vector2 = Vector2.ZERO
var _home_center: Vector2 = Vector2.ZERO
var _knob_offset: Vector2 = Vector2.ZERO
var _is_active: bool = false
var _pressed_actions := {
	"move_left": false,
	"move_right": false,
	"aim_up": false,
	"crouch": false,
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_update_home_center)
	_update_home_center()


func _update_home_center() -> void:
	_home_center = Vector2(BASE_RADIUS + 10.0, maxf(BASE_RADIUS + 10.0, size.y - BASE_RADIUS - 10.0))
	if not _is_active:
		_base_center = _home_center
		queue_redraw()


func _notification(what: int) -> void:
	# Always reset movement if app loses focus, is paused, or becomes hidden
	if what in [
		NOTIFICATION_APPLICATION_FOCUS_OUT,
		NOTIFICATION_WM_WINDOW_FOCUS_OUT,
		NOTIFICATION_APPLICATION_PAUSED,
		NOTIFICATION_VISIBILITY_CHANGED,
	]:
		if what != NOTIFICATION_VISIBILITY_CHANGED or not is_visible_in_tree():
			force_release()


func _gui_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	# Capture ONLY the first finger that touches inside the left-bottom joystick zone.
	# Ignore any other finger while _touch_index is active (preserves multi-touch with JUMP/BOMB).
	if event is InputEventScreenTouch and event.pressed:
		if _touch_index == -1:
			_touch_index = event.index
			_start_drag(event.position)
			accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _touch_index == -1:
			_touch_index = 999
			_start_drag(event.position)
			accept_event()


func _input(event: InputEvent) -> void:
	# Track drag & release globally for the captured _touch_index so dragging OUTSIDE
	# the joystick zone never drops input or leaves movement stuck!
	if _touch_index == -1:
		return
	if get_tree().paused:
		force_release()
		return

	if event is InputEventScreenDrag and event.index == _touch_index:
		var local_pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		_update_drag(local_pos)
	elif event is InputEventScreenTouch and not event.pressed and event.index == _touch_index:
		force_release()
	elif event is InputEventMouseMotion and _touch_index == 999:
		var local_pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		_update_drag(local_pos)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and _touch_index == 999:
		force_release()


func _start_drag(local_pos: Vector2) -> void:
	_is_active = true
	var pad := BASE_RADIUS + 4.0
	_base_center = Vector2(
		clampf(local_pos.x, pad, maxf(pad, size.x - pad)),
		clampf(local_pos.y, pad, maxf(pad, size.y - pad))
	)
	_knob_offset = Vector2.ZERO
	set_stick_vector(Vector2.ZERO)
	queue_redraw()


func _update_drag(local_pos: Vector2) -> void:
	var delta := local_pos - _base_center
	var dist := delta.length()
	if dist > BASE_RADIUS:
		delta = delta.normalized() * BASE_RADIUS
	_knob_offset = delta
	set_stick_vector(delta / BASE_RADIUS)
	queue_redraw()


func set_stick_vector(norm: Vector2) -> void:
	var dz := clampf(GameState.joystick_deadzone, 0.08, 0.20)
	output = norm if norm.length() >= dz else Vector2.ZERO
	GameState.joystick_vector = output
	_sync_action("move_left", output.x < -dz)
	_sync_action("move_right", output.x > dz)
	_sync_action("aim_up", output.y < -0.5)
	_sync_action("crouch", output.y > 0.65 and absf(output.x) < 0.45)


func force_release() -> void:
	_touch_index = -1
	_is_active = false
	_base_center = _home_center
	_knob_offset = Vector2.ZERO
	set_stick_vector(Vector2.ZERO)
	queue_redraw()


func _sync_action(action: String, active: bool) -> void:
	if _pressed_actions[action] == active:
		return
	_pressed_actions[action] = active
	if active:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _exit_tree() -> void:
	force_release()


func _draw() -> void:
	var c := _base_center if _is_active else _home_center
	var alpha := 0.88 if _is_active else 0.52
	draw_circle(c, BASE_RADIUS, Color(0.08, 0.12, 0.18, alpha * 0.65))
	draw_arc(c, BASE_RADIUS, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, alpha), 1.8)
	draw_line(c + Vector2(-BASE_RADIUS * 0.6, 0), c + Vector2(BASE_RADIUS * 0.6, 0), Color(1, 1, 1, 0.25), 1.0)
	draw_line(c + Vector2(0, -BASE_RADIUS * 0.6), c + Vector2(0, BASE_RADIUS * 0.6), Color(1, 1, 1, 0.25), 1.0)
	var knob_pos := c + _knob_offset
	draw_circle(knob_pos, KNOB_RADIUS, Color(0.24, 0.72, 1.0, 0.92 if _is_active else 0.72))
	draw_arc(knob_pos, KNOB_RADIUS, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.95), 1.6)
