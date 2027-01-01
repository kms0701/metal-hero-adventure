class_name GameHUD
extends CanvasLayer

# Touch control tuning constants (adjust here after real-device playtest)
const TOUCH_SAFE_MARGIN := 12.0
const TOUCH_BOTTOM_MARGIN := 12.0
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
var _boss_box: VBoxContainer
var _boss_lbl: Label
var _boss_bar: ProgressBar
var _overlay_panel: PanelContainer
var _overlay_title: Label
var _overlay_info: Label
var _next_btn: Button
var _retry_btn: Button
var _title_btn: Button
var _joystick: VirtualJoystick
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

	GameState.stats_changed.connect(_refresh)
	GameState.weapon_changed.connect(_on_weapon_changed)
	GameState.boss_hp_changed.connect(_on_boss_hp_changed)
	GameState.game_over_triggered.connect(_on_game_over)
	GameState.stage_cleared.connect(_on_stage_clear)
	_refresh()


func _build_top_hud() -> void:
	# Top-Left (anchored 0,0): HP, Score, Coins, Stage LV
	var tl := VBoxContainer.new()
	tl.anchor_left = 0.0
	tl.anchor_top = 0.0
	tl.anchor_right = 0.0
	tl.anchor_bottom = 0.0
	tl.offset_left = 10.0
	tl.offset_top = 6.0
	tl.offset_right = 190.0
	tl.offset_bottom = 66.0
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
	_boss_box.offset_top = 6.0
	_boss_box.offset_bottom = 36.0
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

	# Top-Right (anchored 1.0, 0.0): Prominent Exit button + Auto-Fire toggle (guaranteed on-screen!)
	_exit_btn = Button.new()
	_exit_btn.text = "◀ 나가기"
	_exit_btn.anchor_left = 1.0
	_exit_btn.anchor_right = 1.0
	_exit_btn.anchor_top = 0.0
	_exit_btn.anchor_bottom = 0.0
	_exit_btn.offset_left = -70.0
	_exit_btn.offset_right = -10.0
	_exit_btn.offset_top = 6.0
	_exit_btn.offset_bottom = 28.0
	_exit_btn.add_theme_font_size_override("font_size", 9)
	var exit_style := StyleBoxFlat.new()
	exit_style.bg_color = Color(0.82, 0.2, 0.24, 0.95)
	exit_style.border_color = Color(1.0, 1.0, 1.0, 0.8)
	exit_style.set_border_width_all(1)
	exit_style.set_corner_radius_all(4)
	_exit_btn.add_theme_stylebox_override("normal", exit_style)
	_exit_btn.pressed.connect(_on_title_pressed)
	_root.add_child(_exit_btn)

	_auto_btn = Button.new()
	_auto_btn.anchor_left = 1.0
	_auto_btn.anchor_right = 1.0
	_auto_btn.anchor_top = 0.0
	_auto_btn.anchor_bottom = 0.0
	_auto_btn.offset_left = -146.0
	_auto_btn.offset_right = -74.0
	_auto_btn.offset_top = 6.0
	_auto_btn.offset_bottom = 28.0
	_auto_btn.add_theme_font_size_override("font_size", 8)
	_auto_btn.pressed.connect(_on_toggle_auto_fire)
	_root.add_child(_auto_btn)

	# Weapon & Ammo neatly below top-right buttons
	var wpn_box := VBoxContainer.new()
	wpn_box.anchor_left = 1.0
	wpn_box.anchor_right = 1.0
	wpn_box.anchor_top = 0.0
	wpn_box.anchor_bottom = 0.0
	wpn_box.offset_left = -160.0
	wpn_box.offset_right = -10.0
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


func _build_touch_controls() -> void:
	# Far Left-Bottom Touch Zone (anchor 0..0.42, 0.35..1.0): Floating Analog VirtualJoystick
	_joystick = VirtualJoystick.new()
	_joystick.anchor_left = 0.0
	_joystick.anchor_right = 0.42
	_joystick.anchor_top = 0.35
	_joystick.anchor_bottom = 1.0
	_joystick.offset_left = 0.0
	_joystick.offset_right = 0.0
	_joystick.offset_top = 0.0
	_joystick.offset_bottom = 0.0
	_root.add_child(_joystick)

	# Far Right-Bottom (anchor 1.0, 1.0): Big JUMP button pinned to right edge
	var jump_btn := TouchActionButton.new()
	jump_btn.action_name = "jump"
	jump_btn.label_text = "JUMP"
	jump_btn.base_color = Color(0.2, 0.62, 0.36, 0.78)
	jump_btn.anchor_left = 1.0
	jump_btn.anchor_right = 1.0
	jump_btn.anchor_top = 1.0
	jump_btn.anchor_bottom = 1.0
	jump_btn.offset_right = -TOUCH_SAFE_MARGIN
	jump_btn.offset_left = -TOUCH_SAFE_MARGIN - TOUCH_JUMP_BTN_SIZE.x
	jump_btn.offset_bottom = -TOUCH_BOTTOM_MARGIN
	jump_btn.offset_top = -TOUCH_BOTTOM_MARGIN - TOUCH_JUMP_BTN_SIZE.y
	_root.add_child(jump_btn)

	# Right-Bottom beside JUMP (anchor 1.0, 1.0): Big BOMB button
	var bomb_btn := TouchActionButton.new()
	bomb_btn.action_name = "grenade"
	bomb_btn.label_text = "BOMB"
	bomb_btn.base_color = Color(0.82, 0.54, 0.14, 0.78)
	bomb_btn.anchor_left = 1.0
	bomb_btn.anchor_right = 1.0
	bomb_btn.anchor_top = 1.0
	bomb_btn.anchor_bottom = 1.0
	bomb_btn.offset_right = jump_btn.offset_left - TOUCH_BTN_SPACING
	bomb_btn.offset_left = bomb_btn.offset_right - TOUCH_BOMB_BTN_SIZE.x
	bomb_btn.offset_bottom = -TOUCH_BOTTOM_MARGIN
	bomb_btn.offset_top = -TOUCH_BOTTOM_MARGIN - TOUCH_BOMB_BTN_SIZE.y
	_root.add_child(bomb_btn)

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
	_fire_btn.offset_bottom = jump_btn.offset_top - TOUCH_BTN_SPACING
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
	GameState.advance_stage()
	get_tree().change_scene_to_file("res://scenes/stage_play.tscn")


func _on_retry_pressed() -> void:
	GameState.reset_run()
	get_tree().reload_current_scene()


func _on_title_pressed() -> void:
	AudioManager.stop_bgm()
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
