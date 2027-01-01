class_name EnemyRobot
extends CharacterBody2D

enum RobotKind {
	NORMAL,  # 30 HP - approaches player
	SHOOTER, # 40 HP - ranged attack
	DRONE,   # 25 HP - hovering aerial attack
	JUMPER,  # 35 HP - leaps toward player
	SHIELD,  # 80 HP - blocks frontal standard shots
	HEAVY,   # 150 HP - fires explosive cannon shells
	LASER,   # 50 HP - fires fast laser beams
	ELITE,   # 90 HP - fast 2-round burst trooper
}

const GRAVITY := 620.0

var kind: int = RobotKind.NORMAL
var hp: int = 30
var max_hp: int = 30
var move_speed: float = 52.0
var contact_damage: int = 12
var shoot_timer: float = 1.4
var jump_timer: float = 1.2
var facing_dir: float = -1.0

var _anim_timer: float = 0.0
var _frame_idx: int = 0
var _flash_timer: float = 0.0
var _hover_phase: float = 0.0
var _base_y: float = 0.0

var _sprite: Sprite2D
var _frames: Array[Texture2D] = []
var _hitbox: Area2D


func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 1 << 2 # layer 3: enemy
	collision_mask = 1 << 0 # layer 1: world
	_base_y = global_position.y
	_hover_phase = randf() * TAU

	var hitbox_size := Vector2(18, 22)
	match kind:
		RobotKind.NORMAL:
			max_hp = 30
			move_speed = 58.0
			contact_damage = 12
			_frames = [load("res://assets/sprites/enemies/normal_0.png"), load("res://assets/sprites/enemies/normal_1.png")]
		RobotKind.SHOOTER:
			max_hp = 40
			move_speed = 32.0
			contact_damage = 14
			shoot_timer = randf_range(0.9, 1.8)
			_frames = [load("res://assets/sprites/enemies/shooter_0.png"), load("res://assets/sprites/enemies/shooter_1.png")]
		RobotKind.DRONE:
			max_hp = 25
			move_speed = 64.0
			contact_damage = 12
			shoot_timer = randf_range(1.1, 2.0)
			_frames = [load("res://assets/sprites/enemies/drone_0.png"), load("res://assets/sprites/enemies/drone_1.png")]
		RobotKind.JUMPER:
			max_hp = 35
			move_speed = 66.0
			contact_damage = 14
			jump_timer = randf_range(0.7, 1.4)
			_frames = [load("res://assets/sprites/enemies/jumper_0.png"), load("res://assets/sprites/enemies/jumper_1.png")]
		RobotKind.SHIELD:
			max_hp = 80
			move_speed = 30.0
			contact_damage = 15
			shoot_timer = 1.9
			hitbox_size = Vector2(22, 26)
			_frames = [load("res://assets/sprites/enemies/shield_0.png"), load("res://assets/sprites/enemies/shield_1.png")]
		RobotKind.HEAVY:
			max_hp = 150
			move_speed = 24.0
			contact_damage = 18
			shoot_timer = 2.1
			hitbox_size = Vector2(26, 30)
			_frames = [load("res://assets/sprites/enemies/heavy_0.png"), load("res://assets/sprites/enemies/heavy_1.png")]
		RobotKind.LASER:
			max_hp = 50
			move_speed = 38.0
			contact_damage = 14
			shoot_timer = 1.5
			_frames = [load("res://assets/sprites/enemies/laser_0.png"), load("res://assets/sprites/enemies/laser_1.png")]
		RobotKind.ELITE:
			max_hp = 90
			move_speed = 68.0
			contact_damage = 16
			shoot_timer = 1.2
			_frames = [load("res://assets/sprites/enemies/elite_0.png"), load("res://assets/sprites/enemies/elite_1.png")]
	# Apply progressive difficulty level scaling (Stage 1..20 + Easy/Normal/Hard)
	var mult := GameState.get_difficulty_multipliers()
	max_hp = maxi(10, int(round(float(max_hp) * float(mult["enemy_hp"]))))
	move_speed *= float(mult["enemy_speed"])
	contact_damage = maxi(5, int(round(float(contact_damage) * float(mult["enemy_dmg"]))))
	shoot_timer *= float(mult["fire_rate"])
	hp = max_hp

	_sprite = Sprite2D.new()
	_sprite.texture = _frames[0]
	_sprite.position = Vector2(0, -hitbox_size.y * 0.5 - 3.0)
	add_child(_sprite)

	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = hitbox_size
	col.shape = rect
	col.position = Vector2(0, -hitbox_size.y * 0.5)
	add_child(col)

	_hitbox = Area2D.new()
	_hitbox.collision_layer = 1 << 2
	_hitbox.collision_mask = 1 << 1
	var hcol := CollisionShape2D.new()
	var hrect := RectangleShape2D.new()
	hrect.size = hitbox_size + Vector2(2, 0)
	hcol.shape = hrect
	hcol.position = Vector2(0, -hitbox_size.y * 0.5)
	_hitbox.add_child(hcol)
	add_child(_hitbox)
	_hitbox.body_entered.connect(_on_player_touch)


