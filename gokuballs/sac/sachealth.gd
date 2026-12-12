extends Control

@export var title := "Health"
@export var cells := 3
@export var value := 3.0:
	set(v):
		value = v
		queue_redraw()
@export var paper := Color(0.97, 0.96, 0.93)
@export var ink := Color(0.05, 0.04, 0.06)
@export var fill := Color(0.8, 0.12, 0.12)
@export var wobble := 2.5
@export var font_size := 34

var scratch: Font

func _ready() -> void:
	scratch = load("res://chickenscratch.ttf") if ResourceLoader.exists("res://chickenscratch.ttf") else ThemeDB.fallback_font
	resized.connect(queue_redraw)

func jit(p: Vector2, i: int) -> Vector2:
	return p + Vector2(fposmod(sin(float(i) * 12.9898) * 43758.5453, 1.0) - 0.5, fposmod(sin(float(i) * 78.233) * 12345.678, 1.0) - 0.5) * wobble * 2.0

func scribble(pts: Array[Vector2], seed_at: int, width := 3.0) -> void:
	var out := PackedVector2Array()
	for i in pts.size():
		out.append(jit(pts[i], seed_at + i))
	draw_polyline(out, ink, width, true)

func _draw() -> void:
	var s := size
	var back: Array[Vector2] = [Vector2(4, 4), Vector2(s.x - 4, 6), Vector2(s.x - 6, s.y - 4), Vector2(6, s.y - 6)]
	var poly := PackedVector2Array()
	for i in back.size():
		poly.append(jit(back[i], i * 7))
	draw_colored_polygon(poly, paper)
	draw_string(scratch, Vector2(16, font_size + 4), title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink)
	var bar := Rect2(16, s.y * 0.5, s.x - 32, s.y * 0.38)
	var each := bar.size.x / cells
	for i in cells:
		var part := clampf(value - float(i), 0.0, 1.0)
		if part > 0.0:
			draw_rect(Rect2(bar.position.x + each * i + 3, bar.position.y + 3, (each - 6) * part, bar.size.y - 6), fill)
	var r := bar
	scribble([r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y), r.position], 40)
	for i in range(1, cells):
		var x := bar.position.x + each * i
		scribble([Vector2(x, bar.position.y), Vector2(x, bar.end.y)], 60 + i * 3)
