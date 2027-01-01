class_name GameHUD
extends CanvasLayer

# Touch control tuning constants (adjust here after real-device playtest)
const TOUCH_SAFE_MARGIN := 10.0
const TOUCH_BOTTOM_MARGIN := 10.0
const TOUCH_BTN_SPACING := 10.0
const TOUCH_JUMP_BTN_SIZE := Vector2(54.0, 50.0)
const TOUCH_BOMB_BTN_SIZE := Vector2(48.0, 42.0)
const TOUCH_FIRE_BTN_SIZE := Vector2(48.0, 42.0)

var _top_right_box: VBoxContainer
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
var _touch_root: Control
var _joystick: VirtualJoystick
var _jump_btn: TouchScreenButton
var _jump_lbl: Label
var _bomb_btn: TouchScreenButton
var _bomb_lbl: Label
var _fire_btn: TouchScreenButton
var _fire_lbl: Label
var _manual_fire_group: Control


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_top_hud()
	_build_touch_controls()
	_build_overlay()

	get_viewport().size_changed.connect(_layout_hud)
	GameState.stats_changed.connect(_refresh)
	GameState.weapon_changed.connect(_on_weapon_changed)
	GameState.boss_hp_changed.connect(_on_boss_hp_changed)
	GameState.game_over_triggered.connect(_on_game_over)
	GameState.stage_cleared.connect(_on_stage_clear)
	_layout_hud()
	_refresh()


func _get_vp_size() -> Vector2:
	var vp := get_viewport().get_visible_rect().size
	return vp if vp.x > 0.0 and vp.y > 0.0 else Vector2(480.0, 270.0)


func _build_top_hud() -> void:
	# Top-Left: HP, Score, Coins, Stage
	var tl := VBoxContainer.new()
	tl.position = Vector2(8, 5)
	tl.size = Vector2(180, 60)
	add_child(tl)

	var hp_row := HBoxContainer.new()
	tl.add_child(hp_row)

	_hp_label = Label.new()
	_hp_label.text = "HP 100"
	_hp_label.add_theme_font_size_override("font_size", 10)
	hp_row.add_child(_hp_label)

	_hp_bar = ProgressBar.new()
	_hp_bar.custom_minimum_size = Vector2(82, 10)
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

	# Top-Center: Boss HP Bar (dynamically centered in _layout_hud)
	_boss_box = VBoxContainer.new()
	_boss_box.size = Vector2(150, 30)
	_boss_box.visible = false
	add_child(_boss_box)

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

	# Top-Right: Weapon, Ammo, Auto-Fire & Prominent Exit button (anchored to true right edge)
	_top_right_box = VBoxContainer.new()
	_top_right_box.size = Vector2(156, 66)
	add_child(_top_right_box)

	_weapon_label = Label.new()
	_weapon_label.text = "PISTOL"
	_weapon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_weapon_label.add_theme_font_size_override("font_size", 10)
	_weapon_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.4))
	_top_right_box.add_child(_weapon_label)

	_ammo_label = Label.new()
	_ammo_label.text = "AMMO INF  BOMB 5"
	_ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ammo_label.add_theme_font_size_override("font_size", 9)
	_top_right_box.add_child(_ammo_label)

	var top_btn_row := HBoxContainer.new()
	top_btn_row.alignment = BoxContainer.ALIGNMENT_END
	_top_right_box.add_child(top_btn_row)

	_auto_btn = Button.new()
	_auto_btn.add_theme_font_size_override("font_size", 8)
	_auto_btn.custom_minimum_size = Vector2(72, 20)
	_auto_btn.pressed.connect(_on_toggle_auto_fire)
	top_btn_row.add_child(_auto_btn)

	_exit_btn = Button.new()
	_exit_btn.text = "◀ 나가기"
	_exit_btn.add_theme_font_size_override("font_size", 9)
	_exit_btn.custom_minimum_size = Vector2(56, 20)
	var exit_style := StyleBoxFlat.new()
	exit_style.bg_color = Color(0.75, 0.2, 0.22, 0.9)
	exit_style.set_corner_radius_all(3)
	_exit_btn.add_theme_stylebox_override("normal", exit_style)
	_exit_btn.pressed.connect(_on_title_pressed)
	top_btn_row.add_child(_exit_btn)


func _make_btn_tex(w: int, h: int, fill: Color, border: Color) -> ImageTexture:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(fill)
	for x in range(w):
		img.set_pixel(x, 0, border)
		img.set_pixel(x, h - 1, border)
	for y in range(h):
		img.set_pixel(0, y, border)
		img.set_pixel(w - 1, y, border)
	return ImageTexture.create_from_image(img)


