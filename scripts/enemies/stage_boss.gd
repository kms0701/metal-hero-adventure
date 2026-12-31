class_name StageBoss
extends CharacterBody2D

enum BossKind {
	HELICOPTER,   # Stage 1: 전투 헬리콥터 (450 HP)
	HEAVY_TANK,   # Stage 2: 대형 전차 (550 HP)
	GIANT_ROBOT,  # Stage 3: 거대 전투 로봇 (650 HP)
	ICE_FIGHTER,  # Stage 4: 얼음 전투기 (700 HP)
	MECHA_DRAGON, # Stage 5: 거대 기계 드래곤 (850 HP)
}

var boss_kind: int = BossKind.HELICOPTER
var boss_name: String = "전투 헬리콥터"
var max_hp: int = 450
var hp: int = 450
var active: bool = false
var enraged: bool = false
var arena_left: float = 0.0
var arena_right: float = 400.0
var ground_y: float = 238.0

var _sprite: Sprite2D
var _frames_normal: Array[Texture2D] = []
var _frames_enraged: Array[Texture2D] = []
var _anim_timer: float = 0.0
var _frame_idx: int = 0
var _flash_timer: float = 0.0
var _hover_time: float = 0.0
var _patrol_dir: float = -1.0
var _primary_timer: float = 1.6
var _secondary_timer: float = 3.0
var _summon_timer: float = 6.5
var _defeated: bool = false


func _ready() -> void:
	add_to_group("enemies")
	add_to_group("boss")
	collision_layer = 1 << 2
	collision_mask = 0

	var prefix := "boss_heli"
	var col_size := Vector2(76, 38)
	match boss_kind:
		BossKind.HELICOPTER:
			boss_name = "전투 헬리콥터"
			max_hp = 450
			prefix = "boss_heli"
			col_size = Vector2(76, 38)
		BossKind.HEAVY_TANK:
			boss_name = "대형 전차"
			max_hp = 550
			prefix = "boss_tank"
			col_size = Vector2(88, 48)
		BossKind.GIANT_ROBOT:
			boss_name = "거대 전투 로봇"
			max_hp = 650
			prefix = "boss_giant"
			col_size = Vector2(64, 76)
		BossKind.ICE_FIGHTER:
			boss_name = "얼음 전투기"
			max_hp = 700
			prefix = "boss_jet"
			col_size = Vector2(84, 36)
		BossKind.MECHA_DRAGON:
			boss_name = "거대 기계 드래곤"
			max_hp = 850
			prefix = "boss_dragon"
			col_size = Vector2(92, 54)
	hp = max_hp

	_frames_normal = [
		load("res://assets/sprites/enemies/%s_0.png" % prefix),
		load("res://assets/sprites/enemies/%s_1.png" % prefix),
	]
	_frames_enraged = [
		load("res://assets/sprites/enemies/%s_enraged_0.png" % prefix),
		load("res://assets/sprites/enemies/%s_enraged_1.png" % prefix),
	]

	_sprite = Sprite2D.new()
	_sprite.texture = _frames_normal[0]
	add_child(_sprite)

	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = col_size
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
	GameState.boss_name = boss_name
	GameState.emit_signal("boss_hp_changed", hp, max_hp, true)


func _physics_process(delta: float) -> void:
	if not active or _defeated or GameState.is_game_over:
		return

	_anim_timer += delta
	if _anim_timer >= 0.08:
		_anim_timer = 0.0
		_frame_idx = (_frame_idx + 1) % 2
		_sprite.texture = _frames_enraged[_frame_idx] if enraged else _frames_normal[_frame_idx]

	if _flash_timer > 0.0:
		_flash_timer = maxf(0.0, _flash_timer - delta)
		_sprite.modulate = Color(1.0, 0.45, 0.45) if _flash_timer > 0.0 else Color.WHITE

	_hover_time += delta * (3.4 if enraged else 2.2)
	_move_boss(delta)

	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return

	_attack_boss(delta, player)


func _move_boss(delta: float) -> void:
	var speed_mult := 1.55 if enraged else 1.0
	match boss_kind:
		BossKind.HELICOPTER:
			global_position.x += _patrol_dir * 52.0 * speed_mult * delta
			global_position.y = 78.0 + sin(_hover_time) * 18.0
		BossKind.HEAVY_TANK:
			global_position.x += _patrol_dir * 42.0 * speed_mult * delta
			global_position.y = ground_y - 28.0
		BossKind.GIANT_ROBOT:
			global_position.x += _patrol_dir * 38.0 * speed_mult * delta
			var hop := absf(sin(_hover_time * 1.1)) * (26.0 if enraged else 12.0)
			global_position.y = ground_y - 42.0 - hop
		BossKind.ICE_FIGHTER:
			global_position.x += _patrol_dir * 96.0 * speed_mult * delta
			global_position.y = 84.0 + sin(_hover_time * 1.6) * 28.0
		BossKind.MECHA_DRAGON:
			global_position.x += _patrol_dir * 72.0 * speed_mult * delta
			global_position.y = 98.0 + sin(_hover_time * 1.4) * 34.0

	if global_position.x <= arena_left:
		_patrol_dir = 1.0
	elif global_position.x >= arena_right:
		_patrol_dir = -1.0


