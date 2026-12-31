extends Node2D

var _pulse: float = 0.0


func _process(delta: float) -> void:
	if visible:
		_pulse += delta * 6.0
		queue_redraw()


func _draw() -> void:
	var r := 18.0 + sin(_pulse) * 1.5
	draw_circle(Vector2.ZERO, r, Color(0.25, 0.78, 1.0, 0.18))
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 24, Color(0.45, 0.9, 1.0, 0.85), 1.5)
