class_name StageData
extends RefCounted

const TOTAL_STAGES := 20
const HIDDEN_STAGE_IDS := [101, 102, 103]
const GROUND_Y := 196.0

const STAGE_DEFS := {
	1:   {"name": "STAGE 1: 정글 기지",        "short": "1. 정글",     "theme": "jungle",   "boss": StageBoss.BossKind.HELICOPTER,       "boss_y": 82.0,  "roster": [EnemyRobot.RobotKind.NORMAL, EnemyRobot.RobotKind.SHOOTER, EnemyRobot.RobotKind.DRONE], "weapons": [WeaponData.WeaponType.MACHINE_GUN, WeaponData.WeaponType.SHOTGUN, WeaponData.WeaponType.ROCKET]},
	2:   {"name": "STAGE 2: 사막 요새",        "short": "2. 사막",     "theme": "desert",   "boss": StageBoss.BossKind.HEAVY_TANK,       "boss_y": 210.0, "roster": [EnemyRobot.RobotKind.SHIELD, EnemyRobot.RobotKind.JUMPER, EnemyRobot.RobotKind.SHOOTER, EnemyRobot.RobotKind.DRONE], "weapons": [WeaponData.WeaponType.MACHINE_GUN, WeaponData.WeaponType.ROCKET, WeaponData.WeaponType.LASER]},
	3:   {"name": "STAGE 3: 지하 연구소",      "short": "3. 연구소",   "theme": "lab",      "boss": StageBoss.BossKind.GIANT_ROBOT,      "boss_y": 196.0, "roster": [EnemyRobot.RobotKind.LASER, EnemyRobot.RobotKind.HEAVY, EnemyRobot.RobotKind.DRONE, EnemyRobot.RobotKind.SHIELD], "weapons": [WeaponData.WeaponType.LASER, WeaponData.WeaponType.FLAMETHROWER, WeaponData.WeaponType.ROCKET], "hidden_key": 101},
	4:   {"name": "STAGE 4: 설원 기지",        "short": "4. 설원",     "theme": "snow",     "boss": StageBoss.BossKind.ICE_FIGHTER,      "boss_y": 84.0,  "roster": [EnemyRobot.RobotKind.JUMPER, EnemyRobot.RobotKind.SHIELD, EnemyRobot.RobotKind.DRONE, EnemyRobot.RobotKind.LASER], "weapons": [WeaponData.WeaponType.SHOTGUN, WeaponData.WeaponType.FLAMETHROWER, WeaponData.WeaponType.LASER]},
	5:   {"name": "STAGE 5: 우주 기지",        "short": "5. 우주",     "theme": "space",    "boss": StageBoss.BossKind.MECHA_DRAGON,     "boss_y": 98.0,  "roster": [EnemyRobot.RobotKind.ELITE, EnemyRobot.RobotKind.LASER, EnemyRobot.RobotKind.HEAVY, EnemyRobot.RobotKind.DRONE], "weapons": [WeaponData.WeaponType.MACHINE_GUN, WeaponData.WeaponType.LASER, WeaponData.WeaponType.ROCKET]},
	6:   {"name": "STAGE 6: 화산 기지",        "short": "6. 화산",     "theme": "volcano",  "boss": StageBoss.BossKind.MAGMA_TANK,       "boss_y": 208.0, "roster": [EnemyRobot.RobotKind.HEAVY, EnemyRobot.RobotKind.JUMPER, EnemyRobot.RobotKind.SHIELD, EnemyRobot.RobotKind.DRONE], "weapons": [WeaponData.WeaponType.FLAMETHROWER, WeaponData.WeaponType.ROCKET, WeaponData.WeaponType.LASER]},
	7:   {"name": "STAGE 7: 해저 기지",        "short": "7. 해저",     "theme": "ocean",    "boss": StageBoss.BossKind.MECHA_KRAKEN,     "boss_y": 108.0, "roster": [EnemyRobot.RobotKind.LASER, EnemyRobot.RobotKind.DRONE, EnemyRobot.RobotKind.SHIELD, EnemyRobot.RobotKind.ELITE], "weapons": [WeaponData.WeaponType.LASER, WeaponData.WeaponType.SHOTGUN, WeaponData.WeaponType.ROCKET]},
	8:   {"name": "STAGE 8: 공중 전함",        "short": "8. 전함",     "theme": "sky",      "boss": StageBoss.BossKind.SKY_DREADNOUGHT,  "boss_y": 72.0,  "roster": [EnemyRobot.RobotKind.DRONE, EnemyRobot.RobotKind.ELITE, EnemyRobot.RobotKind.JUMPER, EnemyRobot.RobotKind.SHOOTER], "weapons": [WeaponData.WeaponType.MACHINE_GUN, WeaponData.WeaponType.LASER, WeaponData.WeaponType.ROCKET], "hidden_key": 102},
	9:   {"name": "STAGE 9: 사이버 시티",      "short": "9. 사이버",   "theme": "cyber",    "boss": StageBoss.BossKind.CYBER_TITAN,      "boss_y": 194.0, "roster": [EnemyRobot.RobotKind.LASER, EnemyRobot.RobotKind.ELITE, EnemyRobot.RobotKind.SHIELD, EnemyRobot.RobotKind.HEAVY], "weapons": [WeaponData.WeaponType.LASER, WeaponData.WeaponType.FLAMETHROWER, WeaponData.WeaponType.ROCKET]},
	10:  {"name": "STAGE 10: 최종 요새",       "short": "10. 최종",    "theme": "final",    "boss": StageBoss.BossKind.OMEGA_EMPEROR,    "boss_y": 96.0,  "roster": [EnemyRobot.RobotKind.ELITE, EnemyRobot.RobotKind.HEAVY, EnemyRobot.RobotKind.LASER, EnemyRobot.RobotKind.SHIELD, EnemyRobot.RobotKind.DRONE], "weapons": [WeaponData.WeaponType.MACHINE_GUN, WeaponData.WeaponType.LASER, WeaponData.WeaponType.ROCKET]},
	11:  {"name": "STAGE 11: 고대 유적",       "short": "11. 유적",    "theme": "ruins",    "boss": StageBoss.BossKind.ANCIENT_GOLEM,    "boss_y": 196.0, "roster": [EnemyRobot.RobotKind.SHIELD, EnemyRobot.RobotKind.JUMPER, EnemyRobot.RobotKind.SHOOTER, EnemyRobot.RobotKind.HEAVY], "weapons": [WeaponData.WeaponType.SHOTGUN, WeaponData.WeaponType.ROCKET, WeaponData.WeaponType.LASER]},
	12:  {"name": "STAGE 12: 맹독 늪지",       "short": "12. 늪지",    "theme": "swamp",    "boss": StageBoss.BossKind.VENOM_SPIDER,     "boss_y": 196.0, "roster": [EnemyRobot.RobotKind.DRONE, EnemyRobot.RobotKind.LASER, EnemyRobot.RobotKind.JUMPER, EnemyRobot.RobotKind.ELITE], "weapons": [WeaponData.WeaponType.FLAMETHROWER, WeaponData.WeaponType.MACHINE_GUN, WeaponData.WeaponType.ROCKET]},
	13:  {"name": "STAGE 13: 용암 동굴",       "short": "13. 동굴",    "theme": "cavern",   "boss": StageBoss.BossKind.MAGMA_DRILLER,    "boss_y": 208.0, "roster": [EnemyRobot.RobotKind.HEAVY, EnemyRobot.RobotKind.SHIELD, EnemyRobot.RobotKind.ELITE, EnemyRobot.RobotKind.DRONE], "weapons": [WeaponData.WeaponType.ROCKET, WeaponData.WeaponType.LASER, WeaponData.WeaponType.FLAMETHROWER]},
	14:  {"name": "STAGE 14: 구름 신전",       "short": "14. 신전",    "theme": "cloud",    "boss": StageBoss.BossKind.THUNDER_PHOENIX,  "boss_y": 86.0,  "roster": [EnemyRobot.RobotKind.DRONE, EnemyRobot.RobotKind.JUMPER, EnemyRobot.RobotKind.LASER, EnemyRobot.RobotKind.ELITE], "weapons": [WeaponData.WeaponType.MACHINE_GUN, WeaponData.WeaponType.LASER, WeaponData.WeaponType.SHOTGUN]},
	15:  {"name": "STAGE 15: 폭풍 해상",       "short": "15. 해상",    "theme": "storm",    "boss": StageBoss.BossKind.STORM_BATTLESHIP, "boss_y": 84.0,  "roster": [EnemyRobot.RobotKind.SHOOTER, EnemyRobot.RobotKind.SHIELD, EnemyRobot.RobotKind.HEAVY, EnemyRobot.RobotKind.DRONE], "weapons": [WeaponData.WeaponType.ROCKET, WeaponData.WeaponType.LASER, WeaponData.WeaponType.MACHINE_GUN], "hidden_key": 103},
	16:  {"name": "STAGE 16: 네온 고속도로",   "short": "16. 도로",    "theme": "highway",  "boss": StageBoss.BossKind.TURBO_TRAIN,      "boss_y": 208.0, "roster": [EnemyRobot.RobotKind.JUMPER, EnemyRobot.RobotKind.ELITE, EnemyRobot.RobotKind.LASER, EnemyRobot.RobotKind.DRONE], "weapons": [WeaponData.WeaponType.MACHINE_GUN, WeaponData.WeaponType.FLAMETHROWER, WeaponData.WeaponType.LASER]},
	17:  {"name": "STAGE 17: 수정 동굴",       "short": "17. 수정",    "theme": "crystal",  "boss": StageBoss.BossKind.CRYSTAL_QUEEN,    "boss_y": 94.0,  "roster": [EnemyRobot.RobotKind.LASER, EnemyRobot.RobotKind.SHIELD, EnemyRobot.RobotKind.HEAVY, EnemyRobot.RobotKind.ELITE], "weapons": [WeaponData.WeaponType.LASER, WeaponData.WeaponType.ROCKET, WeaponData.WeaponType.SHOTGUN]},
	18:  {"name": "STAGE 18: 달 기지",         "short": "18. 달기지",  "theme": "lunar",    "boss": StageBoss.BossKind.LUNAR_WALKER,     "boss_y": 196.0, "roster": [EnemyRobot.RobotKind.JUMPER, EnemyRobot.RobotKind.LASER, EnemyRobot.RobotKind.ELITE, EnemyRobot.RobotKind.DRONE], "weapons": [WeaponData.WeaponType.LASER, WeaponData.WeaponType.ROCKET, WeaponData.WeaponType.MACHINE_GUN]},
	19:  {"name": "STAGE 19: 블랙홀 궤도",     "short": "19. 블랙홀",  "theme": "void",     "boss": StageBoss.BossKind.VOID_REAPER,      "boss_y": 92.0,  "roster": [EnemyRobot.RobotKind.ELITE, EnemyRobot.RobotKind.LASER, EnemyRobot.RobotKind.HEAVY, EnemyRobot.RobotKind.SHIELD], "weapons": [WeaponData.WeaponType.LASER, WeaponData.WeaponType.ROCKET, WeaponData.WeaponType.FLAMETHROWER]},
	20:  {"name": "STAGE 20: 은하 제국 핵심부","short": "20. 은하핵",  "theme": "galaxy",   "boss": StageBoss.BossKind.GALAXY_LORD,      "boss_y": 94.0,  "roster": [EnemyRobot.RobotKind.ELITE, EnemyRobot.RobotKind.HEAVY, EnemyRobot.RobotKind.LASER, EnemyRobot.RobotKind.SHIELD, EnemyRobot.RobotKind.DRONE], "weapons": [WeaponData.WeaponType.MACHINE_GUN, WeaponData.WeaponType.LASER, WeaponData.WeaponType.ROCKET]},
	# 3 Secret Hidden Missions
	101: {"name": "★ HIDDEN 1: 황금 보물 창고", "short": "★ 황금 창고", "theme": "golden", "boss": StageBoss.BossKind.GOLDEN_KING,   "boss_y": 208.0, "roster": [EnemyRobot.RobotKind.NORMAL, EnemyRobot.RobotKind.DRONE, EnemyRobot.RobotKind.SHIELD], "weapons": [WeaponData.WeaponType.MACHINE_GUN, WeaponData.WeaponType.ROCKET, WeaponData.WeaponType.LASER], "hidden": true, "unlock_hint": "200코인 달성 또는 Stage 3 비밀 열쇠", "reward_score": 1000, "reward_coins": 300},
	102: {"name": "★ HIDDEN 2: 보스 러시 아레나","short": "★ 보스 러시", "theme": "arena",  "boss": StageBoss.BossKind.SHADOW_MECHA,  "boss_y": 196.0, "roster": [EnemyRobot.RobotKind.ELITE, EnemyRobot.RobotKind.HEAVY, EnemyRobot.RobotKind.LASER], "weapons": [WeaponData.WeaponType.LASER, WeaponData.WeaponType.ROCKET, WeaponData.WeaponType.FLAMETHROWER], "hidden": true, "unlock_hint": "Stage 10 클리어 또는 Stage 8 비밀 열쇠", "reward_score": 1500, "reward_coins": 400},
	103: {"name": "★ HIDDEN 3: 시크릿 제로 차원","short": "★ 제로 차원", "theme": "zero",   "boss": StageBoss.BossKind.ZERO_INFINITY, "boss_y": 92.0,  "roster": [EnemyRobot.RobotKind.ELITE, EnemyRobot.RobotKind.HEAVY, EnemyRobot.RobotKind.LASER, EnemyRobot.RobotKind.SHIELD, EnemyRobot.RobotKind.DRONE], "weapons": [WeaponData.WeaponType.MACHINE_GUN, WeaponData.WeaponType.SHOTGUN, WeaponData.WeaponType.ROCKET, WeaponData.WeaponType.LASER, WeaponData.WeaponType.FLAMETHROWER], "hidden": true, "unlock_hint": "Stage 20 클리어 또는 Stage 15 비밀 열쇠", "reward_score": 3000, "reward_coins": 500},
}


