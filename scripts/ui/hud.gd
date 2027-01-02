class_name GameHUD
extends CanvasLayer

# Touch control tuning constants (adjust here after real-device playtest)
const MIN_SAFE_MARGIN_X := 10.0
const MIN_SAFE_MARGIN_Y := 6.0
const TOUCH_SAFE_MARGIN := 6.0
const TOUCH_BOTTOM_MARGIN := 8.0
const TOUCH_BTN_SPACING := 10.0
const TOUCH_JUMP_BTN_SIZE := Vector2(58.0, 52.0)
const TOUCH_BOMB_BTN_SIZE := Vector2(52.0, 44.0)
const TOUCH_FIRE_BTN_SIZE := Vector2(54.0, 44.0)

var _root: Control
var _hp_bar: ProgressBar
var _hp_label: Label
var _score_label: Label
var _stage_label: Label
var _weapon_label: Label
var _ammo_label: Label
var _auto_btn: Button
var _exit_btn: Button
var _debug_btn: Button
var _debug_label: Label
var _boss_box: VBoxContainer
var _boss_lbl: Label
var _boss_bar: ProgressBar
var _overlay_panel: PanelContainer
var _overlay_title: Label
var _overlay_info: Label
var _next_btn: Button
var _retry_btn: Button
var _title_btn: Button
var _exit_confirm_panel: PanelContainer
var _joystick: VirtualJoystick
var _jump_btn: TouchActionButton
var _bomb_btn: TouchActionButton
var _fire_btn: TouchActionButton


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS

	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_build_top_hud()
	_build_touch_controls()
	_build_overlay()
	_build_exit_confirm()

	get_viewport().size_changed.connect(_apply_safe_area)
	GameState.stats_changed.connect(_refresh)
	GameState.weapon_changed.connect(_on_weapon_changed)
	GameState.boss_hp_changed.connect(_on_boss_hp_changed)
	GameState.game_over_triggered.connect(_on_game_over)
	GameState.stage_cleared.connect(_on_stage_clear)
	_apply_safe_area()
	_apply_safe_area.call_deferred()
	_refresh()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_SIZE_CHANGED, NOTIFICATION_APPLICATION_FOCUS_IN]:
		if is_inside_tree():
			_apply_safe_area.call_deferred()


func _apply_safe_area() -> void:
	# Convert physical DisplayServer Safe Area (notches, punch-holes, rounded corners, gesture nav)
	# into viewport coordinates and inset _root so all anchored HUD controls stay inside Safe Area.
	var vp := get_viewport().get_visible_rect().size
	var win := Vector2(DisplayServer.window_get_size())
	var safe := DisplayServer.get_display_safe_area()

	var pad_left := MIN_SAFE_MARGIN_X
	var pad_right := MIN_SAFE_MARGIN_X
	var pad_top := MIN_SAFE_MARGIN_Y
	var pad_bottom := MIN_SAFE_MARGIN_Y

	if win.x > 0.0 and win.y > 0.0 and safe.size.x > 0 and safe.size.y > 0:
		var sx := vp.x / win.x
		var sy := vp.y / win.y
		pad_left = maxf(pad_left, float(safe.position.x) * sx)
		pad_top = maxf(pad_top, float(safe.position.y) * sy)
		pad_right = maxf(pad_right, float(win.x - (safe.position.x + safe.size.x)) * sx)
		pad_bottom = maxf(pad_bottom, float(win.y - (safe.position.y + safe.size.y)) * sy)

	_root.offset_left = pad_left
	_root.offset_top = pad_top
	_root.offset_right = -pad_right
	_root.offset_bottom = -pad_bottom


