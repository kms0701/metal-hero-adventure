class_name Player
extends CharacterBody2D

const MOVE_SPEED := 128.0
const JUMP_VELOCITY := -265.0
const DOUBLE_JUMP_VELOCITY := -245.0
const MAX_JUMPS := 2
const COYOTE_TIME := 0.10
const JUMP_BUFFER_TIME := 0.12
const GRAVITY := 660.0
const INVINCIBLE_DURATION := 1.1
const TAP_STREAK_WINDOW := 0.9
const TAP_MIN_INTERVAL := 0.18
const TAP_FATIGUE_COOLDOWN := 3.5
const TAP_HIT_RADIUS := 28.0
const MAX_TAP_BONUS_COINS := 3

const TAP_LINES_TIER1 := ["안녕!", "출격 준비!", "메탈 히어로!"]
const TAP_LINES_TIER2 := ["간지러워요! 히히", "한 번 더!", "로봇들 비켜!"]
const TAP_LINES_TIER3 := ["우와~ 공중제비!", "빙글빙글~!", "멋지죠?!"]
const TAP_LINES_TIER4 := ["슈퍼 히어로 파워!", "나한테 맡겨!", "파이팅!!"]
const TAP_LINES_TIER5 := ["히히! 신난다!! ★", "최고의 팀장님! ★", "보너스 코인! ★"]
const TAP_FATIGUE_LINE := "어지러워요~ 잠깐 휴식!"

enum JumpState {
	GROUNDED,
	COYOTE,
	AIRBORNE,
	DOUBLE_JUMP_USED,
}

var facing: int = 1
var fire_cooldown: float = 0.0
var grenade_cooldown: float = 0.0
var invincible_timer: float = 0.0
var jump_state: int = JumpState.GROUNDED
var jumps_remaining: int = MAX_JUMPS
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var is_crouching: bool = false
var is_aiming_up: bool = false

# Repeated-tap interactive reaction state
var tap_streak: int = 0
var last_speech_text: String = ""
var _tap_reset_timer: float = 0.0
var _tap_min_interval_timer: float = 0.0
var _tap_cooldown_timer: float = 0.0
var _speech_timer: float = 0.0
var _spin_timer: float = 0.0
var _bounce_timer: float = 0.0
var _rainbow_timer: float = 0.0
var _tap_bonus_count: int = 0

var _sprite: Sprite2D
var _shield_ring: Node2D
var _col_shape: CollisionShape2D
var _speech_panel: PanelContainer
var _speech_label: Label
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

	_build_speech_bubble()


func _build_speech_bubble() -> void:
	_speech_panel = PanelContainer.new()
	_speech_panel.position = Vector2(-54, -56)
	_speech_panel.custom_minimum_size = Vector2(108, 18)
	_speech_panel.visible = false
	_speech_panel.z_index = 20
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 1.0, 1.0, 0.94)
	style.border_color = Color(0.12, 0.14, 0.2, 1.0)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 4
	style.content_margin_right = 4
	style.content_margin_top = 1
	style.content_margin_bottom = 1
	_speech_panel.add_theme_stylebox_override("panel", style)
	add_child(_speech_panel)

	_speech_label = Label.new()
	_speech_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speech_label.add_theme_font_size_override("font_size", 8)
	_speech_label.add_theme_color_override("font_color", Color(0.1, 0.12, 0.18))
	_speech_panel.add_child(_speech_label)


func _unhandled_input(event: InputEvent) -> void:
	if GameState.is_game_over or GameState.is_stage_clear:
		return
	var tapped := false
	if event is InputEventScreenTouch and event.pressed:
		tapped = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tapped = true
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_T:
		trigger_tap_reaction()
		return

	if tapped:
		var world_pos := get_global_mouse_position()
		if world_pos.distance_to(global_position + Vector2(0, -16)) <= TAP_HIT_RADIUS:
			trigger_tap_reaction()


