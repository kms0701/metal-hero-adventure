extends Node

signal stats_changed
signal weapon_changed(weapon_type: int, ammo: int)
signal boss_hp_changed(current_hp: int, max_hp: int, visible: bool)
signal hidden_unlocked_changed(stage_id: int)
signal game_over_triggered
signal stage_cleared

const SAVE_PATH := "user://save_data.json"
const MAX_HP := 100

enum DifficultyTier {
	EASY = 0,
	NORMAL = 1,
	HARD = 2,
}

var hp: int = MAX_HP
var score: int = 0
var coins: int = 0
var total_coins: int = 0
var high_score: int = 0
var grenades: int = 5
var shield_time: float = 0.0
var auto_fire: bool = true
var difficulty_tier: int = DifficultyTier.NORMAL
var joystick_deadzone: float = 0.12
var joystick_vector: Vector2 = Vector2.ZERO

var current_weapon: int = WeaponData.WeaponType.PISTOL
var ammo_map: Dictionary = {
	WeaponData.WeaponType.PISTOL: -1,
}

var is_game_over: bool = false
var is_stage_clear: bool = false
var current_stage: int = 1
var unlocked_stage: int = 1
var hidden_unlocked: Array[int] = []
var stage_stars: Dictionary = {} # stage_id (String) -> best stars (1..3)
var boss_name: String = "전투 헬리콥터"
var last_clear_score_reward: int = 500
var last_clear_coin_reward: int = 100
var last_clear_score_bonus_coins: int = 0
var last_clear_stars: int = 1


func _ready() -> void:
	load_save_data()


func _process(delta: float) -> void:
	if shield_time > 0.0:
		shield_time = maxf(0.0, shield_time - delta)
		if shield_time == 0.0:
			emit_signal("stats_changed")


func reset_run() -> void:
	hp = MAX_HP
	score = 0
	coins = 0
	grenades = 5
	shield_time = 0.0
	current_weapon = WeaponData.WeaponType.PISTOL
	ammo_map = {
		WeaponData.WeaponType.PISTOL: -1,
	}
	is_game_over = false
	is_stage_clear = false
	emit_signal("stats_changed")
	emit_signal("weapon_changed", current_weapon, -1)
	emit_signal("boss_hp_changed", 0, 1, false)


func has_shield() -> bool:
	return shield_time > 0.0


func activate_shield(duration: float = 5.0) -> void:
	shield_time = maxf(shield_time, duration)
	emit_signal("stats_changed")


func damage_player(amount: int) -> bool:
	if is_game_over or is_stage_clear:
		return false
	if has_shield():
		return false
	hp = maxi(0, hp - amount)
	emit_signal("stats_changed")
	if hp <= 0:
		is_game_over = true
		save_progress()
		emit_signal("game_over_triggered")
	return true


func heal_player(amount: int) -> void:
	hp = mini(MAX_HP, hp + amount)
	emit_signal("stats_changed")


func add_score(points: int) -> void:
	score += points
	if score > high_score:
		high_score = score
	_check_hidden_unlock_conditions()
	emit_signal("stats_changed")


func add_coins(amount: int) -> void:
	coins += amount
	total_coins += amount
	_check_hidden_unlock_conditions()
	emit_signal("stats_changed")


func add_grenades(amount: int) -> void:
	grenades = mini(20, grenades + amount)
	emit_signal("stats_changed")


func consume_grenade() -> bool:
	if grenades <= 0:
		return false
	grenades -= 1
	emit_signal("stats_changed")
	return true


func pickup_weapon(weapon_type: int) -> void:
	var spec := WeaponData.get_spec(weapon_type)
	var default_ammo: int = spec["default_ammo"]
	if default_ammo < 0:
		ammo_map[weapon_type] = -1
	else:
		ammo_map[weapon_type] = ammo_map.get(weapon_type, 0) + default_ammo
	# Auto-switch immediately to newly acquired weapon
	current_weapon = weapon_type
	emit_signal("weapon_changed", current_weapon, ammo_map[current_weapon])
	emit_signal("stats_changed")


func get_current_ammo() -> int:
	return ammo_map.get(current_weapon, -1)


func consume_ammo() -> bool:
	var ammo := get_current_ammo()
	if ammo < 0:
		return true
	if ammo <= 0:
		current_weapon = WeaponData.WeaponType.PISTOL
		emit_signal("weapon_changed", current_weapon, -1)
		return true
	ammo -= 1
	ammo_map[current_weapon] = ammo
	if ammo <= 0:
		ammo_map.erase(current_weapon)
		current_weapon = WeaponData.WeaponType.PISTOL
	emit_signal("weapon_changed", current_weapon, get_current_ammo())
	emit_signal("stats_changed")
	return true


func cycle_weapon() -> void:
	var owned: Array = ammo_map.keys()
	owned.sort()
	if owned.size() <= 1:
		return
	var idx := owned.find(current_weapon)
	current_weapon = owned[(idx + 1) % owned.size()]
	emit_signal("weapon_changed", current_weapon, get_current_ammo())
	emit_signal("stats_changed")


func get_stage_stars(final_score: int) -> int:
	if final_score >= 900:
		return 3
	if final_score >= 650:
		return 2
	return 1


func get_hero_rank() -> String:
	if high_score >= 5000:
		return "전설의 메탈 히어로"
	if high_score >= 3000:
		return "에이스 히어로"
	if high_score >= 1000:
		return "정예 요원"
	return "신입 요원"


func is_hidden_unlocked(stage_id: int) -> bool:
	return stage_id in hidden_unlocked


func unlock_hidden_stage(stage_id: int) -> void:
	if not StageData.is_hidden_stage(stage_id):
		return
	if stage_id not in hidden_unlocked:
		hidden_unlocked.append(stage_id)
		hidden_unlocked.sort()
		save_progress()
		emit_signal("hidden_unlocked_changed", stage_id)


