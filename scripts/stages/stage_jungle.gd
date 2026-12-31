extends Node2D

const STAGE_WIDTH := 2400.0
const GROUND_Y := 238.0
const BOSS_TRIGGER_X := 1960.0

var _player: Player
var _camera: Camera2D
var _boss: BossHelicopter
var _boss_started: bool = false
var _left_wall: StaticBody2D


func _ready() -> void:
	GameState.reset_run()
	_build_parallax()
	_build_world_geometry()
	_spawn_player()
	_spawn_enemies_and_items()
	_spawn_boss()

	var hud := GameHUD.new()
	add_child(hud)
	AudioManager.play_bgm("bgm_jungle")


func _build_parallax() -> void:
	var pbg := ParallaxBackground.new()
	add_child(pbg)

	var layers := [
		{"tex": "res://assets/backgrounds/jungle_sky.png", "scale": Vector2(0.12, 0.0)},
		{"tex": "res://assets/backgrounds/jungle_mid.png", "scale": Vector2(0.35, 0.0)},
		{"tex": "res://assets/backgrounds/jungle_near.png", "scale": Vector2(0.65, 0.0)},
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


func _build_world_geometry() -> void:
	# Continuous jungle ground floor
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

	# Visual ground tiles
	var ground_tex := load("res://assets/sprites/tiles/ground_jungle.png") as Texture2D
	for i in range(int(STAGE_WIDTH / 32.0) + 2):
		var sp := Sprite2D.new()
		sp.texture = ground_tex
		sp.centered = false
		sp.position = Vector2(i * 32.0, GROUND_Y)
		add_child(sp)

	# Left & right stage boundaries
	_left_wall = _create_wall(-16.0)
	_create_wall(STAGE_WIDTH + 16.0)

	# Metal bridge platforms (elevated paths & cover)
	var platforms := [
		Vector3(280, 184, 96),
		Vector3(560, 168, 128),
		Vector3(880, 182, 96),
		Vector3(1140, 160, 128),
		Vector3(1480, 180, 96),
		Vector3(1720, 166, 128),
		Vector3(2040, 182, 96),
		Vector3(2220, 182, 96),
	]
	for p in platforms:
		_create_platform(p.x, p.y, p.z)

	# Wooden crates along the jungle road
	for cx in [360.0, 740.0, 1020.0, 1360.0, 1640.0]:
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
	_player.global_position = Vector2(64.0, GROUND_Y)
	add_child(_player)

	_camera = Camera2D.new()
	_camera.limit_left = 0
	_camera.limit_right = int(STAGE_WIDTH)
	_camera.limit_top = 0
	_camera.limit_bottom = 270
	_camera.position_smoothing_enabled = true
	_camera.position_smoothing_speed = 7.0
	_player.add_child(_camera)
	_camera.make_current()


func _spawn_enemies_and_items() -> void:
	# Stage 1 Jungle Base enemy waves (Normal, Shooter, Drone)
	var enemy_spawns := [
		[EnemyRobot.RobotKind.NORMAL, Vector2(260, GROUND_Y)],
		[EnemyRobot.RobotKind.NORMAL, Vector2(390, GROUND_Y)],
		[EnemyRobot.RobotKind.DRONE, Vector2(460, 120)],
		[EnemyRobot.RobotKind.SHOOTER, Vector2(560, 162)],
		[EnemyRobot.RobotKind.NORMAL, Vector2(680, GROUND_Y)],
		[EnemyRobot.RobotKind.DRONE, Vector2(820, 110)],
		[EnemyRobot.RobotKind.SHOOTER, Vector2(920, GROUND_Y)],
		[EnemyRobot.RobotKind.NORMAL, Vector2(1060, GROUND_Y)],
		[EnemyRobot.RobotKind.SHOOTER, Vector2(1150, 154)],
		[EnemyRobot.RobotKind.DRONE, Vector2(1260, 115)],
		[EnemyRobot.RobotKind.NORMAL, Vector2(1420, GROUND_Y)],
		[EnemyRobot.RobotKind.SHOOTER, Vector2(1540, GROUND_Y)],
		[EnemyRobot.RobotKind.DRONE, Vector2(1660, 118)],
		[EnemyRobot.RobotKind.SHOOTER, Vector2(1740, 160)],
		[EnemyRobot.RobotKind.NORMAL, Vector2(1820, GROUND_Y)],
	]
	for e in enemy_spawns:
		var robot := EnemyRobot.new()
		robot.kind = e[0]
		robot.global_position = e[1]
		add_child(robot)

	# Weapon crates, Medkits, Shield, Bomb crates, and Coins
	_spawn_item(PickupItem.ItemType.WEAPON_CRATE, Vector2(280, 166), WeaponData.WeaponType.MACHINE_GUN)
	_spawn_item(PickupItem.ItemType.COIN, Vector2(440, GROUND_Y - 14))
	_spawn_item(PickupItem.ItemType.MEDKIT, Vector2(610, 150))
	_spawn_item(PickupItem.ItemType.BOMB_CRATE, Vector2(880, 164))
	_spawn_item(PickupItem.ItemType.WEAPON_CRATE, Vector2(1140, 142), WeaponData.WeaponType.SHOTGUN)
	_spawn_item(PickupItem.ItemType.SHIELD, Vector2(1320, GROUND_Y - 16))
	_spawn_item(PickupItem.ItemType.MEDKIT, Vector2(1480, 162))
	_spawn_item(PickupItem.ItemType.WEAPON_CRATE, Vector2(1720, 148), WeaponData.WeaponType.ROCKET)
	_spawn_item(PickupItem.ItemType.MEDKIT, Vector2(1900, GROUND_Y - 14))
	_spawn_item(PickupItem.ItemType.BOMB_CRATE, Vector2(1940, GROUND_Y - 14))


func _spawn_item(itype: int, pos: Vector2, weapon_grant: int = WeaponData.WeaponType.MACHINE_GUN) -> void:
	var item := PickupItem.new()
	item.item_type = itype
	item.weapon_grant = weapon_grant
	item.global_position = pos
	add_child(item)


func _spawn_boss() -> void:
	_boss = BossHelicopter.new()
	_boss.global_position = Vector2(2280.0, 82.0)
	add_child(_boss)


func _process(_delta: float) -> void:
	if not _boss_started and is_instance_valid(_player) and _player.global_position.x >= BOSS_TRIGGER_X:
		_boss_started = true
		var arena_left := STAGE_WIDTH - 480.0
		_camera.limit_left = int(arena_left)
		_left_wall.position.x = arena_left - 16.0
		if is_instance_valid(_boss):
			_boss.activate(arena_left, STAGE_WIDTH)
