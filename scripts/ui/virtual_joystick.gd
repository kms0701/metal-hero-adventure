class_name VirtualJoystick
extends Control

const BASE_RADIUS := 36.0
const KNOB_RADIUS := 15.0
const DEADZONE := 0.22

var output: Vector2 = Vector2.ZERO
var _touch_index: int = -1
var _knob_offset: Vector2 = Vector2.ZERO
var _pressed_actions := {
	"move_left": false,
	"move_right": false,
	"aim_up": false,
	"crouch": false,
}


func _ready() -> void:
	size = Vector2(BASE_RADIUS * 2.0 + 16.0, BASE_RADIUS * 2.0 + 16.0)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _center() -> Vector2:
	return size * 0.5


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var local_pos: Vector2 = make_input_local(event).position
		if event.pressed:
			if _touch_index == -1 and local_pos.distance_to(_center()) <= BASE_RADIUS + 18.0:
				_touch_index = event.index
				_update_stick(local_pos)
		elif event.index == _touch_index:
			_release_stick()
	elif event is InputEventScreenDrag:
		if event.index == _touch_index:
			var local_pos: Vector2 = make_input_local(event).position
			_update_stick(local_pos)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var local_pos: Vector2 = make_input_local(event).position
		if event.pressed:
			if _touch_index == -1 and local_pos.distance_to(_center()) <= BASE_RADIUS + 18.0:
				_touch_index = 999
				_update_stick(local_pos)
		elif _touch_index == 999:
			_release_stick()
	elif event is InputEventMouseMotion and _touch_index == 999:
		var local_pos: Vector2 = make_input_local(event).position
		_update_stick(local_pos)


func _update_stick(local_pos: Vector2) -> void:
	var delta := local_pos - _center()
	var dist := delta.length()
	if dist > BASE_RADIUS:
		delta = delta.normalized() * BASE_RADIUS
	_knob_offset = delta
	var norm := delta / BASE_RADIUS
	set_stick_vector(norm)
	queue_redraw()


func set_stick_vector(norm: Vector2) -> void:
	output = norm if norm.length() >= DEADZONE else Vector2.ZERO
	_sync_action("move_left", output.x < -DEADZONE)
	_sync_action("move_right", output.x > DEADZONE)
	_sync_action("aim_up", output.y < -0.52)
	_sync_action("crouch", output.y > 0.65 and absf(output.x) < 0.45)


func _release_stick() -> void:
	_touch_index = -1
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
	for action in _pressed_actions.keys():
		if _pressed_actions[action]:
			Input.action_release(action)
			_pressed_actions[action] = false


func _draw() -> void:
	var c := _center()
	# Outer base ring
	draw_circle(c, BASE_RADIUS, Color(0.1, 0.14, 0.2, 0.52))
	draw_arc(c, BASE_RADIUS, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.55), 1.5)
	# Subtle cross guide
	draw_line(c + Vector2(-BASE_RADIUS * 0.55, 0), c + Vector2(BASE_RADIUS * 0.55, 0), Color(1, 1, 1, 0.22), 1.0)
	draw_line(c + Vector2(0, -BASE_RADIUS * 0.55), c + Vector2(0, BASE_RADIUS * 0.55), Color(1, 1, 1, 0.22), 1.0)
	# Movable thumb knob
	var knob_pos := c + _knob_offset
	draw_circle(knob_pos, KNOB_RADIUS, Color(0.28, 0.68, 0.95, 0.82))
	draw_arc(knob_pos, KNOB_RADIUS, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.9), 1.5)
