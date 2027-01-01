extends Node

var _passed: int = 0
var _failed: int = 0
var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		_failures.append(msg)
		printerr("[FAIL] %s" % msg)


func _assert_eq(actual, expected, msg: String) -> void:
	if actual == expected:
		_passed += 1
	else:
		_failed += 1
		var detail := "%s (expected: %s, got: %s)" % [msg, str(expected), str(actual)]
		_failures.append(detail)
		printerr("[FAIL] %s" % detail)


func _ready() -> void:
	print("=== Running Metal Hero Adventure Unit Tests (Stages 1-10) ===")
	_test_weapon_data()
	_test_game_state()
	_test_audio_assets()
	_test_player_and_invincibility()
	_test_all_8_robot_enemies_and_shield()
	_test_all_5_stage_bosses()
	_test_pickups()
	_test_projectile_and_explosion()
	_test_all_5_stages_load()

	print("=== Test Results: %d passed, %d failed ===" % [_passed, _failed])
	if _failed > 0:
		for f in _failures:
			printerr("  - %s" % f)
		get_tree().quit(1)
	else:
		get_tree().quit(0)


func _test_weapon_data() -> void:
	var expected_types := [
		WeaponData.WeaponType.PISTOL,
		WeaponData.WeaponType.MACHINE_GUN,
		WeaponData.WeaponType.SHOTGUN,
		WeaponData.WeaponType.ROCKET,
		WeaponData.WeaponType.LASER,
		WeaponData.WeaponType.FLAMETHROWER,
	]
	for wtype in expected_types:
		var spec := WeaponData.get_spec(wtype)
		_assert(int(spec["damage"]) > 0, "Weapon %d has positive damage" % wtype)
		_assert(float(spec["fire_rate"]) > 0.0, "Weapon %d has positive fire_rate" % wtype)
		_assert(ResourceLoader.exists(String(spec["sprite"])), "Weapon %d sprite exists" % wtype)
		var sfx_path := "res://assets/audio/%s.wav" % String(spec["sfx"])
		_assert(ResourceLoader.exists(sfx_path), "Weapon %d sfx exists" % wtype)

	var fallback := WeaponData.get_spec(9999)
	_assert_eq(fallback["id"], WeaponData.WeaponType.PISTOL, "Unknown weapon falls back to PISTOL")


func _test_game_state() -> void:
	GameState.current_stage = 1
	GameState.unlocked_stage = 1
	GameState.reset_run()
	_assert_eq(GameState.hp, 100, "Initial HP is 100")
	_assert_eq(GameState.score, 0, "Initial score is 0")
	_assert_eq(GameState.coins, 0, "Initial coins is 0")
	_assert_eq(GameState.grenades, 5, "Initial grenades is 5")
	_assert_eq(GameState.current_weapon, WeaponData.WeaponType.PISTOL, "Initial weapon is PISTOL")
	_assert_eq(GameState.get_current_ammo(), -1, "Pistol has infinite ammo")

	_assert(GameState.damage_player(30), "Player takes 30 damage")
	_assert_eq(GameState.hp, 70, "HP reduced to 70")
	GameState.heal_player(50)
	_assert_eq(GameState.hp, 100, "HP clamps to MAX_HP (100)")

	GameState.activate_shield(5.0)
	_assert(GameState.has_shield(), "Shield active")
	_assert(not GameState.damage_player(20), "Shield blocks damage")
	GameState.shield_time = 0.0

	GameState.pickup_weapon(WeaponData.WeaponType.ROCKET)
	_assert_eq(GameState.current_weapon, WeaponData.WeaponType.ROCKET, "Rocket equipped")
	_assert_eq(GameState.get_current_ammo(), 20, "Rocket ammo is 20")
	GameState.cycle_weapon()
	_assert_eq(GameState.current_weapon, WeaponData.WeaponType.PISTOL, "Cycle to PISTOL")
	GameState.cycle_weapon()
	_assert_eq(GameState.current_weapon, WeaponData.WeaponType.ROCKET, "Cycle back to ROCKET")
	for i in range(20):
		GameState.consume_ammo()
	_assert_eq(GameState.current_weapon, WeaponData.WeaponType.PISTOL, "Empty weapon reverts to PISTOL")

	GameState.add_grenades(3)
	_assert_eq(GameState.grenades, 8, "Grenades +3 -> 8")
	_assert(GameState.consume_grenade(), "Consume grenade succeeds")
	_assert_eq(GameState.grenades, 7, "Grenades -> 7")

	# Stage clear unlocks next stage & awards rewards once
	var sb: int = GameState.score
	var cb: int = GameState.coins
	GameState.trigger_stage_clear()
	GameState.trigger_stage_clear()
	_assert_eq(GameState.score, sb + 500, "Stage clear awards 500 score once")
	_assert_eq(GameState.coins, cb + 100, "Stage clear awards 100 coins once")
	_assert_eq(GameState.unlocked_stage, 2, "Clearing Stage 1 unlocks Stage 2")

	GameState.advance_stage()
	_assert_eq(GameState.current_stage, 2, "advance_stage increments current_stage to 2")

	# Persistence
	GameState.high_score = 2345
	GameState.total_coins = 890
	GameState.unlocked_stage = 4
	GameState.save_progress()
	GameState.high_score = 0
	GameState.total_coins = 0
	GameState.unlocked_stage = 1
	GameState.load_save_data()
	_assert_eq(GameState.high_score, 2345, "High score persisted")
	_assert_eq(GameState.total_coins, 890, "Total coins persisted")
	_assert_eq(GameState.unlocked_stage, 4, "Unlocked stage persisted")