func _build_top_hud() -> void:
	# Top-Left (anchored 0,0 inside Safe Area)
	var tl := VBoxContainer.new()
	tl.anchor_left = 0.0
	tl.anchor_top = 0.0
	tl.anchor_right = 0.0
	tl.anchor_bottom = 0.0
	tl.offset_left = 4.0
	tl.offset_top = 2.0
	tl.offset_right = 186.0
	tl.offset_bottom = 62.0
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(tl)

	var hp_row := HBoxContainer.new()
	hp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tl.add_child(hp_row)

	_hp_label = Label.new()
	_hp_label.text = "HP 100"
	_hp_label.add_theme_font_size_override("font_size", 10)
	hp_row.add_child(_hp_label)

	_hp_bar = ProgressBar.new()
	_hp_bar.custom_minimum_size = Vector2(80, 10)
	_hp_bar.max_value = GameState.MAX_HP
	_hp_bar.value = GameState.hp
	_hp_bar.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.9, 0.22, 0.26)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.15, 0.16, 0.2, 0.85)
	_hp_bar.add_theme_stylebox_override("fill", fill)
	_hp_bar.add_theme_stylebox_override("background", bg)
	hp_row.add_child(_hp_bar)

	_score_label = Label.new()
	_score_label.text = "SCORE 0   COIN 0"
	_score_label.add_theme_font_size_override("font_size", 9)
	tl.add_child(_score_label)

	_stage_label = Label.new()
	var scfg := StageData.get_stage(GameState.current_stage)
	_stage_label.text = "%s [LV.%d·%s]" % [String(scfg["name"]), GameState.get_difficulty_level(), GameState.get_difficulty_label()]
	_stage_label.add_theme_font_size_override("font_size", 8)
	_stage_label.add_theme_color_override("font_color", Color(0.78, 0.95, 1.0))
	tl.add_child(_stage_label)

	# Top-Center (anchored 0.5, 0): Boss HP Bar
	_boss_box = VBoxContainer.new()
	_boss_box.anchor_left = 0.5
	_boss_box.anchor_right = 0.5
	_boss_box.anchor_top = 0.0
	_boss_box.anchor_bottom = 0.0
	_boss_box.offset_left = -75.0
	_boss_box.offset_right = 75.0
	_boss_box.offset_top = 2.0
	_boss_box.offset_bottom = 32.0
	_boss_box.visible = false
	_boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_boss_box)

	_boss_lbl = Label.new()
	_boss_lbl.text = "BOSS"
	_boss_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_lbl.add_theme_font_size_override("font_size", 9)
	_boss_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
	_boss_box.add_child(_boss_lbl)

	_boss_bar = ProgressBar.new()
	_boss_bar.custom_minimum_size = Vector2(150, 10)
	_boss_bar.show_percentage = false
	var bfill := StyleBoxFlat.new()
	bfill.bg_color = Color(0.95, 0.35, 0.15)
	_boss_bar.add_theme_stylebox_override("fill", bfill)
	_boss_box.add_child(_boss_bar)

	# Top-Right (anchored 1.0, 0.0 inside Safe Area): Prominent Exit button + Auto-Fire toggle
	_exit_btn = Button.new()
	_exit_btn.text = "◀ 나가기"
	_exit_btn.anchor_left = 1.0
	_exit_btn.anchor_right = 1.0
	_exit_btn.anchor_top = 0.0
	_exit_btn.anchor_bottom = 0.0
	_exit_btn.offset_left = -68.0
	_exit_btn.offset_right = -4.0
	_exit_btn.offset_top = 2.0
	_exit_btn.offset_bottom = 28.0
	_exit_btn.add_theme_font_size_override("font_size", 9)
	var exit_style := StyleBoxFlat.new()
	exit_style.bg_color = Color(0.82, 0.2, 0.24, 0.95)
	exit_style.border_color = Color(1.0, 1.0, 1.0, 0.85)
	exit_style.set_border_width_all(1)
	exit_style.set_corner_radius_all(4)
	_exit_btn.add_theme_stylebox_override("normal", exit_style)
	_exit_btn.pressed.connect(_on_exit_requested)
	_root.add_child(_exit_btn)

	_auto_btn = Button.new()
	_auto_btn.anchor_left = 1.0
	_auto_btn.anchor_right = 1.0
	_auto_btn.anchor_top = 0.0
	_auto_btn.anchor_bottom = 0.0
	_auto_btn.offset_left = -146.0
	_auto_btn.offset_right = -72.0
	_auto_btn.offset_top = 2.0
	_auto_btn.offset_bottom = 28.0
	_auto_btn.add_theme_font_size_override("font_size", 8)
	_auto_btn.pressed.connect(_on_toggle_auto_fire)
	_root.add_child(_auto_btn)

	var wpn_box := VBoxContainer.new()
	wpn_box.anchor_left = 1.0
	wpn_box.anchor_right = 1.0
	wpn_box.anchor_top = 0.0
	wpn_box.anchor_bottom = 0.0
	wpn_box.offset_left = -156.0
	wpn_box.offset_right = -4.0
	wpn_box.offset_top = 30.0
	wpn_box.offset_bottom = 60.0
	wpn_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(wpn_box)

	_weapon_label = Label.new()
	_weapon_label.text = "PISTOL"
	_weapon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_weapon_label.add_theme_font_size_override("font_size", 9)
	_weapon_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.4))
	wpn_box.add_child(_weapon_label)

	_ammo_label = Label.new()
	_ammo_label.text = "AMMO INF  BOMB 5"
	_ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ammo_label.add_theme_font_size_override("font_size", 8)
	wpn_box.add_child(_ammo_label)

	# Small optional Dev Debug toggle (default OFF; shows FPS, JumpState, timers, Touch Indices for QA)
	_debug_btn = Button.new()
	_debug_btn.text = "DBG"
	_debug_btn.anchor_left = 1.0
	_debug_btn.anchor_right = 1.0
	_debug_btn.anchor_top = 0.0
	_debug_btn.anchor_bottom = 0.0
	_debug_btn.offset_left = -180.0
	_debug_btn.offset_right = -150.0
	_debug_btn.offset_top = 2.0
	_debug_btn.offset_bottom = 24.0
	_debug_btn.add_theme_font_size_override("font_size", 7)
	_debug_btn.pressed.connect(_on_toggle_debug)
	_root.add_child(_debug_btn)

	_debug_label = Label.new()
	_debug_label.anchor_left = 0.0
	_debug_label.anchor_top = 0.0
	_debug_label.offset_left = 4.0
	_debug_label.offset_top = 60.0
	_debug_label.offset_right = 260.0
	_debug_label.offset_bottom = 96.0
	_debug_label.add_theme_font_size_override("font_size", 7)
	_debug_label.add_theme_color_override("font_color", Color(0.55, 1.0, 0.65))
	_debug_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_debug_label.visible = false
	_root.add_child(_debug_label)


