class_name Explosion
extends Node2D

var _sprite: Sprite2D
var _frames: Array[Texture2D] = []
var _frame_idx: int = 0
var _timer: float = 0.0
var _frame_duration: float = 0.065


func _ready() -> void:
	for i in range(4):
		var path := "res://assets/sprites/vfx/explosion_%d.png" % i
		var tex := load(path) as Texture2D
		if tex:
			_frames.append(tex)
	_sprite = Sprite2D.new()
	if _frames.size() > 0:
		_sprite.texture = _frames[0]
	add_child(_sprite)
	AudioManager.play_sfx("explosion", 0.12)


func _process(delta: float) -> void:
	_timer += delta
	if _timer >= _frame_duration:
		_timer -= _frame_duration
		_frame_idx += 1
		if _frame_idx >= _frames.size():
			queue_free()
		else:
			_sprite.texture = _frames[_frame_idx]


static func spawn(parent: Node, pos: Vector2, scale_factor: float = 1.0, damage: int = 0, radius: float = 36.0) -> void:
	var exp := Explosion.new()
	exp.global_position = pos
	exp.scale = Vector2(scale_factor, scale_factor)
	parent.add_child(exp)
	if damage > 0:
		for enemy in parent.get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(enemy) and enemy.global_position.distance_to(pos) <= radius:
				if enemy.has_method("take_damage"):
					enemy.take_damage(damage)