func _test_audio_assets() -> void:
	var required_sfx := [
		"shoot_pistol", "shoot_mg", "shoot_shotgun", "shoot_rocket",
		"shoot_laser", "shoot_flame", "jump", "explosion", "hit_enemy",
		"player_hurt", "pickup_item", "pickup_weapon", "pickup_coin",
		"boss_warning", "stage_clear", "game_over", "bgm_jungle", "bgm_boss",
	]
	for s in required_sfx:
		_assert(ResourceLoader.exists("res://assets/audio/%s.wav" % s), "Audio exists: %s" % s)


func _test_player_and_invincibility() -> void:
	GameState.reset_run()
	var container := Node2D.new()
	add_child(container)

	var p := Player.new()
	container.add_child(p)
	_assert(p.is_in_group("player"), "Player in 'player' group")

	p.take_damage(15)
	_assert_eq(GameState.hp, 85, "Player first hit deals 15 damage")
	_assert(p.invincible_timer > 0.0, "Invincibility timer set")

	p.take_damage(15)
	_assert_eq(GameState.hp, 85, "Second hit blocked during invincibility")

	container.free()


func _test_all_8_robot_enemies_and_shield() -> void:
	GameState.reset_run()
	var container := Node2D.new()
	add_child(container)

	var specs := [
		[EnemyRobot.RobotKind.NORMAL, 30],
		[EnemyRobot.RobotKind.SHOOTER, 40],
		[EnemyRobot.RobotKind.DRONE, 25],
		[EnemyRobot.RobotKind.JUMPER, 35],
		[EnemyRobot.RobotKind.SHIELD, 80],
		[EnemyRobot.RobotKind.HEAVY, 150],
		[EnemyRobot.RobotKind.LASER, 50],
		[EnemyRobot.RobotKind.ELITE, 90],
	]
	for spec in specs:
		var r := EnemyRobot.new()
		r.kind = spec[0]
		container.add_child(r)
		_assert_eq(r.hp, spec[1], "Robot kind %d starts with %d HP" % [spec[0], spec[1]])
		var score_before: int = GameState.score
		r.take_damage(spec[1])
		_assert_eq(GameState.score, score_before + 10, "Defeating robot kind %d awards 10 score" % spec[0])

	# Test Shield Robot frontal defense vs piercing/rear hit
	var sh := EnemyRobot.new()
	sh.kind = EnemyRobot.RobotKind.SHIELD
	sh.global_position = Vector2(200, 200)
	sh.facing_dir = -1.0 # facing left
	container.add_child(sh)

	sh.take_damage_from(20, 150.0, false) # frontal standard shot -> blocked
	_assert_eq(sh.hp, 80, "Shield Robot blocks frontal standard bullet")
	sh.take_damage_from(20, 150.0, true) # frontal piercing laser -> penetrates!
	_assert_eq(sh.hp, 60, "Piercing laser penetrates Shield Robot")
	sh.take_damage_from(20, 250.0, false) # shot from behind -> deals full damage!
	_assert_eq(sh.hp, 40, "Rear shot damages Shield Robot")

	container.free()


