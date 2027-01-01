class_name StageBoss
extends CharacterBody2D

enum BossKind {
	HELICOPTER,      # Stage 1
	HEAVY_TANK,      # Stage 2
	GIANT_ROBOT,     # Stage 3
	ICE_FIGHTER,     # Stage 4
	MECHA_DRAGON,    # Stage 5
	MAGMA_TANK,      # Stage 6
	MECHA_KRAKEN,    # Stage 7
	SKY_DREADNOUGHT, # Stage 8
	CYBER_TITAN,     # Stage 9
	OMEGA_EMPEROR,   # Stage 10
	ANCIENT_GOLEM,   # Stage 11
	VENOM_SPIDER,    # Stage 12
	MAGMA_DRILLER,   # Stage 13
	THUNDER_PHOENIX, # Stage 14
	STORM_BATTLESHIP,# Stage 15
	TURBO_TRAIN,     # Stage 16
	CRYSTAL_QUEEN,   # Stage 17
	LUNAR_WALKER,    # Stage 18
	VOID_REAPER,     # Stage 19
	GALAXY_LORD,     # Stage 20
	GOLDEN_KING,     # Hidden 1 (101)
	SHADOW_MECHA,    # Hidden 2 (102)
	ZERO_INFINITY,   # Hidden 3 (103)
}

