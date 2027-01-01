extends Control

const STAGE_LABELS := [
	"1. 정글",
	"2. 사막",
	"3. 연구소",
	"4. 설원",
	"5. 우주",
	"6. 화산",
	"7. 해저",
	"8. 전함",
	"9. 사이버",
	"10. 최종",
]


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var bg := TextureRect.new()
	bg.texture = load("res://assets/backgrounds/jungle_sky.png") as Texture2D
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(bg)

	var mid := TextureRect.new()
	mid.texture = load("res://assets/backgrounds/jungle_mid.png") as Texture2D
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	mid.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(mid)

	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.08, 0.1, 0.52)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var hero := TextureRect.new()
	hero.texture = load("res://assets/sprites/player/idle.png") as Texture2D
	hero.position = Vector2(16, 100)
	hero.size = Vector2(68, 80)
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(hero)

	var vbox := VBoxContainer.new()
	vbox.position = Vector2(92, 12)
	vbox.size = Vector2(376, 246)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(vbox)

	var title := Label.new()
	title.text = "메탈 히어로 어드벤처"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.28))
	vbox.add_child(title)

	var record := Label.new()
	record.text = "최고 점수: %d  |  보유 코인: %d  |  해금: %d/%d" % [
		GameState.high_score,
		GameState.total_coins,
		GameState.unlocked_stage,
		StageData.TOTAL_STAGES,
	]
	record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	record.add_theme_font_size_override("font_size", 9)
	record.add_theme_color_override("font_color", Color(0.75, 0.95, 1.0))
	vbox.add_child(record)

	var start_btn := Button.new()
	start_btn.text = "▶  출격하기 (STAGE %d)" % GameState.current_stage
	start_btn.custom_minimum_size = Vector2(200, 26)
	start_btn.pressed.connect(func(): _launch_stage(GameState.current_stage))
	vbox.add_child(start_btn)

	# 10-Stage Selector Grid (5 columns x 2 rows)
	var stage_grid := GridContainer.new()
	stage_grid.columns = 5
	vbox.add_child(stage_grid)

	for i in range(STAGE_LABELS.size()):
		var sid := i + 1
		var btn := Button.new()
		btn.text = STAGE_LABELS[i]
		btn.add_theme_font_size_override("font_size", 8)
		btn.custom_minimum_size = Vector2(70, 24)
		btn.pressed.connect(func(): _launch_stage(sid))
		stage_grid.add_child(btn)

	var hint := Label.new()
	hint.text = "이동: 터치패드/WASD | 발사: A/Z·J | 점프: B/Space | 수류탄: C/L | 무기: WPN/Q"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 8)
	vbox.add_child(hint)


func _launch_stage(stage_id: int) -> void:
	AudioManager.play_sfx("pickup_weapon", 0.0)
	GameState.current_stage = clampi(stage_id, 1, StageData.TOTAL_STAGES)
	GameState.reset_run()
	get_tree().change_scene_to_file("res://scenes/stage_play.tscn")
