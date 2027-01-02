class_name TouchActionButton
extends Control

var action_name: String = "jump"
var label_text: String = "JUMP"
var base_color: Color = Color(0.2, 0.58, 0.34, 0.78)

var _touch_index: int = -1
var _pressed: bool = false
var _lbl: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	mouse_filter = Control.MOUSE_FILTER_STOP
	_lbl = Label.new()
	_lbl.text = label_text
	_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_lbl.add_theme_font_size_override("font_size", 11)
	_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_lbl)


func _notification(what: int) -> void:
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
	if event is InputEventScreenTouch and event.pressed:
		if _touch_index == -1:
			_touch_index = event.index
			_set_pressed(true)
			accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _touch_index == -1:
			_touch_index = 999
			_set_pressed(true)
			accept_event()


func _input(event: InputEvent) -> void:
	# Release globally by matching touch index even if finger slides off the button
	if _touch_index == -1:
		return
	if get_tree().paused:
		force_release()
		return
	if event is InputEventScreenTouch and not event.pressed and event.index == _touch_index:
		force_release()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and _touch_index == 999:
		force_release()


func force_release() -> void:
	_touch_index = -1
	_set_pressed(false)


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
	force_release()


func _draw() -> void:
	var c := base_color.lightened(0.28) if _pressed else base_color
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, c, true)
	draw_rect(r, Color(1.0, 1.0, 1.0, 0.98 if _pressed else 0.72), false, 2.0)