func trigger_tap_reaction(ignore_interval: bool = false) -> String:
	# Guard 1: Do not interrupt hurt invincibility or game-end states
	if invincible_timer > 0.0 or GameState.is_game_over or GameState.is_stage_clear:
		return ""
	# Guard 2: Anti-spam minimum tap interval (prevents SFX/animation flooding)
	if not ignore_interval and _tap_min_interval_timer > 0.0:
		return ""
	# Guard 3: Post-finisher fatigue cooldown (rest before next 5-tap combo)
	if _tap_cooldown_timer > 0.0:
		last_speech_text = TAP_FATIGUE_LINE
		_speech_label.text = TAP_FATIGUE_LINE
		_speech_panel.visible = true
		_speech_timer = 1.0
		_tap_min_interval_timer = TAP_MIN_INTERVAL
		return TAP_FATIGUE_LINE

	_tap_min_interval_timer = TAP_MIN_INTERVAL
	if _tap_reset_timer > 0.0:
		tap_streak += 1
	else:
		tap_streak = 1
	_tap_reset_timer = TAP_STREAK_WINDOW
	_speech_timer = 1.6
	_bounce_timer = 0.24

	var line := ""
	if tap_streak == 1:
		line = TAP_LINES_TIER1[randi() % TAP_LINES_TIER1.size()]
		AudioManager.play_sfx("pickup_coin", 0.12)
	elif tap_streak == 2:
		line = TAP_LINES_TIER2[randi() % TAP_LINES_TIER2.size()]
		AudioManager.play_sfx("jump", 0.18)
	elif tap_streak == 3:
		# 3-tap action: 360-degree backflip spin + mini hop (grounded only)
		line = TAP_LINES_TIER3[randi() % TAP_LINES_TIER3.size()]
		_spin_timer = 0.42
		if is_on_floor():
			velocity.y = -155.0
		AudioManager.play_sfx("pickup_item", 0.1)
	elif tap_streak == 4:
		# 4-tap action: Hero power pose + sparkle
		line = TAP_LINES_TIER4[randi() % TAP_LINES_TIER4.size()]
		_rainbow_timer = 0.65
		AudioManager.play_sfx("pickup_weapon", 0.08)
	else:
		# 5-tap finisher: Rainbow spin + bonus coin (max 3/stage, disabled during boss) + fatigue cooldown
		line = TAP_LINES_TIER5[randi() % TAP_LINES_TIER5.size()]
		_spin_timer = 0.52
		_rainbow_timer = 0.9
		if is_on_floor():
			velocity.y = -185.0
		var boss_active := false
		for b in get_tree().get_nodes_in_group("boss"):
			if is_instance_valid(b) and b.get("active") == true:
				boss_active = true
				break
		if not boss_active and _tap_bonus_count < MAX_TAP_BONUS_COINS:
			_tap_bonus_count += 1
			GameState.add_coins(1)
		AudioManager.play_sfx("pickup_weapon", 0.15)
		tap_streak = 0
		_tap_cooldown_timer = TAP_FATIGUE_COOLDOWN

	last_speech_text = line
	_speech_label.text = line
	_speech_panel.visible = true
	return line


func _physics_process(delta: float) -> void:
	_update_tap_fx(delta)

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

	update_jump_state(delta, is_on_floor())
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("jump"):
		queue_jump_buffer()
	elif _jump_buffer_timer > 0.0:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)

	var move_dir := Input.get_axis("move_left", "move_right")
	if absf(GameState.joystick_vector.x) > absf(move_dir):
		move_dir = clampf(GameState.joystick_vector.x, -1.0, 1.0)
	is_aiming_up = Input.is_action_pressed("aim_up") or GameState.joystick_vector.y < -0.5
	is_crouching = (Input.is_action_pressed("crouch") or (GameState.joystick_vector.y > 0.65 and absf(GameState.joystick_vector.x) < 0.45)) and is_on_floor() and absf(move_dir) < 0.25

	if move_dir > 0.1:
		facing = 1
	elif move_dir < -0.1:
		facing = -1

	if is_crouching:
		velocity.x = 0.0
	else:
		velocity.x = move_dir * MOVE_SPEED

	var rect_shape := _col_shape.shape as RectangleShape2D
	if is_crouching:
		rect_shape.size = Vector2(14, 16)
		_col_shape.position = Vector2(0, -8)
	else:
		rect_shape.size = Vector2(14, 24)
		_col_shape.position = Vector2(0, -12)

	consume_buffered_jump()

	# Shoot: Auto-fire when enabled (kid-friendly), or manual fire button
	var wants_fire := GameState.auto_fire or Input.is_action_pressed("fire")
	if wants_fire and fire_cooldown <= 0.0:
		_shoot()

	if Input.is_action_just_pressed("grenade") and grenade_cooldown <= 0.0:
		_throw_grenade()

	if Input.is_action_just_pressed("switch_weapon"):
		GameState.cycle_weapon()
		AudioManager.play_sfx("pickup_weapon", 0.04)

	move_and_slide()
	_update_animation(delta, move_dir)


