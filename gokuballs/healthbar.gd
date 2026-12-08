extends Control

var chunkies := 3
var hpgoo := 3
var blimbo := 0.0

func _process(delta: float) -> void:
	blimbo += delta
	queue_redraw()

func _draw() -> void:
	var wholebox := Rect2(Vector2.ZERO, size)
	var goobox := Rect2(Vector2.ZERO, Vector2(size.x * float(hpgoo) / float(chunkies), size.y))
	draw_rect(wholebox, Color(0.85, 0.85, 0.85))
	draw_rect(goobox, Color(0.18, 0.82, 0.25))
	draw_rect(Rect2(Vector2.ZERO, Vector2(goobox.size.x, size.y * 0.3)), Color(1.0, 1.0, 1.0, 0.25))
	var swishy := fmod(blimbo * 0.8, 1.6) - 0.3
	var glimmer := Rect2(Vector2(size.x * swishy, 0.0), Vector2(size.x * 0.12, size.y))
	glimmer = glimmer.intersection(goobox)
	if glimmer.size.x > 0.0:
		draw_rect(glimmer, Color(1.0, 1.0, 1.0, 0.45))
	for i in range(1, chunkies):
		var slicey := size.x * float(i) / float(chunkies)
		draw_line(Vector2(slicey, 0.0), Vector2(slicey, size.y), Color.BLACK, 3.0)
	draw_rect(wholebox, Color.BLACK, false, 3.0)
