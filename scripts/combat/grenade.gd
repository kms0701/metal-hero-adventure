class_name Grenade
extends CharacterBody2D

const GRAVITY := 580.0
const DAMAGE := 55
const RADIUS := 48.0

var fuse: float = 1.15
var bounces: int = 0
var _sprite: Sprite2D


func _ready() -> void:
	collision_layer = 1 << 3
	collision_mask = (1 << 0) | (1 << 2)

	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/sprites/projectiles/grenade.png") as Texture2D
	add_child(_sprite)

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0
	shape.shape = circle
	add_child(shape)


func _physics_process(delta: float) -> void:
	velocity.y += GRAVITY * delta
	_sprite.rotation += 10.0 * delta
	fuse -= delta

	var col := move_and_collide(velocity * delta)
	if col:
		var collider := col.get_collider()
		if collider and collider.is_in_group("enemies"):
			_explode()
			return
		bounces += 1
		if bounces >= 2:
			_explode()
			return
		velocity = velocity.bounce(col.get_normal()) * 0.52

	if fuse <= 0.0:
		_explode()


func _explode() -> void:
	Explosion.spawn(get_tree().current_scene, global_position, 1.4, DAMAGE, RADIUS)
	queue_free()
