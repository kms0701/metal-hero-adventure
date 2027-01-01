extends Control

var _tab_mode: int = 0 # 0: Stage 1-10, 1: Stage 11-20, 2: Hidden Missions
var _stage_grid: GridContainer
var _info_label: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var bg := TextureRect.new()
	bg.texture = load("res://assets/backgrounds/jungle_sky.png") as Texture2D
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(bg)

	var mid := TextureRect.new()
	mid.texture = load("res://assets/backgrounds/jungle_mid.png") as Texture2D
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	mid.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(mid)

	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.08, 0.1, 0.54)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var hero := TextureRect.new()
	hero.texture = load("res://assets/sprites/player/idle.png") as Texture2D
	hero.position = Vector2(14, 102)
	hero.size = Vector2(68, 80)
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(hero)

	var vbox := VBoxContainer.new()
	vbox.position = Vector2(88, 10)
	vbox.size = Vector2(382, 250)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(vbox)

	var title := Label.new()
	title.text = "메탈 히어로 어드벤처"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.28))
	vbox.add_child(title)

	var record := Label.new()
	record.text = "[%s] 최고 %d점 | 코인 %d | 스테이지 %d/%d | 히든 %d/3" % [
		GameState.get_hero_rank(),
		GameState.high_score,
		GameState.total_coins,
		GameState.unlocked_stage,
		StageData.TOTAL_STAGES,
		GameState.hidden_unlocked.size(),
	]
	record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	record.add_theme_font_size_override("font_size", 8)
	record.add_theme_color_override("font_color", Color(0.75, 0.95, 1.0))
	vbox.add_child(record)

	var start_btn := Button.new()
	var start_cfg := StageData.get_stage(GameState.current_stage)
	start_btn.text = "▶  출격하기 (%s)" % String(start_cfg["short"])
	start_btn.custom_minimum_size = Vector2(210, 24)
	start_btn.add_theme_font_size_override("font_size", 10)
	start_btn.pressed.connect(func(): _launch_stage(GameState.current_stage))
	vbox.add_child(start_btn)

	# Tab Row: Stage 1-10 | Stage 11-20 | ★ 히든 미션
	var tab_row := HBoxContainer.new()
	tab_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(tab_row)

	var tabs := [
		["STAGE 1~10", 0],
		["STAGE 11~20", 1],
		["★ 히든 미션", 2],
	]
	for t in tabs:
		var tb := Button.new()
		tb.text = t[0]
		tb.add_theme_font_size_override("font_size", 9)
		tb.custom_minimum_size = Vector2(114, 22)
		var mode: int = t[1]
		tb.pressed.connect(func(): _switch_tab(mode))
		tab_row.add_child(tb)

	_stage_grid = GridContainer.new()
	_stage_grid.columns = 5
	vbox.add_child(_stage_grid)

	_info_label = Label.new()
	_info_label.text = "이동: 터치패드/WASD | 발사: A/Z·J | 점프: B/Space | 수류탄: C/L | 무기: WPN/Q"
	_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info_label.add_theme_font_size_override("font_size", 8)
	vbox.add_child(_info_label)

	_rebuild_grid()


func _switch_tab(mode: int) -> void:
	_tab_mode = mode
	_rebuild_grid()


func _rebuild_grid() -> void:
	for child in _stage_grid.get_children():
		child.queue_free()

	if _tab_mode == 0:
		_stage_grid.columns = 5
		for sid in range(1, 11):
			_add_stage_btn(sid)
		_info_label.text = "Stage 3, 8, 15 높은 발판에 '비밀 열쇠'가 숨겨져 있습니다!"
	elif _tab_mode == 1:
		_stage_grid.columns = 5
		for sid in range(11, 21):
			_add_stage_btn(sid)
		_info_label.text = "STAGE 11~20: 고대 유적부터 은하 제국 핵심부까지 도전하세요!"
	else:
		_stage_grid.columns = 1
		for sid in StageData.HIDDEN_STAGE_IDS:
			var cfg := StageData.get_stage(sid)
			var unlocked := GameState.is_hidden_unlocked(sid)
			var btn := Button.new()
			btn.add_theme_font_size_override("font_size", 9)
			btn.custom_minimum_size = Vector2(360, 22)
			if unlocked:
				btn.text = "%s  [보상: +%d점 / +%d코인]" % [cfg["name"], cfg["reward_score"], cfg["reward_coins"]]
				btn.pressed.connect(func(): _launch_stage(sid))
			else:
				btn.text = "🔒 %s  (해금: %s)" % [cfg["short"], cfg["unlock_hint"]]
				btn.disabled = true
			_stage_grid.add_child(btn)
		_info_label.text = "히든 미션은 조건 달성 또는 스테이지 속 비밀 열쇠 획득 시 해금됩니다!"


func _add_stage_btn(sid: int) -> void:
	var cfg := StageData.get_stage(sid)
	var btn := Button.new()
	btn.text = String(cfg["short"])
	btn.add_theme_font_size_override("font_size", 8)
	btn.custom_minimum_size = Vector2(72, 24)
	btn.pressed.connect(func(): _launch_stage(sid))
	_stage_grid.add_child(btn)


func _launch_stage(stage_id: int) -> void:
	AudioManager.play_sfx("pickup_weapon", 0.0)
	GameState.current_stage = stage_id if StageData.is_valid_stage(stage_id) else 1
	GameState.reset_run()
	get_tree().change_scene_to_file("res://scenes/stage_play.tscn")