func _attack_boss(delta: float, player: Node2D) -> void:
	_primary_timer -= delta
	if _primary_timer <= 0.0:
		_primary_timer = 1.15 if enraged else 1.75
		var muzzle := global_position + Vector2(-28, 12)
		var base_dir := (player.global_position + Vector2(0, -14) - muzzle).normalized()
		match boss_kind:
			BossKind.HELICOPTER:
				var angles := [-16.0, 0.0, 16.0] if enraged else [-8.0, 8.0]
				for deg in angles:
					_spawn_shot(muzzle, base_dir.rotated(deg_to_rad(deg)), 175.0, 13, false, "bullet_enemy")
			BossKind.HEAVY_TANK:
				_spawn_shot(muzzle, Vector2(-1, -0.05).normalized(), 195.0, 18, true, "rocket")
				if enraged:
					_spawn_shot(muzzle, Vector2(-1, -0.22).normalized(), 175.0, 16, true, "rocket")
			BossKind.GIANT_ROBOT:
				var angles := [-12.0, 0.0, 12.0] if enraged else [0.0]
				for deg in angles:
					_spawn_shot(muzzle, base_dir.rotated(deg_to_rad(deg)), 290.0, 15, false, "laser")
			BossKind.ICE_FIGHTER:
				var angles := [-24.0, -8.0, 8.0, 24.0] if enraged else [-14.0, 0.0, 14.0]
				for deg in angles:
					_spawn_shot(muzzle, base_dir.rotated(deg_to_rad(deg)), 200.0, 14, false, "bullet_enemy")
			BossKind.MECHA_DRAGON:
				var angles := [-22.0, -11.0, 0.0, 11.0, 22.0] if enraged else [-12.0, 0.0, 12.0]
				for deg in angles:
					_spawn_shot(muzzle, base_dir.rotated(deg_to_rad(deg)), 195.0, 15, false, "flame")

	_secondary_timer -= delta
	if _secondary_timer <= 0.0:
		_secondary_timer = 2.4 if enraged else 3.6
		var count := 3 if enraged else 2
		for i in range(count):
			var target_x := player.global_position.x + float(i - 1) * 42.0
			var dir := (Vector2(target_x, ground_y - 12.0) - (global_position + Vector2(0, 16))).normalized()
			_spawn_shot(global_position + Vector2(-12, 16), dir, 155.0, 18, true, "rocket")

	if enraged:
		_summon_timer -= delta
		if _summon_timer <= 0.0:
			_summon_timer = 7.5
			if get_tree().get_nodes_in_group("enemies").size() < 4:
				var minion := EnemyRobot.new()
				minion.kind = EnemyRobot.RobotKind.DRONE
				minion.global_position = global_position + Vector2(-10, 24)
				if get_parent():
					get_parent().add_child(minion)


func _spawn_shot(pos: Vector2, dir: Vector2, speed: float, dmg: int, explosive: bool, sprite_name: String) -> void:
	var p := Projectile.new()
	p.is_player_bullet = false
	p.damage = dmg
	p.velocity = dir * speed
	p.explosive = explosive
	p.lifetime = 3.0
	p.sprite_path = "res://assets/sprites/projectiles/%s.png" % sprite_name
	p.global_position = pos
	if get_parent():
		get_parent().add_child(p)


func take_damage(amount: int) -> void:
	if not active or _defeated:
		return
	hp = maxi(0, hp - amount)
	_flash_timer = 0.07
	AudioManager.play_sfx("hit_enemy", 0.08)
	GameState.emit_signal("boss_hp_changed", hp, max_hp, true)

	if not enraged and hp <= max_hp / 2:
		enraged = true
		if get_parent():
			Explosion.spawn(get_parent(), global_position + Vector2(12, 8), 1.3, 0, 0.0)
		AudioManager.play_sfx("boss_warning", 0.0)

	if hp <= 0:
		_on_defeated()


func _on_defeated() -> void:
	_defeated = true
	GameState.emit_signal("boss_hp_changed", 0, max_hp, false)
	if get_parent():
		for i in range(5):
			var offset := Vector2(randf_range(-38, 38), randf_range(-20, 20))
			Explosion.spawn(get_parent(), global_position + offset, 1.5, 0, 0.0)
	AudioManager.stop_bgm()
	AudioManager.play_sfx("stage_clear", 0.0)
	GameState.trigger_stage_clear()
	queue_free()