func _build_touch_controls() -> void:
	# Left-Bottom 38% Touch Zone inside Safe Area: Floating Analog VirtualJoystick
	_joystick = VirtualJoystick.new()
	_joystick.anchor_left = 0.0
	_joystick.anchor_right = 0.38
	_joystick.anchor_top = 0.35
	_joystick.anchor_bottom = 1.0
	_joystick.offset_left = 0.0
	_joystick.offset_right = 0.0
	_joystick.offset_top = 0.0
	_joystick.offset_bottom = 0.0
	_root.add_child(_joystick)

	# Far Right-Bottom inside Safe Area: Big JUMP button
	_jump_btn = TouchActionButton.new()
	_jump_btn.action_name = "jump"
	_jump_btn.label_text = "JUMP"
	_jump_btn.base_color = Color(0.2, 0.62, 0.36, 0.78)
	_jump_btn.anchor_left = 1.0
	_jump_btn.anchor_right = 1.0
	_jump_btn.anchor_top = 1.0
	_jump_btn.anchor_bottom = 1.0
	_jump_btn.offset_right = -TOUCH_SAFE_MARGIN
	_jump_btn.offset_left = -TOUCH_SAFE_MARGIN - TOUCH_JUMP_BTN_SIZE.x
	_jump_btn.offset_bottom = -TOUCH_BOTTOM_MARGIN
	_jump_btn.offset_top = -TOUCH_BOTTOM_MARGIN - TOUCH_JUMP_BTN_SIZE.y
	_root.add_child(_jump_btn)

	# Beside JUMP: Big BOMB button
	_bomb_btn = TouchActionButton.new()
	_bomb_btn.action_name = "grenade"
	_bomb_btn.label_text = "BOMB"
	_bomb_btn.base_color = Color(0.82, 0.54, 0.14, 0.78)
	_bomb_btn.anchor_left = 1.0
	_bomb_btn.anchor_right = 1.0
	_bomb_btn.anchor_top = 1.0
	_bomb_btn.anchor_bottom = 1.0
	_bomb_btn.offset_right = _jump_btn.offset_left - TOUCH_BTN_SPACING
	_bomb_btn.offset_left = _bomb_btn.offset_right - TOUCH_BOMB_BTN_SIZE.x
	_bomb_btn.offset_bottom = -TOUCH_BOTTOM_MARGIN
	_bomb_btn.offset_top = -TOUCH_BOTTOM_MARGIN - TOUCH_BOMB_BTN_SIZE.y
	_root.add_child(_bomb_btn)

	# Optional manual FIRE button above JUMP (shown only when AUTO-FIRE is OFF)
	_fire_btn = TouchActionButton.new()
	_fire_btn.action_name = "fire"
	_fire_btn.label_text = "FIRE"
	_fire_btn.base_color = Color(0.85, 0.22, 0.24, 0.78)
	_fire_btn.anchor_left = 1.0
	_fire_btn.anchor_right = 1.0
	_fire_btn.anchor_top = 1.0
	_fire_btn.anchor_bottom = 1.0
	_fire_btn.offset_right = -TOUCH_SAFE_MARGIN
	_fire_btn.offset_left = -TOUCH_SAFE_MARGIN - TOUCH_FIRE_BTN_SIZE.x
	_fire_btn.offset_bottom = _jump_btn.offset_top - TOUCH_BTN_SPACING
	_fire_btn.offset_top = _fire_btn.offset_bottom - TOUCH_FIRE_BTN_SIZE.y
	_root.add_child(_fire_btn)