func _physics_process(delta: float) -> void:
	if GameState.is_game_over or GameState.is_stage_clear:
		return

	if _flash_timer > 0.0:
		_flash_timer = maxf(0.0, _flash_timer - delta)
		_sprite.modulate = Color(1.0, 0.4, 0.4) if _flash_timer > 0.0 else Color.WHITE

	_anim_timer += delta
	if _anim_timer >= 0.16:
		_anim_timer = 0.0
		_frame_idx = (_frame_idx + 1) % _frames.size()
		_sprite.texture = _frames[_frame_idx]

	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return

	var dx := player.global_position.x - global_position.x
	var dist := absf(dx)
	if dist > 360.0:
		return

	facing_dir = -1.0 if dx < 0.0 else 1.0
	_sprite.flip_h = facing_dir > 0.0

	match kind:
		RobotKind.NORMAL:
			velocity.y += GRAVITY * delta
			velocity.x = facing_dir * move_speed
			move_and_slide()
		RobotKind.JUMPER:
			velocity.y += GRAVITY * delta
			velocity.x = facing_dir * move_speed
			jump_timer -= delta
			if is_on_floor() and jump_timer <= 0.0:
				velocity.y = -255.0
				jump_timer = randf_range(1.0, 1.6)
			move_and_slide()
		RobotKind.SHIELD:
			velocity.y += GRAVITY * delta
			velocity.x = facing_dir * move_speed if dist > 70.0 else 0.0
			move_and_slide()
			shoot_timer -= delta
			if shoot_timer <= 0.0 and dist < 240.0:
				shoot_timer = 2.0
				_fire_at(Vector2(facing_dir, 0.0), 165.0, 12, false, "bullet_enemy")
		RobotKind.SHOOTER:
			velocity.y += GRAVITY * delta
			if dist > 155.0:
				velocity.x = facing_dir * move_speed
			elif dist < 95.0:
				velocity.x = -facing_dir * move_speed * 0.6
			else:
				velocity.x = 0.0
			move_and_slide()
			shoot_timer -= delta
			if shoot_timer <= 0.0 and dist < 270.0:
				shoot_timer = 1.65
				_fire_at(Vector2(facing_dir, 0.0), 175.0, 12, false, "bullet_enemy")
		RobotKind.HEAVY:
			velocity.y += GRAVITY * delta
			velocity.x = facing_dir * move_speed if dist > 140.0 else 0.0
			move_and_slide()
			shoot_timer -= delta
			if shoot_timer <= 0.0 and dist < 300.0:
				shoot_timer = 2.2
				_fire_at(Vector2(facing_dir, -0.05).normalized(), 155.0, 20, true, "rocket")
		RobotKind.LASER:
			velocity.y += GRAVITY * delta
			velocity.x = facing_dir * move_speed if dist > 165.0 else 0.0
			move_and_slide()
			shoot_timer -= delta
			if shoot_timer <= 0.0 and dist < 310.0:
				shoot_timer = 1.55
				_fire_at(Vector2(facing_dir, 0.0), 320.0, 15, false, "laser")
		RobotKind.ELITE:
			velocity.y += GRAVITY * delta
			velocity.x = facing_dir * move_speed if dist > 110.0 else 0.0
			move_and_slide()
			shoot_timer -= delta
			if shoot_timer <= 0.0 and dist < 280.0:
				shoot_timer = 1.25
				_fire_at(Vector2(facing_dir, -0.06).normalized(), 210.0, 14, false, "bullet_enemy")
				_fire_at(Vector2(facing_dir, 0.06).normalized(), 210.0, 14, false, "bullet_enemy")
		RobotKind.DRONE:
			_hover_phase += delta * 3.8
			var target_y := _base_y + sin(_hover_phase) * 14.0
			velocity.y = (target_y - global_position.y) * 5.0
			velocity.x = facing_dir * move_speed if dist > 110.0 else facing_dir * move_speed * 0.25
			move_and_slide()
			shoot_timer -= delta
			if shoot_timer <= 0.0 and dist < 250.0:
				shoot_timer = 1.85
				var aim := (player.global_position + Vector2(0, -14) - (global_position + Vector2(0, -10))).normalized()
				_fire_at(aim, 165.0, 10, false, "bullet_enemy")


