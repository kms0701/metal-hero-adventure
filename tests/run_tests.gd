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
	print("=== Running Metal Hero Adventure Unit Tests (20 Stages + 3 Hidden Missions) ===")
	_test_weapon_data()
	_test_game_state_and_hidden_unlocks()
	_test_audio_assets()
	_test_player_and_invincibility()
	_test_all_8_robot_enemies_and_shield()
	_test_all_23_bosses()
	_test_pickups_and_hidden_key()
	_test_projectile_and_explosion()
	_test_all_23_stages_load()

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

	# Weapon balance verification: specials 80~105 DPS, total damage 850~1300
	for wtype in expected_types:
		if wtype == WeaponData.WeaponType.PISTOL:
			_assert_eq(WeaponData.get_total_damage(wtype), -1, "Pistol has infinite total damage")
			continue
		var dps := WeaponData.get_dps(wtype)
		var tot := WeaponData.get_total_damage(wtype)
		_assert(dps >= 80.0 and dps <= 105.0, "Weapon %d balanced DPS (got %.1f)" % [wtype, dps])
		_assert(tot >= 850 and tot <= 1300, "Weapon %d balanced total damage (got %d)" % [wtype, tot])


func _test_game_state_and_hidden_unlocks() -> void:
	GameState.current_stage = 1
	GameState.unlocked_stage = 1
	GameState.hidden_unlocked.clear()
	GameState.total_coins = 0
	GameState.high_score = 0
	GameState.reset_run()

	_assert_eq(StageData.TOTAL_STAGES, 20, "TOTAL_STAGES is 20")
	_assert_eq(StageData.HIDDEN_STAGE_IDS.size(), 3, "3 Hidden Missions defined")
	_assert_eq(GameState.hp, 100, "Initial HP is 100")

	_assert(GameState.damage_player(30), "Player takes 30 damage")
	_assert_eq(GameState.hp, 70, "HP reduced to 70")
	GameState.heal_player(50)
	_assert_eq(GameState.hp, 100, "HP clamps to MAX_HP")

	GameState.activate_shield(5.0)
	_assert(GameState.has_shield(), "Shield active")
	_assert(not GameState.damage_player(20), "Shield blocks damage")
	GameState.shield_time = 0.0

	GameState.pickup_weapon(WeaponData.WeaponType.ROCKET)
	_assert_eq(GameState.current_weapon, WeaponData.WeaponType.ROCKET, "Rocket equipped")
	for i in range(24):
		GameState.consume_ammo()
	_assert_eq(GameState.current_weapon, WeaponData.WeaponType.PISTOL, "Empty weapon reverts to PISTOL")

	# Auto-unlock Hidden 101 at 200 total coins
	_assert(not GameState.is_hidden_unlocked(101), "Hidden 101 initially locked")
	GameState.add_coins(200)
	_assert(GameState.is_hidden_unlocked(101), "Hidden 101 unlocks at 200 coins")

	# Auto-unlock Hidden 102 on Stage 10 clear
	GameState.current_stage = 10
	GameState.reset_run()
	GameState.trigger_stage_clear()
	_assert(GameState.is_hidden_unlocked(102), "Hidden 102 unlocks on Stage 10 clear")

	# Auto-unlock Hidden 103 on Stage 20 clear
	GameState.current_stage = 20
	GameState.reset_run()
	GameState.trigger_stage_clear()
	_assert(GameState.is_hidden_unlocked(103), "Hidden 103 unlocks on Stage 20 clear")

	# Hidden Mission bonus rewards + Score-to-Coin conversion (scales with difficulty reward multiplier)
	GameState.difficulty_tier = GameState.DifficultyTier.NORMAL
	GameState.current_stage = 103
	GameState.reset_run()
	GameState.trigger_stage_clear()
	_assert(GameState.score >= 3000, "Hidden 103 clear awards >= 3000 scaled score")
	_assert_eq(GameState.last_clear_score_bonus_coins, int(GameState.score / 10), "Score converts to score/10 bonus coins")
	_assert_eq(GameState.coins, GameState.last_clear_coin_reward + GameState.last_clear_score_bonus_coins, "Coins = base clear + score bonus")
	_assert_eq(GameState.last_clear_stars, 3, "High score earns 3 stars")
	_assert_eq(GameState.get_stage_stars(500), 1, "500 score earns 1 star")
	_assert_eq(GameState.get_stage_stars(700), 2, "700 score earns 2 stars")
	_assert(GameState.get_hero_rank() in ["에이스 히어로", "전설의 메탈 히어로"], "High score earns top hero rank")

	# Progressive Difficulty Level Scaling tests (Stage 1 -> 10 -> 20 & EASY < NORMAL < HARD)
	GameState.difficulty_tier = GameState.DifficultyTier.EASY
	var m_easy := GameState.get_difficulty_multipliers(1)
	GameState.difficulty_tier = GameState.DifficultyTier.NORMAL
	var m_s1 := GameState.get_difficulty_multipliers(1)
	var m_s10 := GameState.get_difficulty_multipliers(10)
	var m_s20 := GameState.get_difficulty_multipliers(20)
	GameState.difficulty_tier = GameState.DifficultyTier.HARD
	var m_hard := GameState.get_difficulty_multipliers(10)
	_assert(m_s1["level"] < m_s10["level"] and m_s10["level"] < m_s20["level"], "Difficulty level rises with stage (1 < 10 < 20)")
	_assert(m_s1["enemy_hp"] < m_s10["enemy_hp"] and m_s10["enemy_hp"] < m_s20["enemy_hp"], "Enemy HP multiplier scales up with stage")
	_assert(m_s1["boss_hp"] < m_s20["boss_hp"], "Boss HP multiplier scales up with stage")
	_assert(m_s1["fire_rate"] > m_s20["fire_rate"], "Enemy fire interval shortens at higher stages")
	_assert(m_easy["enemy_hp"] < m_s1["enemy_hp"], "EASY has lower enemy HP than NORMAL")
	_assert(m_s10["enemy_hp"] < m_hard["enemy_hp"], "HARD has higher enemy HP than NORMAL")
	_assert(m_easy["reward"] < m_s1["reward"] and m_s10["reward"] < m_hard["reward"], "Higher difficulty yields higher reward multiplier")

	# Save & load persistence including hidden_unlocked & difficulty_tier
	GameState.high_score = 9876
	GameState.total_coins = 1234
	GameState.unlocked_stage = 15
	GameState.difficulty_tier = GameState.DifficultyTier.HARD
	GameState.save_progress()
	GameState.high_score = 0
	GameState.total_coins = 0
	GameState.unlocked_stage = 1
	GameState.difficulty_tier = GameState.DifficultyTier.EASY
	GameState.hidden_unlocked.clear()
	GameState.load_save_data()
	_assert_eq(GameState.high_score, 9876, "High score persisted")
	_assert_eq(GameState.total_coins, 1234, "Total coins persisted")
	_assert_eq(GameState.unlocked_stage, 15, "Unlocked stage persisted")
	_assert_eq(GameState.difficulty_tier, GameState.DifficultyTier.HARD, "Difficulty tier persisted")
	_assert_eq(GameState.hidden_unlocked.size(), 3, "All 3 hidden_unlocked persisted")
	GameState.difficulty_tier = GameState.DifficultyTier.NORMAL
	GameState.current_stage = 1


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
	p.take_damage(15)
	_assert_eq(GameState.hp, 85, "Second hit blocked during invincibility")

	# Guard 1: Tapping during hurt invincibility is blocked
	_assert_eq(p.trigger_tap_reaction(), "", "Tap reaction blocked during hurt invincibility")
	p.invincible_timer = 0.0

	# Guard 2: Anti-spam minimum interval blocks instant double-tap
	var coins_before: int = GameState.coins
	var line1 := p.trigger_tap_reaction()
	_assert(line1.length() > 0, "1st tap displays speech line")
	_assert_eq(p.tap_streak, 1, "tap_streak is 1")
	_assert_eq(p.trigger_tap_reaction(), "", "Instant spam tap blocked by minimum interval")

	# Complete 2..5 tap combo (simulating spaced taps via ignore_interval=true)
	p.trigger_tap_reaction(true)
	_assert_eq(p.tap_streak, 2, "tap_streak is 2")
	p.trigger_tap_reaction(true)
	_assert_eq(p.tap_streak, 3, "tap_streak is 3")
	_assert(p._spin_timer > 0.0, "3rd tap triggers 360 backflip spin action")
	p.trigger_tap_reaction(true)
	_assert(p._rainbow_timer > 0.0, "4th tap triggers rainbow hero power pose")
	p.trigger_tap_reaction(true)
	_assert_eq(GameState.coins, coins_before + 1, "5th tap awards +1 bonus coin")
	_assert_eq(p.tap_streak, 0, "5th tap resets tap_streak to 0")

	# Guard 3: Post-finisher fatigue cooldown shows rest line & blocks streak
	_assert(p._tap_cooldown_timer > 0.0, "Fatigue cooldown set after 5-tap finisher")
	_assert_eq(p.trigger_tap_reaction(true), Player.TAP_FATIGUE_LINE, "Tap during fatigue shows rest line")
	_assert_eq(p.tap_streak, 0, "Tap during fatigue does not increment streak")

	# Double Jump tests: 1st ground jump -> 2nd air jump -> 3rd blocked
	p._spin_timer = 0.0
	_assert(p.try_jump(true), "1st jump on ground succeeds")
	_assert_eq(p.jumps_remaining, 1, "1 jump remaining after ground jump")
	_assert(p.try_jump(false), "2nd jump (Double Jump) in mid-air succeeds")
	_assert_eq(p.jumps_remaining, 0, "0 jumps remaining after double jump")
	_assert(p._spin_timer > 0.0, "Double jump triggers spin animation")
	_assert(not p.try_jump(false), "3rd mid-air jump is blocked")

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

	var sh := EnemyRobot.new()
	sh.kind = EnemyRobot.RobotKind.SHIELD
	sh.global_position = Vector2(200, 200)
	sh.facing_dir = -1.0
	container.add_child(sh)
	sh.take_damage_from(20, 150.0, false)
	_assert_eq(sh.hp, 80, "Shield Robot blocks frontal standard bullet")
	sh.take_damage_from(20, 150.0, true)
	_assert_eq(sh.hp, 60, "Piercing laser penetrates Shield Robot")
	sh.take_damage_from(20, 250.0, false)
	_assert_eq(sh.hp, 40, "Rear shot damages Shield Robot")

	container.free()


