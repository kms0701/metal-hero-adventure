class_name Projectile
extends Area2D

var velocity: Vector2 = Vector2.RIGHT * 340.0
var damage: int = 12
var is_player_bullet: bool = true
var pierce: bool = false
var explosive: bool = false
var explosion_radius: float = 42.0
var lifetime: float = 1.2
var sprite_path: String = "res://assets/sprites/projectiles/bullet_player.png"
var _hit_ids: Dictionary = {}


func _ready() -> void:
	if is_player_bullet:
		collision_layer = 1 << 3 # layer 4: player_projectile
		collision_mask = (1 << 0) | (1 << 2) # world + enemy
	else:
		collision_layer = 1 << 4 # layer 5: enemy_projectile
		collision_mask = (1 << 0) | (1 << 1) # world + player

	var sprite := Sprite2D.new()
	var tex := load(sprite_path) as Texture2D
	if tex:
		sprite.texture = tex
	add_child(sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 6)
	shape.shape = rect
	add_child(shape)

	rotation = velocity.angle()
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	global_position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node) -> void:
	_handle_hit(body)


func _on_area_entered(area: Area2D) -> void:
	if area.get_parent():
		_handle_hit(area.get_parent())


func _handle_hit(target: Node) -> void:
	if target == null:
		return
	var tid := target.get_instance_id()
	if _hit_ids.has(tid):
		return

	if is_player_bullet:
		if target.is_in_group("enemies"):
			_hit_ids[tid] = true
			if explosive:
				Explosion.spawn(get_tree().current_scene, global_position, 1.2, damage, explosion_radius)
				queue_free()
				return
			if target.has_method("take_damage_from"):
				target.take_damage_from(damage, global_position.x, pierce)
			elif target.has_method("take_damage"):
				target.take_damage(damage)
			if not pierce:
				queue_free()
		elif target.is_in_group("world"):
			if explosive:
				Explosion.spawn(get_tree().current_scene, global_position, 1.1, damage, explosion_radius)
			queue_free()
	else:
		if target.is_in_group("player"):
			if target.has_method("take_damage"):
				target.take_damage(damage)
			if explosive:
				Explosion.spawn(get_tree().current_scene, global_position, 0.9, 0, 0.0)
			queue_free()
		elif target.is_in_group("world"):
			if explosive:
				Explosion.spawn(get_tree().current_scene, global_position, 0.8, 0, 0.0)
			queue_free()
