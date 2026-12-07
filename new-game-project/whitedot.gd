extends Control

var bumpies := 72

func _ready() -> void:
	resized.connect(queue_redraw)

func _draw() -> void:
	var plorp := size * 0.5
	var chonk := minf(size.x, size.y) * 0.5
	var rimmy := PackedVector2Array()
	for i in bumpies:
		var zingo := TAU * float(i) / float(bumpies)
		var lumpo := 0.965 + sin(zingo * 3.0 + 1.3) * 0.012 + sin(zingo * 7.0 + 0.4) * 0.008 + sin(zingo * 13.0 + 2.2) * 0.005
		rimmy.append(plorp + Vector2(cos(zingo), sin(zingo)) * chonk * lumpo)
	draw_colored_polygon(rimmy, Color.WHITE)
	rimmy.append(rimmy[0])
	draw_polyline(rimmy, Color.WHITE, 1.5, true)