func _test_all_23_bosses() -> void:
	_assert_eq(StageBoss.BOSS_CONFIGS.size(), 23, "23 bosses configured (20 main + 3 hidden)")
	for kind in StageBoss.BOSS_CONFIGS.keys():
		var cfg: Dictionary = StageBoss.BOSS_CONFIGS[kind]
		GameState.current_stage = 1
		GameState.reset_run()
		var container := Node2D.new()
		add_child(container)

		var boss := StageBoss.new()
		boss.boss_kind = kind
		container.add_child(boss)

		var expected_hp: int = int(cfg["hp"])
		_assert_eq(boss.hp, expected_hp, "Boss %s starts with %d HP" % [cfg["name"], expected_hp])
		boss.take_damage(50)
		_assert_eq(boss.hp, expected_hp, "Inactive boss %s ignores damage" % cfg["name"])

		boss.activate(0.0, 480.0)
		boss.take_damage(int(expected_hp / 2) + 10)
		_assert(boss.enraged, "Boss %s enters enraged Phase 2" % cfg["name"])
		boss.take_damage(expected_hp)
		_assert(GameState.is_stage_clear, "Defeating boss %s triggers stage clear" % cfg["name"])

		container.free()


func _test_pickups_and_hidden_key() -> void:
	GameState.hidden_unlocked.clear()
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

	var key := PickupItem.new()
	key.item_type = PickupItem.ItemType.HIDDEN_KEY
	key.hidden_stage_unlock = 102
	container.add_child(key)
	key._on_body_entered(player)
	_assert(GameState.is_hidden_unlocked(102), "HIDDEN_KEY pickup unlocks Hidden Mission 102")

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