func _fire_at(dir: Vector2, speed: float, dmg: int, explosive: bool, sprite_name: String) -> void:
	var mult := GameState.get_difficulty_multipliers()
	var p := Projectile.new()
	p.is_player_bullet = false
	p.damage = maxi(5, int(round(float(dmg) * float(mult["enemy_dmg"]))))
	p.velocity = dir * speed
	p.explosive = explosive
	p.lifetime = 2.4
	p.sprite_path = "res://assets/sprites/projectiles/%s.png" % sprite_name
	p.global_position = global_position + Vector2(facing_dir * 8.0, -15.0)
	if get_tree().current_scene:
		get_tree().current_scene.add_child(p)


func _on_player_touch(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(contact_damage)


func take_damage_from(amount: int, hit_x: float, bypass_shield: bool = false) -> void:
	if kind == RobotKind.SHIELD and not bypass_shield:
		var hit_from_front := (facing_dir < 0.0 and hit_x < global_position.x) or (facing_dir > 0.0 and hit_x > global_position.x)
		if hit_from_front:
			# Frontal shield blocks standard bullets (minimal chip damage)
			AudioManager.play_sfx("hit_enemy", 0.2)
			_flash_timer = 0.04
			return
	take_damage(amount)


func take_damage(amount: int) -> void:
	hp -= amount
	_flash_timer = 0.09
	AudioManager.play_sfx("hit_enemy")
	if hp <= 0:
		_die()


func _die() -> void:
	GameState.add_score(10)
	var target_parent := get_parent()
	if target_parent:
		Explosion.spawn(target_parent, global_position + Vector2(0, -14), 0.9, 0, 0.0)
		var roll := randf()
		var drop_pos := global_position + Vector2(0, -12)
		if roll < 0.55:
			var val: int = [5, 10, 15, 20][randi() % 4]
			EnemyRobot._spawn_drop_deferred.call_deferred(target_parent.get_instance_id(), PickupItem.ItemType.COIN, drop_pos, val)
		elif roll < 0.68:
			EnemyRobot._spawn_drop_deferred.call_deferred(target_parent.get_instance_id(), PickupItem.ItemType.MEDKIT, drop_pos, 0)
	queue_free()


static func _spawn_drop_deferred(parent_id: int, item_type: int, pos: Vector2, coin_val: int) -> void:
	var parent := instance_from_id(parent_id) as Node
	if parent == null or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var item := PickupItem.new()
	item.item_type = item_type
	item.coin_value = coin_val
	item.global_position = pos
	parent.add_child(item)
