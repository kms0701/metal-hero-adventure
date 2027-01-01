class_name Player
extends CharacterBody2D

const MOVE_SPEED := 128.0
const JUMP_VELOCITY := -265.0
const GRAVITY := 660.0
const INVINCIBLE_DURATION := 1.1

var facing: int = 1
var fire_cooldown: float = 0.0
var grenade_cooldown: float = 0.0
var invincible_timer: float = 0.0
var is_crouching: bool = false
var is_aiming_up: bool = false

var _sprite: Sprite2D
var _shield_ring: Node2D
var _col_shape: CollisionShape2D
var _textures: Dictionary = {}
var _anim_timer: float = 0.0
var _run_frame: int = 0


func _ready() -> void:
	add_to_group("player")
	collision_layer = 1 << 1 # layer 2: player
	collision_mask = 1 << 0 # layer 1: world

	_textures = {
		"idle": load("res://assets/sprites/player/idle.png"),
		"jump": load("res://assets/sprites/player/jump.png"),
		"crouch": load("res://assets/sprites/player/crouch.png"),
		"aim_up": load("res://assets/sprites/player/aim_up.png"),
		"run": [
			load("res://assets/sprites/player/run_0.png"),
			load("res://assets/sprites/player/run_1.png"),
			load("res://assets/sprites/player/run_2.png"),
			load("res://assets/sprites/player/run_3.png"),
		],
	}

	_sprite = Sprite2D.new()
	_sprite.texture = _textures["idle"]
	_sprite.position = Vector2(0, -16)
	add_child(_sprite)

	_col_shape = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(14, 24)
	_col_shape.shape = rect
	_col_shape.position = Vector2(0, -12)
	add_child(_col_shape)

	_shield_ring = Node2D.new()
	_shield_ring.set_script(load("res://scripts/player/shield_visual.gd"))
	_shield_ring.position = Vector2(0, -15)
	_shield_ring.visible = false
	add_child(_shield_ring)


func _physics_process(delta: float) -> void:
	if GameState.is_game_over or GameState.is_stage_clear:
		velocity.x = 0.0
		velocity.y += GRAVITY * delta
		move_and_slide()
		return

	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	grenade_cooldown = maxf(0.0, grenade_cooldown - delta)

	if invincible_timer > 0.0:
		invincible_timer = maxf(0.0, invincible_timer - delta)
		_sprite.modulate.a = 0.35 if int(invincible_timer * 18.0) % 2 == 0 else 1.0
	else:
		_sprite.modulate.a = 1.0

	_shield_ring.visible = GameState.has_shield()

	# Gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Movement & Aiming
	var move_dir := Input.get_axis("move_left", "move_right")
	is_aiming_up = Input.is_action_pressed("aim_up")
	is_crouching = Input.is_action_pressed("crouch") and is_on_floor() and absf(move_dir) < 0.1

	if move_dir > 0.1:
		facing = 1
	elif move_dir < -0.1:
		facing = -1

	if is_crouching:
		velocity.x = 0.0
	else:
		velocity.x = move_dir * MOVE_SPEED

	# Adjust hitbox height when crouching
	var rect_shape := _col_shape.shape as RectangleShape2D
	if is_crouching:
		rect_shape.size = Vector2(14, 16)
		_col_shape.position = Vector2(0, -8)
	else:
		rect_shape.size = Vector2(14, 24)
		_col_shape.position = Vector2(0, -12)

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		AudioManager.play_sfx("jump")

	# Shoot: Auto-fire when enabled (kid-friendly), or manual fire button
	var wants_fire := GameState.auto_fire or Input.is_action_pressed("fire")
	if wants_fire and fire_cooldown <= 0.0:
		_shoot()

	# Grenade
	if Input.is_action_just_pressed("grenade") and grenade_cooldown <= 0.0:
		_throw_grenade()

	# Keyboard optional weapon switch (touch uses automatic weapon switching)
	if Input.is_action_just_pressed("switch_weapon"):
		GameState.cycle_weapon()
		AudioManager.play_sfx("pickup_weapon", 0.04)

	move_and_slide()
	_update_animation(delta, move_dir)


func _update_animation(delta: float, move_dir: float) -> void:
	_sprite.flip_h = facing < 0
	if not is_on_floor():
		_sprite.texture = _textures["aim_up"] if is_aiming_up else _textures["jump"]
	elif is_crouching:
		_sprite.texture = _textures["crouch"]
	elif is_aiming_up and absf(move_dir) < 0.1:
		_sprite.texture = _textures["aim_up"]
	elif absf(move_dir) > 0.1:
		_anim_timer += delta
		if _anim_timer >= 0.09:
			_anim_timer = 0.0
			_run_frame = (_run_frame + 1) % 4
		_sprite.texture = _textures["run"][_run_frame]
	else:
		_sprite.texture = _textures["idle"]


func _shoot() -> void:
	var spec := WeaponData.get_spec(GameState.current_weapon)
	fire_cooldown = float(spec["fire_rate"])
	GameState.consume_ammo()

	var aim_dir := Vector2(facing, 0)
	var muzzle_offset := Vector2(facing * 14, -12 if is_crouching else -16)
	if is_aiming_up:
		aim_dir = Vector2(0, -1)
		muzzle_offset = Vector2(facing * 4, -28)

	var pellets: int = int(spec["pellets"])
	var spread_rad := deg_to_rad(float(spec["spread_deg"]))
	var parent := get_tree().current_scene

	for i in range(pellets):
		var angle_offset := 0.0
		if pellets > 1:
			var t := float(i) / float(pellets - 1) - 0.5
			angle_offset = t * spread_rad
		elif spread_rad > 0.0:
			angle_offset = randf_range(-spread_rad * 0.5, spread_rad * 0.5)

		var dir := aim_dir.rotated(angle_offset)
		var bullet := Projectile.new()
		bullet.is_player_bullet = true
		bullet.damage = int(spec["damage"])
		bullet.velocity = dir * float(spec["speed"])
		bullet.pierce = bool(spec["pierce"])
		bullet.explosive = bool(spec["explosive"])
		bullet.explosion_radius = float(spec.get("explosion_radius", 42.0))
		bullet.lifetime = float(spec["lifetime"])
		bullet.sprite_path = String(spec["sprite"])
		bullet.global_position = global_position + muzzle_offset
		parent.add_child(bullet)

	AudioManager.play_sfx(String(spec["sfx"]))


func _throw_grenade() -> void:
	if not GameState.consume_grenade():
		return
	grenade_cooldown = 0.4
	var g := Grenade.new()
	g.global_position = global_position + Vector2(facing * 8, -18)
	g.velocity = Vector2(facing * 185.0, -210.0)
	get_tree().current_scene.add_child(g)
	AudioManager.play_sfx("jump", 0.15)


func take_damage(amount: int) -> void:
	if invincible_timer > 0.0:
		return
	if GameState.damage_player(amount):
		invincible_timer = INVINCIBLE_DURATION
		AudioManager.play_sfx("player_hurt")
		velocity.y = -110.0
		velocity.x = -facing * 70.0