func _test_all_23_stages_load() -> void:
	var packed := load("res://scenes/stage_play.tscn") as PackedScene
	_assert(packed != null, "stage_play.tscn loads as PackedScene")

	var all_ids: Array[int] = []
	for sid in range(1, StageData.TOTAL_STAGES + 1):
		all_ids.append(sid)
	for hid in StageData.HIDDEN_STAGE_IDS:
		all_ids.append(hid)

	for sid in all_ids:
		GameState.current_stage = sid
		var stage := packed.instantiate()
		add_child(stage)

		var players := get_tree().get_nodes_in_group("player")
		var enemies := get_tree().get_nodes_in_group("enemies")
		var bosses := get_tree().get_nodes_in_group("boss")
		var pickups := get_tree().get_nodes_in_group("pickups")

		_assert_eq(players.size(), 1, "Stage %d spawns 1 player" % sid)
		_assert_eq(players[0].global_position, Vector2(StageBase.PLAYER_START_X, StageBase.GROUND_Y), "Stage %d spawns player centered at (240, 196)" % sid)
		_assert(enemies.size() >= 10, "Stage %d spawns >= 10 enemies + boss" % sid)
		_assert_eq(bosses.size(), 1, "Stage %d spawns 1 boss" % sid)
		_assert(pickups.size() >= 8, "Stage %d spawns >= 8 item pickups" % sid)

		stage.free()

	# VirtualJoystick directional, multi-touch Touch Index isolation & focus-out tests
	var joy := VirtualJoystick.new()
	joy.size = Vector2(200, 180)
	add_child(joy)
	joy.set_stick_vector(Vector2(0.08, 0.0))
	_assert_eq(joy.output, Vector2.ZERO, "Joystick 12% deadzone ignores small drift")
	joy.set_stick_vector(Vector2(0.8, 0.0))
	_assert(Input.is_action_pressed("move_right"), "Joystick right presses move_right")

	# Simulate Finger 0 capturing joystick, Finger 1 tapping elsewhere -> Finger 0 stays active!
	joy.force_release()
	var t0 := InputEventScreenTouch.new()
	t0.index = 0; t0.pressed = true; t0.position = Vector2(40, 120)
	joy._gui_input(t0)
	_assert_eq(joy._touch_index, 0, "Finger 0 captures joystick Touch Index")
	var t1 := InputEventScreenTouch.new()
	t1.index = 1; t1.pressed = true; t1.position = Vector2(80, 120)
	joy._gui_input(t1)
	_assert_eq(joy._touch_index, 0, "Finger 1 cannot hijack Finger 0 joystick")

	# Simulate Finger 0 dragging & releasing globally (even outside joystick bounds)
	joy.set_stick_vector(Vector2(-0.8, -0.7))
	_assert(Input.is_action_pressed("move_left"), "Joystick left presses move_left")
	_assert(Input.is_action_pressed("aim_up"), "Joystick up presses aim_up")
	var t1_up := InputEventScreenTouch.new()
	t1_up.index = 1; t1_up.pressed = false
	joy._input(t1_up)
	_assert_eq(joy._touch_index, 0, "Finger 1 release does not reset Finger 0 joystick")
	var t0_up := InputEventScreenTouch.new()
	t0_up.index = 0; t0_up.pressed = false
	joy._input(t0_up)
	_assert_eq(joy._touch_index, -1, "Finger 0 global release clears joystick Touch Index")
	_assert_eq(GameState.joystick_vector, Vector2.ZERO, "Joystick vector resets to ZERO on release")
	_assert(not Input.is_action_pressed("move_left"), "Joystick release clears move_left")
	_assert(not Input.is_action_pressed("aim_up"), "Joystick release clears aim_up")

	# Focus-out resets stuck input
	joy.set_stick_vector(Vector2(0.9, 0.0))
	joy._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	_assert_eq(GameState.joystick_vector, Vector2.ZERO, "Focus-out resets joystick vector to ZERO")
	joy.free()

	# Pause & Exit Confirmation modal test (joystick + BOMB held -> pause -> neutral -> resume)
	var hud := GameHUD.new()
	add_child(hud)
	hud._joystick.set_stick_vector(Vector2(0.85, 0.0))
	hud._bomb_btn._set_pressed(true)
	_assert(Input.is_action_pressed("grenade"), "BOMB pressed before pause")
	hud._on_exit_requested()
	_assert(get_tree().paused, "Exit confirm pauses SceneTree")
	_assert(hud._exit_confirm_panel.visible, "Exit confirm modal is visible")
	_assert_eq(hud._exit_confirm_panel.process_mode, Node.PROCESS_MODE_ALWAYS, "Exit confirm modal stays interactive while paused")
	_assert_eq(GameState.joystick_vector, Vector2.ZERO, "Pause resets joystick to neutral")
	_assert(not Input.is_action_pressed("grenade"), "Pause releases held BOMB input")
	# Touching joystick while paused must be ignored
	var tp := InputEventScreenTouch.new()
	tp.index = 2; tp.pressed = true; tp.position = Vector2(30, 100)
	hud._joystick._gui_input(tp)
	_assert_eq(hud._joystick._touch_index, -1, "Joystick ignores new touch while paused")
	hud._on_exit_cancelled()
	_assert(not get_tree().paused, "Cancel exit resumes SceneTree")
	_assert_eq(GameState.joystick_vector, Vector2.ZERO, "Joystick remains neutral on resume")
	_assert(not Input.is_action_pressed("grenade"), "BOMB does not auto-fire on resume")

	# Boundary Test 6: After closing modal, stale finger drag WITHOUT new pressed=true stays neutral
	var stale_drag := InputEventScreenDrag.new()
	stale_drag.index = 0; stale_drag.position = Vector2(90, 120)
	hud._joystick._input(stale_drag)
	_assert_eq(GameState.joystick_vector, Vector2.ZERO, "Stale drag after resume stays neutral until fresh touch")

	# Boundary Test 7: Dynamic deadzone 8% -> 20% updates joystick response immediately
	GameState.joystick_deadzone = 0.08
	hud._joystick.set_stick_vector(Vector2(0.14, 0.0))
	_assert(hud._joystick.output.length() > 0.0, "0.14 stick vector active at 8% deadzone")
	GameState.joystick_deadzone = 0.20
	hud._joystick.set_stick_vector(Vector2(0.14, 0.0))
	_assert_eq(hud._joystick.output, Vector2.ZERO, "0.14 stick vector neutral at 20% deadzone")
	GameState.joystick_deadzone = 0.12
	hud._joystick.force_release()

	# Boundary Test 8: Screen rotation/resize recalculates Safe Area cleanly
	hud._notification(NOTIFICATION_WM_SIZE_CHANGED)
	hud._apply_safe_area()
	_assert(hud._root.offset_left >= GameHUD.MIN_SAFE_MARGIN_X, "Safe Area left inset maintained on resize")
	hud.free()

	# Boundary Tests 1-4: Exact Coyote Time (0.09s vs 0.11s), Coyote->Double, and Pre-Landing Jump Buffer
	var lp := Player.new()
	add_child(lp)
	# Test 1: Walk off ledge, 0.09s later (< 0.10s) -> Coyote Jump succeeds + 1 air jump left
	lp.update_jump_state(0.016, true)
	lp.update_jump_state(0.09, false)
	_assert_eq(lp.jump_state, Player.JumpState.COYOTE, "0.09s after ledge fall stays in COYOTE state")
	_assert(lp.try_jump(), "0.09s Coyote Jump succeeds")
	_assert_eq(lp.jump_state, Player.JumpState.AIRBORNE, "After Coyote Jump state is AIRBORNE")
	_assert_eq(lp.jumps_remaining, 1, "1 air jump remaining after Coyote Jump")
	# Test 3: Immediate Double Jump after Coyote Jump succeeds, 3rd blocked
	_assert(lp.try_jump(), "Double Jump after Coyote Jump succeeds")
	_assert_eq(lp.jump_state, Player.JumpState.DOUBLE_JUMP_USED, "State becomes DOUBLE_JUMP_USED")
	_assert(not lp.try_jump(), "3rd jump blocked in DOUBLE_JUMP_USED")

	# Test 2: Walk off ledge, 0.11s later (> 0.10s) -> Coyote expired, only 1 mid-air jump allowed
	lp.update_jump_state(0.016, true)
	lp.update_jump_state(0.11, false)
	_assert_eq(lp.jump_state, Player.JumpState.AIRBORNE, "0.11s after ledge fall transitions to AIRBORNE")
	_assert_eq(lp.jumps_remaining, 1, "Expired coyote clamps jumps_remaining to 1")
	_assert(lp.try_jump(), "Single mid-air jump after expired coyote succeeds")
	_assert(not lp.try_jump(), "Second mid-air jump after expired coyote is blocked")

	# Test 4: Pre-landing jump buffer (pressed 0.08s before landing while DOUBLE_JUMP_USED -> fires on landing!)
	lp.queue_jump_buffer()
	_assert(not lp.consume_buffered_jump(), "Buffered jump does not fire mid-air when DOUBLE_JUMP_USED")
	lp._jump_buffer_timer -= 0.08
	lp.update_jump_state(0.016, true) # Landing frame!
	_assert_eq(lp.jump_state, Player.JumpState.GROUNDED, "Landing restores GROUNDED state first")
	_assert(lp.consume_buffered_jump(), "Buffered jump fires automatically on landing frame")
	_assert_eq(lp.jumps_remaining, 1, "Landing buffered jump leaves 1 double jump available")
	lp.free()