func _check_hidden_unlock_conditions() -> void:
	if total_coins >= 200 and not is_hidden_unlocked(101):
		unlock_hidden_stage(101)
	if unlocked_stage >= 11 and not is_hidden_unlocked(102):
		unlock_hidden_stage(102)
	if high_score >= 5000 and not is_hidden_unlocked(103):
		unlock_hidden_stage(103)


func get_difficulty_level(stage_id: int = -1) -> int:
	var sid := stage_id if stage_id > 0 else current_stage
	var base_lv := sid
	if sid == 101:
		base_lv = 8
	elif sid == 102:
		base_lv = 15
	elif sid == 103:
		base_lv = 22
	var tier_offset := 0
	if difficulty_tier == DifficultyTier.HARD:
		tier_offset = 3
	elif difficulty_tier == DifficultyTier.EASY:
		tier_offset = -1
	return maxi(1, base_lv + tier_offset)


func get_difficulty_label() -> String:
	match difficulty_tier:
		DifficultyTier.EASY:
			return "쉬움"
		DifficultyTier.HARD:
			return "어려움"
		_:
			return "보통"


func cycle_difficulty_tier() -> void:
	difficulty_tier = (difficulty_tier + 1) % 3
	save_progress()
	emit_signal("stats_changed")


func get_difficulty_multipliers(stage_id: int = -1) -> Dictionary:
	var lv := get_difficulty_level(stage_id)
	var step := float(lv - 1)
	var tier_hp := 0.85 if difficulty_tier == DifficultyTier.EASY else (1.25 if difficulty_tier == DifficultyTier.HARD else 1.0)
	var tier_dmg := 0.8 if difficulty_tier == DifficultyTier.EASY else (1.25 if difficulty_tier == DifficultyTier.HARD else 1.0)
	var tier_reward := 1.0 if difficulty_tier == DifficultyTier.EASY else (1.5 if difficulty_tier == DifficultyTier.HARD else 1.2)
	return {
		"level": lv,
		"enemy_hp": clampf((1.0 + step * 0.065) * tier_hp, 0.8, 2.6),
		"enemy_dmg": clampf((1.0 + step * 0.025) * tier_dmg, 0.75, 1.75),
		"enemy_speed": clampf(1.0 + step * 0.022, 1.0, 1.5),
		"fire_rate": clampf(1.0 - step * 0.018, 0.62, 1.0),
		"boss_hp": clampf((1.0 + step * 0.04) * tier_hp, 0.85, 2.2),
		"reward": tier_reward + step * 0.03,
	}


func trigger_stage_clear() -> void:
	if is_stage_clear:
		return
	is_stage_clear = true
	var cfg := StageData.get_stage(current_stage)
	var mult := get_difficulty_multipliers(current_stage)
	last_clear_score_reward = int(round(float(cfg["reward_score"]) * float(mult["reward"])))
	last_clear_coin_reward = int(round(float(cfg["reward_coins"]) * float(mult["reward"])))

	if not StageData.is_hidden_stage(current_stage):
		if current_stage >= unlocked_stage and unlocked_stage < StageData.TOTAL_STAGES:
			unlocked_stage = current_stage + 1
		if current_stage == 5:
			unlock_hidden_stage(101)
		elif current_stage == 10:
			unlock_hidden_stage(102)
		elif current_stage == 20:
			unlock_hidden_stage(103)

	add_score(last_clear_score_reward)
	# Score Utility: Star Rating (1~3 stars) + Score-to-Coin bonus (score / 10)
	last_clear_stars = get_stage_stars(score)
	var key := str(current_stage)
	stage_stars[key] = maxi(int(stage_stars.get(key, 0)), last_clear_stars)
	last_clear_score_bonus_coins = int(score / 10)

	add_coins(last_clear_coin_reward + last_clear_score_bonus_coins)
	save_progress()
	emit_signal("stage_cleared")


func advance_stage() -> void:
	if StageData.is_hidden_stage(current_stage):
		var idx := StageData.HIDDEN_STAGE_IDS.find(current_stage)
		if idx >= 0 and idx + 1 < StageData.HIDDEN_STAGE_IDS.size():
			current_stage = StageData.HIDDEN_STAGE_IDS[idx + 1]
	else:
		current_stage = mini(StageData.TOTAL_STAGES, current_stage + 1)
	reset_run()


func save_progress() -> void:
	var data := {
		"high_score": high_score,
		"total_coins": total_coins,
		"unlocked_stage": unlocked_stage,
		"hidden_unlocked": hidden_unlocked,
		"stage_stars": stage_stars,
		"auto_fire": auto_fire,
		"difficulty_tier": difficulty_tier,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()


func load_save_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		high_score = int(parsed.get("high_score", 0))
		total_coins = int(parsed.get("total_coins", 0))
		unlocked_stage = clampi(int(parsed.get("unlocked_stage", 1)), 1, StageData.TOTAL_STAGES)
		auto_fire = bool(parsed.get("auto_fire", true))
		difficulty_tier = clampi(int(parsed.get("difficulty_tier", DifficultyTier.NORMAL)), 0, 2)
		var saved_stars = parsed.get("stage_stars", {})
		if typeof(saved_stars) == TYPE_DICTIONARY:
			stage_stars = saved_stars.duplicate()
		hidden_unlocked.clear()
		var saved_hidden = parsed.get("hidden_unlocked", [])
		if typeof(saved_hidden) == TYPE_ARRAY:
			for sid in saved_hidden:
				var id_int := int(sid)
				if StageData.is_hidden_stage(id_int) and id_int not in hidden_unlocked:
					hidden_unlocked.append(id_int)
		hidden_unlocked.sort()
