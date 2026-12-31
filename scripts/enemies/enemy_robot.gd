class_name EnemyRobot
extends CharacterBody2D

enum RobotKind {
	NORMAL,  # 30 HP - approaches player
	SHOOTER, # 40 HP - ranged attack
	DRONE,   # 25 HP - hovering aerial attack
}

const GRAVITY := 620.0

var kind: int = RobotKind.NORMAL
var hp: int = 30
var max_hp: int = 30
var move_speed: float = 52.0
var contact_damage: int = 12
var shoot_timer: float = 1.4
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

	match kind:
		RobotKind.NORMAL:
			max_hp = 30
			move_speed = 58.0
			contact_damage = 12
			_frames = [
				load("res://assets/sprites/enemies/normal_0.png"),
				load("res://assets/sprites/enemies/normal_1.png"),
			]
		RobotKind.SHOOTER:
			max_hp = 40
			move_speed = 32.0
			contact_damage = 14
			shoot_timer = randf_range(0.9, 1.8)
			_frames = [
				load("res://assets/sprites/enemies/shooter_0.png"),
				load("res://assets/sprites/enemies/shooter_1.png"),
			]
		RobotKind.DRONE:
			max_hp = 25
			move_speed = 64.0
			contact_damage = 12
			shoot_timer = randf_range(1.1, 2.0)
			_frames = [
				load("res://assets/sprites/enemies/drone_0.png"),
				load("res://assets/sprites/enemies/drone_1.png"),
			]
	hp = max_hp

	_sprite = Sprite2D.new()
	_sprite.texture = _frames[0]
	_sprite.position = Vector2(0, -14)
	add_child(_sprite)

	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(18, 22)
	col.shape = rect
	col.position = Vector2(0, -11)
	add_child(col)

	_hitbox = Area2D.new()
	_hitbox.collision_layer = 1 << 2
	_hitbox.collision_mask = 1 << 1
	var hcol := CollisionShape2D.new()
	var hrect := RectangleShape2D.new()
	hrect.size = Vector2(20, 22)
	hcol.shape = hrect
	hcol.position = Vector2(0, -11)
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

	var dir_x := -1.0 if dx < 0.0 else 1.0
	_sprite.flip_h = dir_x > 0.0

	match kind:
		RobotKind.NORMAL:
			velocity.y += GRAVITY * delta
			velocity.x = dir_x * move_speed
			move_and_slide()
		RobotKind.SHOOTER:
			velocity.y += GRAVITY * delta
			if dist > 155.0:
				velocity.x = dir_x * move_speed
			elif dist < 95.0:
				velocity.x = -dir_x * move_speed * 0.6
			else:
				velocity.x = 0.0
			move_and_slide()
			shoot_timer -= delta
			if shoot_timer <= 0.0 and dist < 270.0:
				shoot_timer = 1.65
				_fire_at(Vector2(dir_x, 0.0), 175.0, 12)
		RobotKind.DRONE:
			_hover_phase += delta * 3.8
			var target_y := _base_y + sin(_hover_phase) * 14.0
			velocity.y = (target_y - global_position.y) * 5.0
			if dist > 110.0:
				velocity.x = dir_x * move_speed
			else:
				velocity.x = dir_x * move_speed * 0.25
			move_and_slide()
			shoot_timer -= delta
			if shoot_timer <= 0.0 and dist < 250.0:
				shoot_timer = 1.85
				var aim := (player.global_position + Vector2(0, -14) - (global_position + Vector2(0, -10))).normalized()
				_fire_at(aim, 165.0, 10)


func _fire_at(dir: Vector2, speed: float, dmg: int) -> void:
	var p := Projectile.new()
	p.is_player_bullet = false
	p.damage = dmg
	p.velocity = dir * speed
	p.lifetime = 2.2
	p.sprite_path = "res://assets/sprites/projectiles/bullet_enemy.png"
	p.global_position = global_position + Vector2(0, -14)
	get_tree().current_scene.add_child(p)


func _on_player_touch(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(contact_damage)


func take_damage(amount: int) -> void:
	hp -= amount
	_flash_timer = 0.09
	AudioManager.play_sfx("hit_enemy")
	if hp <= 0:
		_die()


func _die() -> void:
	GameState.add_score(10)
	Explosion.spawn(get_tree().current_scene, global_position + Vector2(0, -14), 0.9, 0, 0.0)
	# Drop coin or occasional medkit
	var roll := randf()
	if roll < 0.55:
		var coin := PickupItem.new()
		coin.item_type = PickupItem.ItemType.COIN
		coin.coin_value = [5, 10, 15, 20][randi() % 4]
		coin.global_position = global_position + Vector2(0, -12)
		get_tree().current_scene.call_deferred("add_child", coin)
	elif roll < 0.68:
		var med := PickupItem.new()
		med.item_type = PickupItem.ItemType.MEDKIT
		med.global_position = global_position + Vector2(0, -12)
		get_tree().current_scene.call_deferred("add_child", med)
	queue_free()