func _build_overlay() -> void:
	_overlay_panel = PanelContainer.new()
	_overlay_panel.anchor_left = 0.5
	_overlay_panel.anchor_right = 0.5
	_overlay_panel.anchor_top = 0.5
	_overlay_panel.anchor_bottom = 0.5
	_overlay_panel.offset_left = -148.0
	_overlay_panel.offset_right = 148.0
	_overlay_panel.offset_top = -84.0
	_overlay_panel.offset_bottom = 84.0
	_overlay_panel.visible = false
	_root.add_child(_overlay_panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_overlay_panel.add_child(vbox)

	_overlay_title = Label.new()
	_overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_title.add_theme_font_size_override("font_size", 14)
	vbox.add_child(_overlay_title)

	_overlay_info = Label.new()
	_overlay_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_info.add_theme_font_size_override("font_size", 9)
	vbox.add_child(_overlay_info)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	_next_btn = Button.new()
	_next_btn.text = "다음 스테이지 ▶"
	_next_btn.visible = false
	_next_btn.pressed.connect(_on_next_stage_pressed)
	btn_row.add_child(_next_btn)

	_retry_btn = Button.new()
	_retry_btn.text = "재도전"
	_retry_btn.pressed.connect(_on_retry_pressed)
	btn_row.add_child(_retry_btn)

	_title_btn = Button.new()
	_title_btn.text = "타이틀"
	_title_btn.pressed.connect(_on_title_pressed)
	btn_row.add_child(_title_btn)


func _build_exit_confirm() -> void:
	_exit_confirm_panel = PanelContainer.new()
	_exit_confirm_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	_exit_confirm_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_exit_confirm_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_exit_confirm_panel.visible = false
	var dim_style := StyleBoxFlat.new()
	dim_style.bg_color = Color(0.0, 0.0, 0.0, 0.55)
	_exit_confirm_panel.add_theme_stylebox_override("panel", dim_style)
	_root.add_child(_exit_confirm_panel)

	var center := CenterContainer.new()
	center.process_mode = Node.PROCESS_MODE_ALWAYS
	_exit_confirm_panel.add_child(center)

	var card := PanelContainer.new()
	card.process_mode = Node.PROCESS_MODE_ALWAYS
	card.custom_minimum_size = Vector2(236, 108)
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(vbox)

	var title := Label.new()
	title.text = "타이틀 화면으로 나갈까요?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 12)
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "진행 중인 스테이지가 일시정지되었습니다."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 8)
	vbox.add_child(sub)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(row)

	var resume_btn := Button.new()
	resume_btn.text = "계속하기"
	resume_btn.custom_minimum_size = Vector2(86, 26)
	resume_btn.pressed.connect(_on_exit_cancelled)
	row.add_child(resume_btn)

	var confirm_btn := Button.new()
	confirm_btn.text = "나가기"
	confirm_btn.custom_minimum_size = Vector2(86, 26)
	confirm_btn.pressed.connect(_on_title_pressed)
	row.add_child(confirm_btn)


func _release_all_touch_inputs() -> void:
	if is_instance_valid(_joystick):
		_joystick.force_release()
	if is_instance_valid(_jump_btn):
		_jump_btn.force_release()
	if is_instance_valid(_bomb_btn):
		_bomb_btn.force_release()
	if is_instance_valid(_fire_btn):
		_fire_btn.force_release()


func _on_exit_requested() -> void:
	if _overlay_panel.visible:
		_on_title_pressed()
		return
	_release_all_touch_inputs()
	get_tree().paused = true
	_exit_confirm_panel.visible = true


func _on_exit_cancelled() -> void:
	_release_all_touch_inputs()
	_exit_confirm_panel.visible = false
	get_tree().paused = false


func _on_toggle_debug() -> void:
	_debug_label.visible = not _debug_label.visible


