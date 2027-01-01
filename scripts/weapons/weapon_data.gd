class_name WeaponData
extends RefCounted

enum WeaponType {
	PISTOL,
	MACHINE_GUN,
	SHOTGUN,
	ROCKET,
	LASER,
	FLAMETHROWER,
}

# Rebalanced by single-target DPS (83~100 DPS for specials, 50 DPS for infinite pistol)
# and total single-target damage budget (~880~1260), differentiated by AoE/pierce/range roles.
const WEAPONS := {
	WeaponType.PISTOL: {
		"id": WeaponType.PISTOL,
		"name": "기본 권총",
		"short": "PISTOL",
		"role": "기본 무제한",
		"damage": 12,
		"fire_rate": 0.24,
		"speed": 340.0,
		"default_ammo": -1,
		"pellets": 1,
		"spread_deg": 0.0,
		"pierce": false,
		"explosive": false,
		"explosion_radius": 0.0,
		"lifetime": 1.2,
		"sprite": "res://assets/sprites/projectiles/bullet_player.png",
		"sfx": "shoot_pistol",
	},
	WeaponType.MACHINE_GUN: {
		"id": WeaponType.MACHINE_GUN,
		"name": "기관총",
		"short": "H-MG",
		"role": "고속 연사",
		"damage": 9,
		"fire_rate": 0.09,
		"speed": 390.0,
		"default_ammo": 140,
		"pellets": 1,
		"spread_deg": 3.5,
		"pierce": false,
		"explosive": false,
		"explosion_radius": 0.0,
		"lifetime": 1.2,
		"sprite": "res://assets/sprites/projectiles/bullet_player.png",
		"sfx": "shoot_mg",
	},
	WeaponType.SHOTGUN: {
		"id": WeaponType.SHOTGUN,
		"name": "샷건",
		"short": "SHOTGUN",
		"role": "근거리 산탄",
		"damage": 7,
		"fire_rate": 0.42,
		"speed": 320.0,
		"default_ammo": 28,
		"pellets": 5,
		"spread_deg": 18.0,
		"pierce": false,
		"explosive": false,
		"explosion_radius": 0.0,
		"lifetime": 0.48,
		"sprite": "res://assets/sprites/projectiles/bullet_player.png",
		"sfx": "shoot_shotgun",
	},
	WeaponType.ROCKET: {
		"id": WeaponType.ROCKET,
		"name": "로켓포",
		"short": "ROCKET",
		"role": "광역 폭발",
		"damage": 52,
		"fire_rate": 0.55,
		"speed": 265.0,
		"default_ammo": 24,
		"pellets": 1,
		"spread_deg": 0.0,
		"pierce": false,
		"explosive": true,
		"explosion_radius": 52.0,
		"lifetime": 1.8,
		"sprite": "res://assets/sprites/projectiles/rocket.png",
		"sfx": "shoot_rocket",
	},
	WeaponType.LASER: {
		"id": WeaponType.LASER,
		"name": "레이저건",
		"short": "LASER",
		"role": "직선 관통",
		"damage": 16,
		"fire_rate": 0.16,
		"speed": 520.0,
		"default_ammo": 75,
		"pellets": 1,
		"spread_deg": 0.0,
		"pierce": true,
		"explosive": false,
		"explosion_radius": 0.0,
		"lifetime": 1.0,
		"sprite": "res://assets/sprites/projectiles/laser.png",
		"sfx": "shoot_laser",
	},
	WeaponType.FLAMETHROWER: {
		"id": WeaponType.FLAMETHROWER,
		"name": "화염방사기",
		"short": "FLAME",
		"role": "근거리 지속 관통",
		"damage": 8,
		"fire_rate": 0.08,
		"speed": 210.0,
		"default_ammo": 110,
		"pellets": 1,
		"spread_deg": 9.0,
		"pierce": true,
		"explosive": false,
		"explosion_radius": 0.0,
		"lifetime": 0.36,
		"sprite": "res://assets/sprites/projectiles/flame.png",
		"sfx": "shoot_flame",
	},
}


static func get_spec(weapon_type: int) -> Dictionary:
	return WEAPONS.get(weapon_type, WEAPONS[WeaponType.PISTOL])


static func get_dps(weapon_type: int) -> float:
	var s := get_spec(weapon_type)
	return (float(s["damage"]) * float(s["pellets"])) / float(s["fire_rate"])


static func get_total_damage(weapon_type: int) -> int:
	var s := get_spec(weapon_type)
	var ammo: int = int(s["default_ammo"])
	if ammo < 0:
		return -1
	return int(s["damage"]) * int(s["pellets"]) * ammo
