extends Control

var squonk := 0.0
var boingo := Vector2(100.0, 100.0)
var zippity := Vector2(170.0, 120.0)
var crayon := Color.MAGENTA
var chungus := Vector2(90.0, 56.0)
var glitterz: Array[Vector3] = []
var plonks: Array[Vector2] = []

func _ready() -> void:
	shuffle()

func shuffle() -> void:
	glitterz.clear()
	for i in 18:
		glitterz.append(Vector3(randf(), randf() * 0.7, randf() * TAU))
	plonks = [
		Vector2(randf_range(0.06, 0.22), randf_range(0.12, 0.5)),
		Vector2(randf_range(0.78, 0.94), randf_range(0.12, 0.5)),
		Vector2(randf_range(0.3, 0.7), randf_range(0.6, 0.66)),
		Vector2(randf_range(0.55, 0.8), randf_range(0.08, 0.16)),
	]
	boingo = Vector2(randf_range(40.0, 300.0), randf_range(40.0, 200.0))
	zippity = Vector2(190.0, 0.0).rotated(randf_range(0.4, 1.2)) * Vector2(1.0 if randf() > 0.5 else -1.0, 1.0)
	crayon = Color.from_hsv(randf(), 0.9, 1.0)

func _process(delta: float) -> void:
	squonk += delta
	boingo += zippity * delta
	if boingo.x < 0.0 or boingo.x + chungus.x > size.x:
		zippity.x = -zippity.x
		boingo.x = clampf(boingo.x, 0.0, size.x - chungus.x)
		crayon = Color.from_hsv(randf(), 0.9, 1.0)
		boinky()
	if boingo.y < 0.0 or boingo.y + chungus.y > size.y:
		zippity.y = -zippity.y
		boingo.y = clampf(boingo.y, 0.0, size.y - chungus.y)
		crayon = Color.from_hsv(randf(), 0.9, 1.0)
		boinky()
	queue_redraw()

func boinky() -> void:
	if is_visible_in_tree():
		honker.toot("boink", 0.0, honker.doot(honker.doremi.pick_random()), true)

func project(point: Vector3, spinny: Basis, center: Vector2, scale3: float) -> Vector2:
	var r := spinny * point
	var depth := 1.0 / (1.0 + r.z * 0.25)
	return center + Vector2(r.x, -r.y) * scale3 * depth

func _draw() -> void:
	if plonks.is_empty():
		return
	drawsparkles()
	drawmovegizmo(plonks[0] * size, 70.0)
	drawrotategizmo(plonks[1] * size, 60.0)
	drawcube(plonks[2] * size, 45.0)
	drawbadge(plonks[3] * size, 46.0)
	drawbouncer()

func drawmovegizmo(center: Vector2, yoink: float) -> void:
	var spinny := Basis.from_euler(Vector3(sin(squonk * 0.8) * 0.6 + 0.4, squonk * 1.3, 0.0))
	var axes := [[Vector3.RIGHT, Color(1.0, 0.2, 0.25)], [Vector3.UP, Color(0.35, 1.0, 0.3)], [Vector3.BACK, Color(0.25, 0.5, 1.0)]]
	for axis in axes:
		var tip := project(axis[0], spinny, center, yoink)
		var base := project(axis[0] * 0.78, spinny, center, yoink)
		draw_line(center, base, axis[1], 5.0, true)
		var side := (tip - base).orthogonal().normalized() * 9.0
		draw_colored_polygon(PackedVector2Array([tip, base + side, base - side]), axis[1])
	draw_rect(Rect2(center - Vector2(8.0, 8.0), Vector2(16.0, 16.0)), Color(1.0, 1.0, 0.3, 0.8))

func drawrotategizmo(center: Vector2, yoink: float) -> void:
	var spinny := Basis.from_euler(Vector3(squonk * 0.9, squonk * 0.6, squonk * 0.3))
	var rings := [[Vector3.RIGHT, Vector3.UP, Color(0.25, 0.5, 1.0)], [Vector3.UP, Vector3.BACK, Color(1.0, 0.2, 0.25)], [Vector3.RIGHT, Vector3.BACK, Color(0.35, 1.0, 0.3)]]
	for ring in rings:
		var points := PackedVector2Array()
		for i in 49:
			var angle := TAU * float(i) / 48.0
			points.append(project(ring[0] * cos(angle) + ring[1] * sin(angle), spinny, center, yoink))
		draw_polyline(points, ring[2], 4.0, true)
	draw_arc(center, yoink * 1.2, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, 0.6), 2.0, true)

func drawcube(center: Vector2, yoink: float) -> void:
	var spinny := Basis.from_euler(Vector3(squonk * 1.1, squonk * 0.7, squonk * 0.4))
	var pointies: Array[Vector2] = []
	for i in 8:
		var corner := Vector3(1.0 if (i & 1) != 0 else -1.0, 1.0 if (i & 2) != 0 else -1.0, 1.0 if (i & 4) != 0 else -1.0)
		pointies.append(project(corner, spinny, center, yoink))
	var stringies := [[0, 1], [2, 3], [4, 5], [6, 7], [0, 2], [1, 3], [4, 6], [5, 7], [0, 4], [1, 5], [2, 6], [3, 7]]
	for i in stringies.size():
		var hue := fmod(squonk * 0.3 + float(i) / 12.0, 1.0)
		draw_line(pointies[stringies[i][0]], pointies[stringies[i][1]], Color.from_hsv(hue, 0.9, 1.0), 3.0, true)

func drawstar(center: Vector2, radius: float, spinny: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		var angle := TAU * float(i) / 10.0 - PI * 0.5 + spinny
		var yoink := radius if i % 2 == 0 else radius * 0.42
		points.append(center + Vector2(cos(angle), sin(angle)) * yoink)
	draw_colored_polygon(points, color)

func drawbadge(center: Vector2, radius: float) -> void:
	var thumpy := 1.0 + sin(squonk * 6.0) * 0.08
	var points := PackedVector2Array()
	for i in 32:
		var angle := TAU * float(i) / 32.0 + squonk * 0.8
		var yoink := radius * thumpy * (1.0 if i % 2 == 0 else 0.78)
		points.append(center + Vector2(cos(angle), sin(angle)) * yoink)
	draw_colored_polygon(points, Color(1.0, 0.9, 0.1))
	points.append(points[0])
	draw_polyline(points, Color(0.85, 0.1, 0.1), 3.0, true)
	drawstar(center, radius * 0.5 * thumpy, -squonk * 1.5, Color(0.85, 0.1, 0.1))

func drawsparkles() -> void:
	for twinkie in glitterz:
		var blinkblink := maxf(sin(squonk * 4.0 + twinkie.z), 0.0)
		var center := Vector2(twinkie.x * size.x, twinkie.y * size.y)
		var yoink := 14.0 * blinkblink
		if yoink < 1.0:
			continue
		var color := Color(1.0, 1.0, 0.85, blinkblink)
		draw_line(center - Vector2(yoink, 0.0), center + Vector2(yoink, 0.0), color, 2.5, true)
		draw_line(center - Vector2(0.0, yoink), center + Vector2(0.0, yoink), color, 2.5, true)
		draw_circle(center, yoink * 0.2, color)

func drawbouncer() -> void:
	var rect := Rect2(boingo, chungus)
	draw_rect(rect, crayon.darkened(0.6))
	draw_rect(rect, crayon, false, 4.0)
	drawstar(rect.get_center(), 20.0, squonk * 3.0, crayon)
