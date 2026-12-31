extends Node

signal stats_changed
signal weapon_changed(weapon_type: int, ammo: int)
signal boss_hp_changed(current_hp: int, max_hp: int, visible: bool)
signal game_over_triggered
signal stage_cleared

const SAVE_PATH := "user://save_data.json"
const MAX_HP := 100

var hp: int = MAX_HP
var score: int = 0
var coins: int = 0
var total_coins: int = 0
var high_score: int = 0
var grenades: int = 5
var shield_time: float = 0.0

var current_weapon: int = WeaponData.WeaponType.PISTOL
var ammo_map: Dictionary = {
	WeaponData.WeaponType.PISTOL: -1,
}

var is_game_over: bool = false
var is_stage_clear: bool = false
var current_stage: int = 1
var unlocked_stage: int = 1
var boss_name: String = "전투 헬리콥터"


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
	emit_signal("stats_changed")


func add_coins(amount: int) -> void:
	coins += amount
	total_coins += amount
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


func trigger_stage_clear() -> void:
	if is_stage_clear:
		return
	is_stage_clear = true
	if current_stage >= unlocked_stage and unlocked_stage < StageData.TOTAL_STAGES:
		unlocked_stage = current_stage + 1
	add_score(500)
	add_coins(100)
	save_progress()
	emit_signal("stage_cleared")


func advance_stage() -> void:
	current_stage = mini(StageData.TOTAL_STAGES, current_stage + 1)
	reset_run()


func save_progress() -> void:
	var data := {
		"high_score": high_score,
		"total_coins": total_coins,
		"unlocked_stage": unlocked_stage,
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
