class_name GameHUD
extends CanvasLayer

# Touch control tuning constants (adjust here after real-device playtest)
const TOUCH_SAFE_MARGIN := 14.0
const TOUCH_BOTTOM_MARGIN := 14.0
const TOUCH_BTN_SPACING := 12.0
const TOUCH_MOVE_BTN_SIZE := Vector2(46.0, 44.0)
const TOUCH_UP_BTN_SIZE := Vector2(46.0, 36.0)
const TOUCH_JUMP_BTN_SIZE := Vector2(56.0, 52.0)
const TOUCH_BOMB_BTN_SIZE := Vector2(52.0, 44.0)
const TOUCH_FIRE_BTN_SIZE := Vector2(52.0, 44.0)
const VIEWPORT_SIZE := Vector2(480.0, 270.0)

var _hp_bar: ProgressBar
var _hp_label: Label
var _score_label: Label
var _stage_label: Label
var _weapon_label: Label
var _ammo_label: Label
var _auto_btn: Button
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
var _manual_fire_group: Control


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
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
	# Top-Left: HP, Score, Coins, Stage
	var tl := VBoxContainer.new()
	tl.position = Vector2(8, 5)
	tl.size = Vector2(165, 60)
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

	# Top-Center: Boss HP Bar
	_boss_box = VBoxContainer.new()
	_boss_box.position = Vector2(165, 6)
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

	# Top-Right: Current Weapon, Ammo, Auto-Fire Toggle
	var tr := VBoxContainer.new()
	tr.position = Vector2(332, 5)
	tr.size = Vector2(140, 62)
	add_child(tr)

	_weapon_label = Label.new()
	_weapon_label.text = "PISTOL"
	_weapon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_weapon_label.add_theme_font_size_override("font_size", 10)
	_weapon_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.4))
	tr.add_child(_weapon_label)

	_ammo_label = Label.new()
	_ammo_label.text = "AMMO INF  BOMB 5"
	_ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ammo_label.add_theme_font_size_override("font_size", 9)
	tr.add_child(_ammo_label)

	_auto_btn = Button.new()
	_auto_btn.add_theme_font_size_override("font_size", 8)
	_auto_btn.custom_minimum_size = Vector2(84, 18)
	_auto_btn.pressed.connect(_on_toggle_auto_fire)
	tr.add_child(_auto_btn)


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


func _add_touch_btn(parent: Control, pos: Vector2, size: Vector2, text: String, action: String, color: Color) -> void:
	var btn := TouchScreenButton.new()
	btn.position = pos
	btn.action = action
	btn.passby_press = (action in ["move_left", "move_right", "aim_up"])
	btn.texture_normal = _make_btn_tex(int(size.x), int(size.y), color, Color(1, 1, 1, 0.6))
	btn.texture_pressed = _make_btn_tex(int(size.x), int(size.y), color.lightened(0.28), Color(1, 1, 1, 0.95))
	parent.add_child(btn)

	var lbl := Label.new()
	lbl.text = text
	lbl.position = pos
	lbl.size = size
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(lbl)


func _build_touch_controls() -> void:
	_touch_root = Control.new()
	_touch_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_touch_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_touch_root)

	# Kid-friendly simplified 2-thumb layout (5 big buttons with Auto-Fire ON)
	# All positions derived from TOUCH_* constants for easy device-size tuning.
	var pad_col := Color(0.12, 0.16, 0.22, 0.62)
	var left_y := VIEWPORT_SIZE.y - TOUCH_BOTTOM_MARGIN - TOUCH_MOVE_BTN_SIZE.y
	var left_x := TOUCH_SAFE_MARGIN
	var right_x := left_x + TOUCH_MOVE_BTN_SIZE.x + TOUCH_BTN_SPACING
	var up_x := left_x + (TOUCH_MOVE_BTN_SIZE.x + TOUCH_BTN_SPACING) * 0.5
	var up_y := left_y - TOUCH_UP_BTN_SIZE.y - (TOUCH_BTN_SPACING * 0.5)

	_add_touch_btn(_touch_root, Vector2(left_x, left_y), TOUCH_MOVE_BTN_SIZE, "◀", "move_left", pad_col)
	_add_touch_btn(_touch_root, Vector2(right_x, left_y), TOUCH_MOVE_BTN_SIZE, "▶", "move_right", pad_col)
	_add_touch_btn(_touch_root, Vector2(up_x, up_y), TOUCH_UP_BTN_SIZE, "▲ UP", "aim_up", pad_col)

	# Right thumb: Big JUMP + BOMB
	var jump_pos := Vector2(
		VIEWPORT_SIZE.x - TOUCH_SAFE_MARGIN - TOUCH_JUMP_BTN_SIZE.x,
		VIEWPORT_SIZE.y - TOUCH_BOTTOM_MARGIN - TOUCH_JUMP_BTN_SIZE.y
	)
	var bomb_pos := Vector2(
		jump_pos.x - TOUCH_BTN_SPACING - TOUCH_BOMB_BTN_SIZE.x,
		VIEWPORT_SIZE.y - TOUCH_BOTTOM_MARGIN - TOUCH_BOMB_BTN_SIZE.y
	)
	_add_touch_btn(_touch_root, jump_pos, TOUCH_JUMP_BTN_SIZE, "JUMP", "jump", Color(0.2, 0.58, 0.34, 0.7))
	_add_touch_btn(_touch_root, bomb_pos, TOUCH_BOMB_BTN_SIZE, "BOMB", "grenade", Color(0.78, 0.52, 0.14, 0.7))

	# Optional manual FIRE button (shown only if user toggles AUTO-FIRE OFF)
	_manual_fire_group = Control.new()
	_manual_fire_group.set_anchors_preset(Control.PRESET_FULL_RECT)
	_manual_fire_group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_touch_root.add_child(_manual_fire_group)
	var fire_pos := Vector2(
		VIEWPORT_SIZE.x - TOUCH_SAFE_MARGIN - TOUCH_FIRE_BTN_SIZE.x,
		jump_pos.y - TOUCH_BTN_SPACING - TOUCH_FIRE_BTN_SIZE.y
	)
	_add_touch_btn(_manual_fire_group, fire_pos, TOUCH_FIRE_BTN_SIZE, "FIRE", "fire", Color(0.82, 0.22, 0.24, 0.7))


func _build_overlay() -> void:
	_overlay_panel = PanelContainer.new()
	_overlay_panel.position = Vector2(92, 50)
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