static func is_hidden_stage(stage_id: int) -> bool:
	return stage_id in HIDDEN_STAGE_IDS


static func is_valid_stage(stage_id: int) -> bool:
	return STAGE_DEFS.has(stage_id)


static func get_stage(stage_id: int) -> Dictionary:
	var sid := stage_id if STAGE_DEFS.has(stage_id) else 1
	var def: Dictionary = STAGE_DEFS[sid]
	var roster: Array = def["roster"]
	var weapons: Array = def["weapons"]
	var is_hidden: bool = bool(def.get("hidden", false))

	# Deterministic varied platforms per stage (positioned relative to GROUND_Y = 196)
	var y_shift := float((sid % 3) * 5 - 5)
	var platforms: Array = [
		Vector3(380, 144 + y_shift, 128),
		Vector3(660, 126 - y_shift, 128),
		Vector3(960, 142 + y_shift, 128),
		Vector3(1260, 124 - y_shift, 128),
		Vector3(1560, 140 + y_shift, 128),
		Vector3(1840, 130, 96),
		Vector3(2050, 142, 96),
		Vector3(2220, 142, 96),
	]
	var crates: Array = [460.0, 780.0, 1100.0, 1420.0, 1720.0]

	# Enemy waves start ahead of centered player (x=240 -> enemies from x=420)
	var enemy_count := 12 + mini(4, int(sid % 5))
	var enemies: Array = []
	for i in range(enemy_count):
		var kind: int = roster[(i + sid) % roster.size()]
		var ex := 420.0 + float(i) * (1480.0 / float(enemy_count))
		var ey := 90.0 + float((i % 3) * 10) if kind == EnemyRobot.RobotKind.DRONE else GROUND_Y
		enemies.append([kind, Vector2(ex, ey)])

	# Items & Weapons
	var items: Array = [
		[PickupItem.ItemType.WEAPON_CRATE, Vector2(380, 126 + y_shift), weapons[0]],
		[PickupItem.ItemType.MEDKIT, Vector2(660, 108 - y_shift), 0],
		[PickupItem.ItemType.WEAPON_CRATE, Vector2(960, 124 + y_shift), weapons[1 % weapons.size()]],
		[PickupItem.ItemType.SHIELD, Vector2(1260, 106 - y_shift), 0],
		[PickupItem.ItemType.WEAPON_CRATE, Vector2(1560, 122 + y_shift), weapons[2 % weapons.size()]],
		[PickupItem.ItemType.BOMB_CRATE, Vector2(1840, 112), 0],
		[PickupItem.ItemType.MEDKIT, Vector2(1900, GROUND_Y - 14), 0],
		[PickupItem.ItemType.SHIELD, Vector2(1940, GROUND_Y - 14), 0],
	]

	# Secret Hidden Key placed on elevated platform in Stages 3, 8, and 15
	if def.has("hidden_key"):
		items.append([PickupItem.ItemType.HIDDEN_KEY, Vector2(1260, 88 - y_shift), int(def["hidden_key"])])

	# Special bonus items for Hidden Missions
	if sid == 101:
		for cx in [360.0, 480.0, 680.0, 820.0, 1020.0, 1340.0, 1640.0, 1760.0]:
			items.append([PickupItem.ItemType.COIN, Vector2(cx, GROUND_Y - 16), 25])
	elif sid == 103:
		items.append([PickupItem.ItemType.WEAPON_CRATE, Vector2(660, 90 - y_shift), WeaponData.WeaponType.SHOTGUN])
		items.append([PickupItem.ItemType.WEAPON_CRATE, Vector2(1260, 88 - y_shift), WeaponData.WeaponType.FLAMETHROWER])

	return {
		"id": sid,
		"name": String(def["name"]),
		"short": String(def["short"]),
		"theme": String(def["theme"]),
		"hidden": is_hidden,
		"unlock_hint": String(def.get("unlock_hint", "")),
		"reward_score": int(def.get("reward_score", 500)),
		"reward_coins": int(def.get("reward_coins", 100)),
		"boss_kind": int(def["boss"]),
		"boss_pos": Vector2(2280.0, float(def["boss_y"])),
		"platforms": platforms,
		"crates": crates,
		"enemies": enemies,
		"items": items,
	}