func _test_all_5_stage_bosses() -> void:
	var boss_specs := [
		[StageBoss.BossKind.HELICOPTER, 450, "전투 헬리콥터"],
		[StageBoss.BossKind.HEAVY_TANK, 550, "대형 전차"],
		[StageBoss.BossKind.GIANT_ROBOT, 650, "거대 전투 로봇"],
		[StageBoss.BossKind.ICE_FIGHTER, 700, "얼음 전투기"],
		[StageBoss.BossKind.MECHA_DRAGON, 850, "거대 기계 드래곤"],
		[StageBoss.BossKind.MAGMA_TANK, 950, "용암 거대 전차"],
		[StageBoss.BossKind.MECHA_KRAKEN, 1050, "기계 크라켄"],
		[StageBoss.BossKind.SKY_DREADNOUGHT, 1150, "공중 요새 전함"],
		[StageBoss.BossKind.CYBER_TITAN, 1250, "사이버 타이탄"],
		[StageBoss.BossKind.OMEGA_EMPEROR, 1500, "오메가 황제 로봇"],
	]
	_assert_eq(StageData.TOTAL_STAGES, 10, "TOTAL_STAGES is 10")
	for spec in boss_specs:
		GameState.reset_run()
		var container := Node2D.new()
		add_child(container)

		var boss := StageBoss.new()
		boss.boss_kind = spec[0]
		container.add_child(boss)

		_assert_eq(boss.hp, spec[1], "Boss %d starts with %d HP" % [spec[0], spec[1]])
		_assert_eq(boss.boss_name, spec[2], "Boss %d name matches '%s'" % [spec[0], spec[2]])

		boss.take_damage(50)
		_assert_eq(boss.hp, spec[1], "Inactive boss ignores damage")

		boss.activate(0.0, 480.0)
		_assert(boss.active, "Boss activates")
		_assert(not boss.enraged, "Boss not enraged above 50% HP")

		var half_plus: int = int(spec[1] / 2) + 10
		boss.take_damage(half_plus)
		_assert(boss.enraged, "Boss enters enraged Phase 2 at <=50% HP")

		boss.take_damage(spec[1])
		_assert(GameState.is_stage_clear, "Defeating boss %s triggers stage clear" % spec[2])

		container.free()


func _test_pickups() -> void:
	GameState.reset_run()
	GameState.damage_player(50)
	var container := Node2D.new()
	add_child(container)

	var player := Player.new()
	container.add_child(player)

	var med := PickupItem.new()
	med.item_type = PickupItem.ItemType.MEDKIT
	container.add_child(med)
	med._on_body_entered(player)
	_assert_eq(GameState.hp, 80, "Medkit heals +30 HP")

	var wpn := PickupItem.new()
	wpn.item_type = PickupItem.ItemType.WEAPON_CRATE
	wpn.weapon_grant = WeaponData.WeaponType.MACHINE_GUN
	container.add_child(wpn)
	wpn._on_body_entered(player)
	_assert_eq(GameState.current_weapon, WeaponData.WeaponType.MACHINE_GUN, "Weapon crate grants Machine Gun")

	var bomb := PickupItem.new()
	bomb.item_type = PickupItem.ItemType.BOMB_CRATE
	container.add_child(bomb)
	bomb._on_body_entered(player)
	_assert_eq(GameState.grenades, 8, "Bomb crate grants +3 grenades")

	var sh := PickupItem.new()
	sh.item_type = PickupItem.ItemType.SHIELD
	container.add_child(sh)
	sh._on_body_entered(player)
	_assert(GameState.has_shield(), "Shield item activates shield")

	var coin := PickupItem.new()
	coin.item_type = PickupItem.ItemType.COIN
	coin.coin_value = 15
	container.add_child(coin)
	coin._on_body_entered(player)
	_assert_eq(GameState.coins, 15, "Coin item adds coins")

	container.free()


func _test_projectile_and_explosion() -> void:
	GameState.reset_run()
	var container := Node2D.new()
	add_child(container)

	var r := EnemyRobot.new()
	r.kind = EnemyRobot.RobotKind.SHOOTER
	r.global_position = Vector2(100, 100)
	container.add_child(r)

	var bullet := Projectile.new()
	bullet.is_player_bullet = true
	bullet.damage = 12
	container.add_child(bullet)
	bullet._handle_hit(r)
	_assert_eq(r.hp, 28, "Player projectile deals 12 damage")

	Explosion.spawn(container, Vector2(110, 100), 1.0, 20, 40.0)
	_assert_eq(r.hp, 8, "Explosion AoE deals 20 damage")

	container.free()


func _test_all_5_stages_load() -> void:
	var packed := load("res://scenes/stage_play.tscn") as PackedScene
	_assert(packed != null, "stage_play.tscn loads as PackedScene")

	for sid in range(1, StageData.TOTAL_STAGES + 1):
		GameState.current_stage = sid
		var stage := packed.instantiate()
		add_child(stage)

		var players := get_tree().get_nodes_in_group("player")
		var enemies := get_tree().get_nodes_in_group("enemies")
		var bosses := get_tree().get_nodes_in_group("boss")
		var pickups := get_tree().get_nodes_in_group("pickups")

		_assert_eq(players.size(), 1, "Stage %d spawns 1 player" % sid)
		_assert(enemies.size() >= 10, "Stage %d spawns >= 10 enemies + boss" % sid)
		_assert_eq(bosses.size(), 1, "Stage %d spawns 1 boss" % sid)
		_assert(pickups.size() >= 8, "Stage %d spawns >= 8 item pickups" % sid)

		stage.free()
