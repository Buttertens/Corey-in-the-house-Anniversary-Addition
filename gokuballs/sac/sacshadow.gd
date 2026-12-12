extends Node2D

@export var radius := Vector2(30, 10)
@export var color := Color(0, 0, 0, 0.38)

func _draw() -> void:
	var pts := PackedVector2Array()
	for i in 24:
		pts.append(Vector2(cos(i * TAU / 24.0) * radius.x, sin(i * TAU / 24.0) * radius.y))
	draw_colored_polygon(pts, color)
