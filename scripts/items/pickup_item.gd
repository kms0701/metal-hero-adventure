class_name PickupItem
extends Area2D

enum ItemType {
	MEDKIT,
	WEAPON_CRATE,
	BOMB_CRATE,
	SHIELD,
	COIN,
	HIDDEN_KEY,
}

var item_type: int = ItemType.COIN
var weapon_grant: int = WeaponData.WeaponType.MACHINE_GUN
var coin_value: int = 10
var hidden_stage_unlock: int = 101

var _sprite: Sprite2D
var _bob_time: float = 0.0
var _base_y: float = 0.0


func _ready() -> void:
	add_to_group("pickups")
	collision_layer = 1 << 5 # layer 6: pickup
	collision_mask = 1 << 1 # layer 2: player
	_base_y = position.y

	var sprite_map := {
		ItemType.MEDKIT: "res://assets/sprites/items/medkit.png",
		ItemType.WEAPON_CRATE: "res://assets/sprites/items/weapon_crate.png",
		ItemType.BOMB_CRATE: "res://assets/sprites/items/bomb_crate.png",
		ItemType.SHIELD: "res://assets/sprites/items/shield.png",
		ItemType.COIN: "res://assets/sprites/items/coin.png",
		ItemType.HIDDEN_KEY: "res://assets/sprites/items/hidden_key.png",
	}

	_sprite = Sprite2D.new()
	_sprite.texture = load(sprite_map.get(item_type, sprite_map[ItemType.COIN])) as Texture2D
	add_child(_sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(18, 18)
	shape.shape = rect
	add_child(shape)

	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_bob_time += delta * 4.0
	_sprite.position.y = sin(_bob_time) * 2.5


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	match item_type:
		ItemType.MEDKIT:
			GameState.heal_player(30)
			AudioManager.play_sfx("pickup_item")
		ItemType.WEAPON_CRATE:
			GameState.pickup_weapon(weapon_grant)
			AudioManager.play_sfx("pickup_weapon")
		ItemType.BOMB_CRATE:
			GameState.add_grenades(3)
			AudioManager.play_sfx("pickup_item")
		ItemType.SHIELD:
			GameState.activate_shield(5.0)
			AudioManager.play_sfx("pickup_item")
		ItemType.COIN:
			GameState.add_coins(coin_value)
			AudioManager.play_sfx("pickup_coin")
		ItemType.HIDDEN_KEY:
			GameState.unlock_hidden_stage(hidden_stage_unlock)
			GameState.add_score(200)
			AudioManager.play_sfx("stage_clear", 0.0)
	queue_free()
