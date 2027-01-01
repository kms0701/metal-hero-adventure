extends Control

const HERO_LINES := [
	"안녕! 출격할까?",
	"간지러워요! 히히",
	"우와~ 공중제비!",
	"슈퍼 히어로 파워!",
	"최고의 팀장님! ★",
]

var _tab_mode: int = 0 # 0: Stage 1-10, 1: Stage 11-20, 2: Hidden Missions
var _stage_grid: GridContainer
var _info_label: Label
var _hero_btn: TextureButton
var _hero_bubble: PanelContainer
var _hero_bubble_lbl: Label
var _hero_tap_count: int = 0
var _hero_tap_interval: float = 0.0
var _hero_rest_timer: float = 0.0
var _hero_spin_timer: float = 0.0
var _hero_bubble_timer: float = 0.0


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

	# Interactive tappable Hero preview on the Title Screen!
	_hero_btn = TextureButton.new()
	_hero_btn.texture_normal = load("res://assets/sprites/player/idle.png") as Texture2D
	_hero_btn.position = Vector2(14, 106)
	_hero_btn.size = Vector2(68, 80)
	_hero_btn.pivot_offset = Vector2(34, 40)
	_hero_btn.ignore_texture_size = true
	_hero_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	_hero_btn.pressed.connect(_on_hero_tapped)
	add_child(_hero_btn)

	_hero_bubble = PanelContainer.new()
	_hero_bubble.position = Vector2(6, 78)
	_hero_bubble.custom_minimum_size = Vector2(88, 18)
	_hero_bubble.visible = false
	var bstyle := StyleBoxFlat.new()
	bstyle.bg_color = Color(1.0, 1.0, 1.0, 0.95)
	bstyle.border_color = Color(0.12, 0.14, 0.2)
	bstyle.set_border_width_all(1)
	bstyle.set_corner_radius_all(4)
	_hero_bubble.add_theme_stylebox_override("panel", bstyle)
	add_child(_hero_bubble)

	_hero_bubble_lbl = Label.new()
	_hero_bubble_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero_bubble_lbl.add_theme_font_size_override("font_size", 8)
	_hero_bubble_lbl.add_theme_color_override("font_color", Color(0.1, 0.12, 0.18))
	_hero_bubble.add_child(_hero_bubble_lbl)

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

	var action_row := HBoxContainer.new()
	action_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(action_row)

	var start_btn := Button.new()
	var start_cfg := StageData.get_stage(GameState.current_stage)
	start_btn.text = "▶ 출격 (%s)" % String(start_cfg["short"])
	start_btn.custom_minimum_size = Vector2(170, 24)
	start_btn.add_theme_font_size_override("font_size", 10)
	start_btn.pressed.connect(func(): _launch_stage(GameState.current_stage))
	action_row.add_child(start_btn)

	var diff_btn := Button.new()
	diff_btn.text = "난이도: %s (LV.%d)" % [GameState.get_difficulty_label(), GameState.get_difficulty_level()]
	diff_btn.custom_minimum_size = Vector2(138, 24)
	diff_btn.add_theme_font_size_override("font_size", 9)
	diff_btn.pressed.connect(func():
		GameState.cycle_difficulty_tier()
		diff_btn.text = "난이도: %s (LV.%d)" % [GameState.get_difficulty_label(), GameState.get_difficulty_level()]
		AudioManager.play_sfx("pickup_coin", 0.08)
	)
	action_row.add_child(diff_btn)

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
	_info_label.text = "왼쪽 캐릭터를 연타해 보세요! 말하거나 공중제비를 돌아요!"
	_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info_label.add_theme_font_size_override("font_size", 8)
	vbox.add_child(_info_label)

	_rebuild_grid()


func _process(delta: float) -> void:
	if _hero_tap_interval > 0.0:
		_hero_tap_interval = maxf(0.0, _hero_tap_interval - delta)
	if _hero_rest_timer > 0.0:
		_hero_rest_timer = maxf(0.0, _hero_rest_timer - delta)
	if _hero_bubble_timer > 0.0:
		_hero_bubble_timer = maxf(0.0, _hero_bubble_timer - delta)
		if _hero_bubble_timer == 0.0:
			_hero_bubble.visible = false
	if _hero_spin_timer > 0.0:
		_hero_spin_timer = maxf(0.0, _hero_spin_timer - delta)
		_hero_btn.rotation += TAU * 2.5 * delta
		_hero_btn.modulate = Color.from_hsv(fmod(_hero_spin_timer * 3.0, 1.0), 0.4, 1.0)
		if _hero_spin_timer == 0.0:
			_hero_btn.rotation = 0.0
			_hero_btn.modulate = Color.WHITE


func _on_hero_tapped() -> void:
	if _hero_tap_interval > 0.0:
		return
	_hero_tap_interval = 0.2
	if _hero_rest_timer > 0.0:
		_hero_bubble_lbl.text = "어지러워요~ 잠시 휴식!"
		_hero_bubble.visible = true
		_hero_bubble_timer = 1.2
		return

	_hero_tap_count += 1
	var idx := (_hero_tap_count - 1) % HERO_LINES.size()
	_hero_bubble_lbl.text = HERO_LINES[idx]
	_hero_bubble.visible = true
	_hero_bubble_timer = 1.8

	if idx >= 2:
		_hero_spin_timer = 0.45
		_hero_btn.texture_normal = load("res://assets/sprites/player/jump.png") as Texture2D
		AudioManager.play_sfx("pickup_weapon", 0.12)
	else:
		_hero_btn.texture_normal = load("res://assets/sprites/player/aim_up.png" if idx == 1 else "res://assets/sprites/player/idle.png") as Texture2D
		AudioManager.play_sfx("jump", 0.15)

	if idx == HERO_LINES.size() - 1:
		_hero_rest_timer = 2.5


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
		_info_label.text = "캐릭터를 연타하면 말하고 공중제비를 돌아요! (Stage 3,8,15 비밀 열쇠)"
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