# move: "hover", "ground", "hop", "swoop"
# shot: "bullet_enemy", "rocket", "laser", "flame"
const BOSS_CONFIGS := {
	BossKind.HELICOPTER:       {"name": "전투 헬리콥터", "hp": 450,  "prefix": "boss_heli",       "col": Vector2(76, 38), "move": "hover",  "speed": 52.0, "shot": "bullet_enemy", "dmg": 13, "explosive": false, "elite": false},
	BossKind.HEAVY_TANK:       {"name": "대형 전차",     "hp": 550,  "prefix": "boss_tank",       "col": Vector2(88, 48), "move": "ground", "speed": 42.0, "shot": "rocket",       "dmg": 18, "explosive": true,  "elite": false},
	BossKind.GIANT_ROBOT:      {"name": "거대 전투 로봇", "hp": 650,  "prefix": "boss_giant",      "col": Vector2(64, 76), "move": "hop",    "speed": 38.0, "shot": "laser",        "dmg": 15, "explosive": false, "elite": false},
	BossKind.ICE_FIGHTER:      {"name": "얼음 전투기",   "hp": 700,  "prefix": "boss_jet",        "col": Vector2(84, 36), "move": "swoop",  "speed": 96.0, "shot": "bullet_enemy", "dmg": 14, "explosive": false, "elite": false},
	BossKind.MECHA_DRAGON:     {"name": "거대 기계 드래곤","hp": 850, "prefix": "boss_dragon",     "col": Vector2(92, 54), "move": "swoop",  "speed": 72.0, "shot": "flame",        "dmg": 15, "explosive": false, "elite": false},
	BossKind.MAGMA_TANK:       {"name": "용암 거대 전차", "hp": 950,  "prefix": "boss_magma_tank", "col": Vector2(92, 50), "move": "ground", "speed": 48.0, "shot": "flame",        "dmg": 18, "explosive": true,  "elite": false},
	BossKind.MECHA_KRAKEN:     {"name": "기계 크라켄",   "hp": 1050, "prefix": "boss_kraken",     "col": Vector2(82, 62), "move": "hover",  "speed": 62.0, "shot": "laser",        "dmg": 15, "explosive": false, "elite": false},
	BossKind.SKY_DREADNOUGHT:  {"name": "공중 요새 전함", "hp": 1150, "prefix": "boss_dreadnought","col": Vector2(98, 46), "move": "hover",  "speed": 58.0, "shot": "bullet_enemy", "dmg": 15, "explosive": false, "elite": false},
	BossKind.CYBER_TITAN:      {"name": "사이버 타이탄", "hp": 1250, "prefix": "boss_cyber_titan","col": Vector2(70, 78), "move": "hop",    "speed": 54.0, "shot": "laser",        "dmg": 16, "explosive": false, "elite": false},
	BossKind.OMEGA_EMPEROR:    {"name": "오메가 황제 로봇","hp": 1500,"prefix": "boss_omega",      "col": Vector2(88, 76), "move": "swoop",  "speed": 78.0, "shot": "laser",        "dmg": 18, "explosive": false, "elite": true},
	BossKind.ANCIENT_GOLEM:    {"name": "고대 골렘 로봇", "hp": 1600, "prefix": "boss_golem",      "col": Vector2(78, 72), "move": "hop",    "speed": 44.0, "shot": "rocket",       "dmg": 18, "explosive": true,  "elite": false},
	BossKind.VENOM_SPIDER:     {"name": "독액 스파이더", "hp": 1700, "prefix": "boss_spider",     "col": Vector2(84, 62), "move": "hop",    "speed": 64.0, "shot": "bullet_enemy", "dmg": 16, "explosive": false, "elite": false},
	BossKind.MAGMA_DRILLER:    {"name": "마그마 드릴러", "hp": 1800, "prefix": "boss_driller",    "col": Vector2(90, 56), "move": "ground", "speed": 68.0, "shot": "flame",        "dmg": 18, "explosive": true,  "elite": false},
	BossKind.THUNDER_PHOENIX:  {"name": "천둥 피닉스",   "hp": 1900, "prefix": "boss_phoenix",    "col": Vector2(88, 52), "move": "swoop",  "speed": 98.0, "shot": "laser",        "dmg": 17, "explosive": false, "elite": false},
	BossKind.STORM_BATTLESHIP: {"name": "폭풍 전함",     "hp": 2000, "prefix": "boss_battleship", "col": Vector2(96, 56), "move": "hover",  "speed": 56.0, "shot": "rocket",       "dmg": 18, "explosive": true,  "elite": false},
	BossKind.TURBO_TRAIN:      {"name": "터보 트레인",   "hp": 2100, "prefix": "boss_train",      "col": Vector2(94, 54), "move": "ground", "speed": 88.0, "shot": "laser",        "dmg": 17, "explosive": false, "elite": false},
	BossKind.CRYSTAL_QUEEN:    {"name": "크리스탈 퀸",   "hp": 2200, "prefix": "boss_crystal",    "col": Vector2(84, 58), "move": "swoop",  "speed": 82.0, "shot": "laser",        "dmg": 18, "explosive": false, "elite": true},
	BossKind.LUNAR_WALKER:     {"name": "루나 워커",     "hp": 2350, "prefix": "boss_lunar",      "col": Vector2(86, 68), "move": "hop",    "speed": 62.0, "shot": "rocket",       "dmg": 19, "explosive": true,  "elite": true},
	BossKind.VOID_REAPER:      {"name": "보이드 리퍼",   "hp": 2500, "prefix": "boss_void",       "col": Vector2(88, 58), "move": "swoop",  "speed": 92.0, "shot": "laser",        "dmg": 19, "explosive": false, "elite": true},
	BossKind.GALAXY_LORD:      {"name": "갤럭시 로드",   "hp": 2800, "prefix": "boss_galaxy",     "col": Vector2(92, 76), "move": "swoop",  "speed": 84.0, "shot": "laser",        "dmg": 20, "explosive": false, "elite": true},
	BossKind.GOLDEN_KING:      {"name": "골든 슬러그 킹", "hp": 1200, "prefix": "boss_golden",     "col": Vector2(92, 56), "move": "ground", "speed": 60.0, "shot": "rocket",       "dmg": 16, "explosive": true,  "elite": false},
	BossKind.SHADOW_MECHA:     {"name": "하이퍼 쉐도우 메카","hp": 2400,"prefix": "boss_shadow",  "col": Vector2(84, 74), "move": "hop",    "speed": 76.0, "shot": "laser",        "dmg": 18, "explosive": false, "elite": true},
	BossKind.ZERO_INFINITY:    {"name": "제로 인피니티", "hp": 3500, "prefix": "boss_zero",       "col": Vector2(94, 78), "move": "swoop",  "speed": 96.0, "shot": "laser",        "dmg": 20, "explosive": false, "elite": true},
}

