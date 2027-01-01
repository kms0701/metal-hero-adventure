class_name StageBase
extends Node2D

const STAGE_WIDTH := 2400.0
const GROUND_Y := 196.0
const PLAYER_START_X := 240.0
const BOSS_TRIGGER_X := 1960.0

var stage_id: int = 0 # 0 = use GameState.current_stage
var _stage_cfg: Dictionary = {}
var _player: Player
var _camera: Camera2D
var _boss: StageBoss
var _boss_started: bool = false
var _left_wall: StaticBody2D


func _ready() -> void:
	var sid := stage_id if stage_id > 0 else GameState.current_stage
	GameState.current_stage = sid if StageData.is_valid_stage(sid) else 1
	GameState.reset_run()
	_stage_cfg = StageData.get_stage(GameState.current_stage)

	_build_parallax(String(_stage_cfg["theme"]))
	_build_world_geometry(String(_stage_cfg["theme"]))
	_spawn_player()
	_spawn_enemies_and_items()
	_spawn_boss()

	var hud := GameHUD.new()
	add_child(hud)
	AudioManager.play_bgm("bgm_jungle")


func _build_parallax(theme: String) -> void:
	var pbg := ParallaxBackground.new()
	add_child(pbg)

	var layers := [
		{"tex": "res://assets/backgrounds/%s_sky.png" % theme, "scale": Vector2(0.12, 0.0)},
		{"tex": "res://assets/backgrounds/%s_mid.png" % theme, "scale": Vector2(0.35, 0.0)},
		{"tex": "res://assets/backgrounds/%s_near.png" % theme, "scale": Vector2(0.65, 0.0)},
	]
	for cfg in layers:
		var layer := ParallaxLayer.new()
		layer.motion_scale = cfg["scale"]
		layer.motion_mirroring = Vector2(480, 0)
		var sp := Sprite2D.new()
		sp.texture = load(cfg["tex"]) as Texture2D
		sp.centered = false
		layer.add_child(sp)
		pbg.add_child(layer)


func _build_world_geometry(theme: String) -> void:
	var ground := StaticBody2D.new()
	ground.add_to_group("world")
	ground.collision_layer = 1 << 0
	var gshape := CollisionShape2D.new()
	var grect := RectangleShape2D.new()
	grect.size = Vector2(STAGE_WIDTH + 120.0, 48.0)
	gshape.shape = grect
	gshape.position = Vector2(STAGE_WIDTH * 0.5, GROUND_Y + 24.0)
	ground.add_child(gshape)
	add_child(ground)

	var ground_tex := load("res://assets/sprites/tiles/ground_%s.png" % theme) as Texture2D
	for i in range(int(STAGE_WIDTH / 32.0) + 2):
		for row in range(3):
			var sp := Sprite2D.new()
			sp.texture = ground_tex
			sp.centered = false
			sp.position = Vector2(i * 32.0, GROUND_Y + row * 32.0)
			if row > 0:
				sp.modulate = Color(0.72, 0.72, 0.75)
			add_child(sp)

	_left_wall = _create_wall(-16.0)
	_create_wall(STAGE_WIDTH + 16.0)

	for p in _stage_cfg["platforms"]:
		_create_platform(p.x, p.y, p.z)

	for cx in _stage_cfg["crates"]:
		_create_crate(cx, GROUND_Y - 12.0)


func _create_wall(x_pos: float) -> StaticBody2D:
	var wall := StaticBody2D.new()
	wall.add_to_group("world")
	wall.collision_layer = 1 << 0
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(32.0, 320.0)
	col.shape = rect
	wall.position = Vector2(x_pos, 135.0)
	wall.add_child(col)
	add_child(wall)
	return wall


func _create_platform(x: float, y: float, width: float) -> void:
	var body := StaticBody2D.new()
	body.add_to_group("world")
	body.collision_layer = 1 << 0
	body.position = Vector2(x, y)

	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width, 12.0)
	col.shape = rect
	col.one_way_collision = true
	body.add_child(col)

	var tex := load("res://assets/sprites/tiles/platform_metal.png") as Texture2D
	var count := maxi(1, int(width / 32.0))
	for i in range(count):
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.position = Vector2(-width * 0.5 + 16.0 + i * 32.0, 0.0)
		body.add_child(sp)

	add_child(body)


func _create_crate(x: float, y: float) -> void:
	var body := StaticBody2D.new()
	body.add_to_group("world")
	body.collision_layer = 1 << 0
	body.position = Vector2(x, y)

	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(24.0, 24.0)
	col.shape = rect
	body.add_child(col)

	var sp := Sprite2D.new()
	sp.texture = load("res://assets/sprites/tiles/crate.png") as Texture2D
	body.add_child(sp)
	add_child(body)


func _spawn_player() -> void:
	_player = Player.new()
	_player.global_position = Vector2(PLAYER_START_X, GROUND_Y)
	add_child(_player)

	_camera = Camera2D.new()
	_camera.limit_left = 0
	_camera.limit_right = int(STAGE_WIDTH)
	_camera.limit_top = 0
	_camera.limit_bottom = 270
	_camera.position_smoothing_enabled = true
	_camera.position_smoothing_speed = 8.0
	_player.add_child(_camera)
	_camera.make_current()


func _spawn_enemies_and_items() -> void:
	for e in _stage_cfg["enemies"]:
		var robot := EnemyRobot.new()
		robot.kind = e[0]
		robot.global_position = e[1]
		add_child(robot)

	for it in _stage_cfg["items"]:
		var item := PickupItem.new()
		item.item_type = it[0]
		item.global_position = it[1]
		if it[0] == PickupItem.ItemType.WEAPON_CRATE:
			item.weapon_grant = it[2]
		elif it[0] == PickupItem.ItemType.HIDDEN_KEY:
			item.hidden_stage_unlock = it[2]
		elif it[0] == PickupItem.ItemType.COIN and int(it[2]) > 0:
			item.coin_value = int(it[2])
		add_child(item)


func _spawn_boss() -> void:
	_boss = StageBoss.new()
	_boss.boss_kind = int(_stage_cfg["boss_kind"])
	_boss.enable_phase2 = GameState.current_stage >= 6
	_boss.ground_y = GROUND_Y
	_boss.global_position = _stage_cfg["boss_pos"]
	add_child(_boss)


func _process(_delta: float) -> void:
	if not _boss_started and is_instance_valid(_player) and _player.global_position.x >= BOSS_TRIGGER_X:
		_boss_started = true
		var arena_left := STAGE_WIDTH - 480.0
		_camera.limit_left = int(arena_left)
		_left_wall.position.x = arena_left - 16.0
		if is_instance_valid(_boss):
			_boss.activate(arena_left, STAGE_WIDTH)
