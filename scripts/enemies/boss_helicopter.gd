class_name BossHelicopter
extends CharacterBody2D

const MAX_HP := 450

var hp: int = MAX_HP
var active: bool = false
var enraged: bool = false
var arena_left: float = 0.0
var arena_right: float = 400.0

var _sprite: Sprite2D
var _frames_normal: Array[Texture2D] = []
var _frames_enraged: Array[Texture2D] = []
var _anim_timer: float = 0.0
var _frame_idx: int = 0
var _flash_timer: float = 0.0
var _hover_time: float = 0.0
var _patrol_dir: float = -1.0
var _gatling_timer: float = 1.6
var _missile_timer: float = 3.2
var _drone_timer: float = 6.5
var _defeated: bool = false


func _ready() -> void:
	add_to_group("enemies")
	add_to_group("boss")
	collision_layer = 1 << 2
	collision_mask = 0

	_frames_normal = [
		load("res://assets/sprites/enemies/boss_heli_0.png"),
		load("res://assets/sprites/enemies/boss_heli_1.png"),
	]
	_frames_enraged = [
		load("res://assets/sprites/enemies/boss_heli_enraged_0.png"),
		load("res://assets/sprites/enemies/boss_heli_enraged_1.png"),
	]

	_sprite = Sprite2D.new()
	_sprite.texture = _frames_normal[0]
	add_child(_sprite)

	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(76, 38)
	col.shape = rect
	add_child(col)


func activate(left_x: float, right_x: float) -> void:
	if active:
		return
	active = true
	arena_left = left_x + 70.0
	arena_right = right_x - 60.0
	AudioManager.play_sfx("boss_warning", 0.0)
	AudioManager.play_bgm("bgm_boss")
	GameState.emit_signal("boss_hp_changed", hp, MAX_HP, true)


func _physics_process(delta: float) -> void:
	if not active or _defeated or GameState.is_game_over:
		return

	_anim_timer += delta
	if _anim_timer >= 0.07:
		_anim_timer = 0.0
		_frame_idx = (_frame_idx + 1) % 2
		_sprite.texture = _frames_enraged[_frame_idx] if enraged else _frames_normal[_frame_idx]

	if _flash_timer > 0.0:
		_flash_timer = maxf(0.0, _flash_timer - delta)
		_sprite.modulate = Color(1.0, 0.45, 0.45) if _flash_timer > 0.0 else Color.WHITE

	# Horizontal sweep + vertical bob
	_hover_time += delta * (3.4 if enraged else 2.2)
	var speed := 82.0 if enraged else 52.0
	global_position.x += _patrol_dir * speed * delta
	if global_position.x <= arena_left:
		_patrol_dir = 1.0
	elif global_position.x >= arena_right:
		_patrol_dir = -1.0
	global_position.y = 78.0 + sin(_hover_time) * 18.0

	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return

	# Attack 1: Gatling burst aimed at player
	_gatling_timer -= delta
	if _gatling_timer <= 0.0:
		_gatling_timer = 1.25 if enraged else 1.85
		var base_dir := (player.global_position + Vector2(0, -14) - (global_position + Vector2(-28, 16))).normalized()
		if enraged:
			for deg in [-16.0, 0.0, 16.0]:
				_spawn_boss_shot(base_dir.rotated(deg_to_rad(deg)), 185.0, 14, false)
		else:
			for deg in [-8.0, 8.0]:
				_spawn_boss_shot(base_dir.rotated(deg_to_rad(deg)), 165.0, 12, false)

	# Attack 2: Homing/angled missile salvo
	_missile_timer -= delta
	if _missile_timer <= 0.0:
		_missile_timer = 2.6 if enraged else 3.8
		var count := 3 if enraged else 2
		for i in range(count):
			var target_x := player.global_position.x + float(i - 1) * 40.0
			var dir := (Vector2(target_x, 224.0) - (global_position + Vector2(0, 18))).normalized()
			_spawn_boss_shot(dir, 145.0, 18, true)

	# Attack 3 (Enraged Phase 2): Summon support drone
	if enraged:
		_drone_timer -= delta
		if _drone_timer <= 0.0:
			_drone_timer = 7.5
			var existing := get_tree().get_nodes_in_group("enemies").size()
			if existing < 4:
				var drone := EnemyRobot.new()
				drone.kind = EnemyRobot.RobotKind.DRONE
				drone.global_position = global_position + Vector2(-10, 24)
				get_tree().current_scene.add_child(drone)


func _spawn_boss_shot(dir: Vector2, speed: float, dmg: int, is_missile: bool) -> void:
	var p := Projectile.new()
	p.is_player_bullet = false
	p.damage = dmg
	p.velocity = dir * speed
	p.explosive = is_missile
	p.lifetime = 3.0
	p.sprite_path = "res://assets/sprites/projectiles/rocket.png" if is_missile else "res://assets/sprites/projectiles/bullet_enemy.png"
	p.global_position = global_position + Vector2(-18, 16)
	get_tree().current_scene.add_child(p)


func take_damage(amount: int) -> void:
	if not active or _defeated:
		return
	hp = maxi(0, hp - amount)
	_flash_timer = 0.07
	AudioManager.play_sfx("hit_enemy", 0.08)
	GameState.emit_signal("boss_hp_changed", hp, MAX_HP, true)

	if not enraged and hp <= MAX_HP / 2:
		enraged = true
		Explosion.spawn(get_tree().current_scene, global_position + Vector2(12, 8), 1.3, 0, 0.0)
		AudioManager.play_sfx("boss_warning", 0.0)

	if hp <= 0:
		_on_defeated()


func _on_defeated() -> void:
	_defeated = true
	GameState.emit_signal("boss_hp_changed", 0, MAX_HP, false)
	for i in range(5):
		var offset := Vector2(randf_range(-38, 38), randf_range(-20, 20))
		Explosion.spawn(get_tree().current_scene, global_position + offset, 1.5, 0, 0.0)
	AudioManager.stop_bgm()
	AudioManager.play_sfx("stage_clear", 0.0)
	GameState.trigger_stage_clear()
	queue_free()
