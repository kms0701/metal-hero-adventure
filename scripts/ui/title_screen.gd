extends Control


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# Retro Jungle background preview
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
	dim.color = Color(0.05, 0.08, 0.1, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	# Hero preview sprite
	var hero := TextureRect.new()
	hero.texture = load("res://assets/sprites/player/idle.png") as Texture2D
	hero.position = Vector2(56, 108)
	hero.size = Vector2(84, 96)
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(hero)

	# Title & Start Menu
	var vbox := VBoxContainer.new()
	vbox.position = Vector2(150, 34)
	vbox.size = Vector2(290, 200)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(vbox)

	var title := Label.new()
	title.text = "메탈 히어로 어드벤처"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.28))
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "STAGE 1: 정글 기지 (JUNGLE BASE)"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 10)
	vbox.add_child(subtitle)

	var record := Label.new()
	record.text = "최고 점수: %d   |   보유 코인: %d" % [GameState.high_score, GameState.total_coins]
	record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	record.add_theme_font_size_override("font_size", 9)
	record.add_theme_color_override("font_color", Color(0.75, 0.95, 1.0))
	vbox.add_child(record)

	var start_btn := Button.new()
	start_btn.text = "▶  출격하기 (START)"
	start_btn.custom_minimum_size = Vector2(170, 34)
	start_btn.pressed.connect(_on_start_pressed)
	vbox.add_child(start_btn)

	var hint := Label.new()
	hint.text = "이동: 터치패드 / WASD·방향키  |  발사: A / Z·J\n점프: B / Space·X  |  수류탄: C / L  |  무기교체: WPN / Q"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 8)
	vbox.add_child(hint)


func _on_start_pressed() -> void:
	AudioManager.play_sfx("pickup_weapon", 0.0)
	GameState.reset_run()
	get_tree().change_scene_to_file("res://scenes/stage_jungle.tscn")