func _create_touch_btn(parent: Control, size: Vector2, text: String, action: String, color: Color) -> Array:
	var btn := TouchScreenButton.new()
	btn.action = action
	btn.texture_normal = _make_btn_tex(int(size.x), int(size.y), color, Color(1, 1, 1, 0.65))
	btn.texture_pressed = _make_btn_tex(int(size.x), int(size.y), color.lightened(0.28), Color(1, 1, 1, 0.95))
	parent.add_child(btn)

	var lbl := Label.new()
	lbl.text = text
	lbl.size = size
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(lbl)
	return [btn, lbl]


func _build_touch_controls() -> void:
	_touch_root = Control.new()
	_touch_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_touch_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_touch_root)

	# Far Left-Bottom: Multi-touch Virtual Joystick
	_joystick = VirtualJoystick.new()
	_touch_root.add_child(_joystick)

	# Far Right-Bottom: Big JUMP + BOMB (positions set dynamically in _layout_hud)
	var jump_pair := _create_touch_btn(_touch_root, TOUCH_JUMP_BTN_SIZE, "JUMP", "jump", Color(0.2, 0.58, 0.34, 0.72))
	_jump_btn = jump_pair[0]
	_jump_lbl = jump_pair[1]

	var bomb_pair := _create_touch_btn(_touch_root, TOUCH_BOMB_BTN_SIZE, "BOMB", "grenade", Color(0.78, 0.52, 0.14, 0.72))
	_bomb_btn = bomb_pair[0]
	_bomb_lbl = bomb_pair[1]

	# Optional manual FIRE button (shown only if AUTO-FIRE OFF)
	_manual_fire_group = Control.new()
	_manual_fire_group.set_anchors_preset(Control.PRESET_FULL_RECT)
	_manual_fire_group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_touch_root.add_child(_manual_fire_group)
	var fire_pair := _create_touch_btn(_manual_fire_group, TOUCH_FIRE_BTN_SIZE, "FIRE", "fire", Color(0.82, 0.22, 0.24, 0.72))
	_fire_btn = fire_pair[0]
	_fire_lbl = fire_pair[1]


func _layout_hud() -> void:
	var vp := _get_vp_size()

	# Anchor top-center Boss bar & top-right Weapon/Exit box to actual screen width
	_boss_box.position = Vector2((vp.x - _boss_box.size.x) * 0.5, 6.0)
	_top_right_box.position = Vector2(vp.x - _top_right_box.size.x - 8.0, 5.0)
	_overlay_panel.position = Vector2((vp.x - _overlay_panel.size.x) * 0.5, (vp.y - _overlay_panel.size.y) * 0.5)

	# Far Left-Bottom: Joystick hugs left edge
	var joy_h := VirtualJoystick.BASE_RADIUS * 2.0 + 16.0
	_joystick.position = Vector2(TOUCH_SAFE_MARGIN, vp.y - TOUCH_BOTTOM_MARGIN - joy_h)

	# Far Right-Bottom: JUMP hugs right edge, BOMB sits neatly beside JUMP
	var jump_pos := Vector2(
		vp.x - TOUCH_SAFE_MARGIN - TOUCH_JUMP_BTN_SIZE.x,
		vp.y - TOUCH_BOTTOM_MARGIN - TOUCH_JUMP_BTN_SIZE.y
	)
	_jump_btn.position = jump_pos
	_jump_lbl.position = jump_pos

	var bomb_pos := Vector2(
		jump_pos.x - TOUCH_BTN_SPACING - TOUCH_BOMB_BTN_SIZE.x,
		vp.y - TOUCH_BOTTOM_MARGIN - TOUCH_BOMB_BTN_SIZE.y
	)
	_bomb_btn.position = bomb_pos
	_bomb_lbl.position = bomb_pos

	var fire_pos := Vector2(
		vp.x - TOUCH_SAFE_MARGIN - TOUCH_FIRE_BTN_SIZE.x,
		jump_pos.y - TOUCH_BTN_SPACING - TOUCH_FIRE_BTN_SIZE.y
	)
	_fire_btn.position = fire_pos
	_fire_lbl.position = fire_pos


func _build_overlay() -> void:
	_overlay_panel = PanelContainer.new()
	_overlay_panel.size = Vector2(296, 168)
	_overlay_panel.visible = false
	add_child(_overlay_panel)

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
	_manual_fire_group.visible = not GameState.auto_fire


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