func _update_tap_fx(delta: float) -> void:
	if _tap_min_interval_timer > 0.0:
		_tap_min_interval_timer = maxf(0.0, _tap_min_interval_timer - delta)
	if _tap_cooldown_timer > 0.0:
		_tap_cooldown_timer = maxf(0.0, _tap_cooldown_timer - delta)
	if _tap_reset_timer > 0.0:
		_tap_reset_timer = maxf(0.0, _tap_reset_timer - delta)
		if _tap_reset_timer == 0.0:
			tap_streak = 0

	if _speech_timer > 0.0:
		_speech_timer = maxf(0.0, _speech_timer - delta)
		_speech_panel.position.y = -56.0 - sin(_speech_timer * 6.0) * 2.0
		if _speech_timer == 0.0:
			_speech_panel.visible = false

	if _spin_timer > 0.0:
		_spin_timer = maxf(0.0, _spin_timer - delta)
		_sprite.rotation += TAU * 2.4 * delta * float(facing)
		if _spin_timer == 0.0:
			_sprite.rotation = 0.0
	else:
		_sprite.rotation = 0.0

	if _bounce_timer > 0.0:
		_bounce_timer = maxf(0.0, _bounce_timer - delta)
		var s := 1.0 + sin((_bounce_timer / 0.24) * PI) * 0.22
		_sprite.scale = Vector2(2.0 - s, s)
	else:
		_sprite.scale = Vector2.ONE

	if _rainbow_timer > 0.0:
		_rainbow_timer = maxf(0.0, _rainbow_timer - delta)
		var hue := fmod(_rainbow_timer * 3.0, 1.0)
		var c := Color.from_hsv(hue, 0.45, 1.0)
		c.a = _sprite.modulate.a
		_sprite.modulate = c
	elif invincible_timer <= 0.0:
		_sprite.modulate = Color.WHITE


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


func update_jump_state(delta: float, grounded: bool) -> void:
	# Strict order: 1. Landing priority -> 2. Coyote countdown -> 3. One-shot expiry clamp
	if grounded:
		jump_state = JumpState.GROUNDED
		jumps_remaining = MAX_JUMPS
		_coyote_timer = COYOTE_TIME
		return

	if jump_state == JumpState.GROUNDED:
		jump_state = JumpState.COYOTE
		_coyote_timer = COYOTE_TIME

	if jump_state == JumpState.COYOTE:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
		if _coyote_timer <= 0.0:
			jump_state = JumpState.AIRBORNE
			jumps_remaining = mini(jumps_remaining, MAX_JUMPS - 1)


func queue_jump_buffer() -> void:
	_jump_buffer_timer = JUMP_BUFFER_TIME


func consume_buffered_jump() -> bool:
	if _jump_buffer_timer <= 0.0:
		return false
	if try_jump():
		_jump_buffer_timer = 0.0
		return true
	return false


func try_jump(force_grounded: bool = false) -> bool:
	if force_grounded or jump_state == JumpState.GROUNDED or jump_state == JumpState.COYOTE:
		velocity.y = JUMP_VELOCITY
		jumps_remaining = MAX_JUMPS - 1
		jump_state = JumpState.AIRBORNE
		_coyote_timer = 0.0
		AudioManager.play_sfx("jump", 0.05)
		return true
	if jump_state == JumpState.AIRBORNE and jumps_remaining > 0:
		velocity.y = DOUBLE_JUMP_VELOCITY
		jumps_remaining = 0
		jump_state = JumpState.DOUBLE_JUMP_USED
		_spin_timer = 0.28
		AudioManager.play_sfx("jump", 0.22)
		return true
	return false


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