var boss_kind: int = BossKind.HELICOPTER
var boss_name: String = "전투 헬리콥터"
var max_hp: int = 450
var hp: int = 450
var active: bool = false
var enable_phase2: bool = true
var enraged: bool = false
var arena_left: float = 0.0
var arena_right: float = 400.0
var ground_y: float = 238.0

var _cfg: Dictionary = {}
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

	_cfg = BOSS_CONFIGS.get(boss_kind, BOSS_CONFIGS[BossKind.HELICOPTER])
	var mult := GameState.get_difficulty_multipliers()
	boss_name = String(_cfg["name"])
	max_hp = maxi(100, int(round(float(int(_cfg["hp"])) * float(mult["boss_hp"]))))
	hp = max_hp
	var prefix := String(_cfg["prefix"])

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
	rect.size = _cfg["col"]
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
	var spd := float(_cfg["speed"]) * speed_mult
	global_position.x += _patrol_dir * spd * delta

	match String(_cfg["move"]):
		"hover":
			global_position.y = 84.0 + sin(_hover_time) * 20.0
		"ground":
			global_position.y = ground_y - 30.0
		"hop":
			var hop := absf(sin(_hover_time * 1.25)) * (30.0 if enraged else 14.0)
			global_position.y = ground_y - 42.0 - hop
		"swoop":
			global_position.y = 94.0 + sin(_hover_time * 1.55) * 34.0

	if global_position.x <= arena_left:
		_patrol_dir = 1.0
	elif global_position.x >= arena_right:
		_patrol_dir = -1.0


func _attack_boss(delta: float, player: Node2D) -> void:
	_primary_timer -= delta
	if _primary_timer <= 0.0:
		_primary_timer = 1.05 if enraged else 1.65
		var muzzle := global_position + Vector2(-28, 12)
		var base_dir := (player.global_position + Vector2(0, -14) - muzzle).normalized()
		var shot_spr := String(_cfg["shot"])
		var dmg := int(_cfg["dmg"])
		var is_exp := bool(_cfg["explosive"])
		var spd := 270.0 if shot_spr == "laser" else 195.0
		var angles := [-24.0, -12.0, 0.0, 12.0, 24.0] if enraged else [-12.0, 0.0, 12.0]
		if is_exp:
			angles = [-14.0, 0.0, 14.0] if enraged else [0.0]
		for deg in angles:
			_spawn_shot(muzzle, base_dir.rotated(deg_to_rad(deg)), spd, dmg, is_exp, shot_spr)

	_secondary_timer -= delta
	if _secondary_timer <= 0.0:
		_secondary_timer = 2.2 if enraged else 3.4
		var count := 4 if enraged else 2
		for i in range(count):
			var target_x := player.global_position.x + float(i - 1) * 38.0
			var dir := (Vector2(target_x, ground_y - 12.0) - (global_position + Vector2(0, 16))).normalized()
			_spawn_shot(global_position + Vector2(-12, 16), dir, 160.0, 18, true, "rocket")

	if enraged:
		_summon_timer -= delta
		if _summon_timer <= 0.0:
			_summon_timer = 6.8
			if get_tree().get_nodes_in_group("enemies").size() < 4:
				var minion := EnemyRobot.new()
				minion.kind = EnemyRobot.RobotKind.ELITE if bool(_cfg["elite"]) else EnemyRobot.RobotKind.DRONE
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

	if enable_phase2 and not enraged and hp <= max_hp / 2:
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