func _process(_delta: float) -> void:
	if not _debug_label.visible:
		return
	var p := get_tree().get_first_node_in_group("player") as Player
	var state_names := ["GROUNDED", "COYOTE", "AIRBORNE", "DBL_USED"]
	var j_info := "NO_PLAYER"
	if is_instance_valid(p):
		var sname: String = state_names[clampi(p.jump_state, 0, state_names.size() - 1)]
		j_info = "%s J:%d COY:%.2f BUF:%.2f" % [sname, p.jumps_remaining, p._coyote_timer, p._jump_buffer_timer]
	var t_info := "JOY:%d JMP:%d BMB:%d V:(%.2f,%.2f)" % [
		_joystick._touch_index if is_instance_valid(_joystick) else -1,
		_jump_btn._touch_index if is_instance_valid(_jump_btn) else -1,
		_bomb_btn._touch_index if is_instance_valid(_bomb_btn) else -1,
		GameState.joystick_vector.x,
		GameState.joystick_vector.y,
	]
	_debug_label.text = "FPS:%d | %s\n%s" % [Engine.get_frames_per_second(), j_info, t_info]


func _on_toggle_auto_fire() -> void:
	GameState.auto_fire = not GameState.auto_fire
	GameState.save_progress()
	_refresh()


func _refresh() -> void:
	_hp_bar.value = GameState.hp
	var shield_tag := " [SHIELD]" if GameState.has_shield() else ""
	_hp_label.text = "HP %d%s" % [GameState.hp, shield_tag]
	_score_label.text = "SCORE %d   COIN %d" % [GameState.score, GameState.coins]

	var spec := WeaponData.get_spec(GameState.current_weapon)
	_weapon_label.text = "%s (%s)" % [spec["name"], spec["short"]]
	var ammo := GameState.get_current_ammo()
	var ammo_str := "INF" if ammo < 0 else str(ammo)
	_ammo_label.text = "AMMO %s  BOMB %d" % [ammo_str, GameState.grenades]

	_auto_btn.text = "자동사격: ON" if GameState.auto_fire else "자동사격: OFF"
	_fire_btn.visible = not GameState.auto_fire


func _on_weapon_changed(_w: int, _a: int) -> void:
	_refresh()


func _on_boss_hp_changed(current_hp: int, max_hp: int, vis: bool) -> void:
	_boss_box.visible = vis
	_boss_lbl.text = "BOSS: %s" % GameState.boss_name
	_boss_bar.max_value = max_hp
	_boss_bar.value = current_hp


func _on_game_over() -> void:
	_release_all_touch_inputs()
	AudioManager.stop_bgm()
	AudioManager.play_sfx("game_over", 0.0)
	_overlay_title.text = "GAME OVER"
	_overlay_title.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
	_overlay_info.text = "점수: %d  |  코인: %d\n등급: %s (최고 %d점)" % [
		GameState.score,
		GameState.coins,
		GameState.get_hero_rank(),
		GameState.high_score,
	]
	_next_btn.visible = false
	_retry_btn.text = "재도전"
	_overlay_panel.visible = true


func _on_stage_clear() -> void:
	_release_all_touch_inputs()
	var is_hidden := StageData.is_hidden_stage(GameState.current_stage)
	var has_next := (not is_hidden) and GameState.current_stage < StageData.TOTAL_STAGES
	var stars_str := "★".repeat(GameState.last_clear_stars) + "☆".repeat(3 - GameState.last_clear_stars)
	if is_hidden:
		_overlay_title.text = "★ HIDDEN CLEAR! %s" % stars_str
	elif has_next:
		_overlay_title.text = "STAGE %d CLEAR! %s" % [GameState.current_stage, stars_str]
	else:
		_overlay_title.text = "ALL %d CLEAR! %s" % [StageData.TOTAL_STAGES, stars_str]
	_overlay_title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	_overlay_info.text = "점수: %d → 점수 보너스 +%d코인!\n클리어 보상 +%d코인  |  랭크: %s" % [
		GameState.score,
		GameState.last_clear_score_bonus_coins,
		GameState.last_clear_coin_reward,
		GameState.get_hero_rank(),
	]
	_next_btn.visible = has_next
	_retry_btn.text = "다시 플레이"
	_overlay_panel.visible = true


func _on_next_stage_pressed() -> void:
	get_tree().paused = false
	GameState.advance_stage()
	get_tree().change_scene_to_file("res://scenes/stage_play.tscn")


func _on_retry_pressed() -> void:
	get_tree().paused = false
	GameState.reset_run()
	get_tree().reload_current_scene()


func _on_title_pressed() -> void:
	get_tree().paused = false
	_release_all_touch_inputs()
	AudioManager.stop_bgm()
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
