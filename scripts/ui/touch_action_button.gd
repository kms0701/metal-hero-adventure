class_name TouchActionButton
extends Control

var action_name: String = "jump"
var label_text: String = "JUMP"
var base_color: Color = Color(0.2, 0.58, 0.34, 0.78)

var _touch_index: int = -1
var _pressed: bool = false
var _lbl: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_lbl = Label.new()
	_lbl.text = label_text
	_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_lbl.add_theme_font_size_override("font_size", 11)
	_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_lbl)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if _touch_index == -1:
				_touch_index = event.index
				_set_pressed(true)
				accept_event()
		elif event.index == _touch_index:
			_touch_index = -1
			_set_pressed(false)
			accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if _touch_index == -1:
				_touch_index = 999
				_set_pressed(true)
				accept_event()
		elif _touch_index == 999:
			_touch_index = -1
			_set_pressed(false)
			accept_event()


func _set_pressed(val: bool) -> void:
	if _pressed == val:
		return
	_pressed = val
	if _pressed:
		Input.action_press(action_name)
	else:
		Input.action_release(action_name)
	queue_redraw()


func _exit_tree() -> void:
	if _pressed:
		Input.action_release(action_name)
		_pressed = false


func _draw() -> void:
	var c := base_color.lightened(0.25) if _pressed else base_color
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, c, true)
	draw_rect(r, Color(1.0, 1.0, 1.0, 0.95 if _pressed else 0.7), false, 1.8)
