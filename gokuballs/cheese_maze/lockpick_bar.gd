extends Control

@onready var ui: Control = $"../../.."

func _draw() -> void:
	if ui == null:
		return
	var w := size.x
	var h := size.y
	draw_rect(Rect2(0, 0, w, h), Color(0.07, 0.07, 0.11, 1.0), true)
	draw_rect(Rect2(0, 0, w, h), Color(0.35, 0.35, 0.48, 0.8), false, 2.0)

	var zx: float = ui.zone_start * w
	var zw: float = ui.zone_width * w
	draw_rect(Rect2(zx, 3, zw, h - 6), Color(0.98, 0.80, 0.18, 0.92), true)

	if ui.pins_total > 0:
		var pip_w := (w - 16.0) / float(ui.pins_total)
		for i in range(ui.pins_total):
			var col := Color(0.25, 0.95, 0.45, 0.95) if i < ui.pins_picked else Color(0.22, 0.22, 0.30, 0.7)
			draw_rect(Rect2(8.0 + i * pip_w, h - 7, pip_w - 4.0, 4.0), col, true)

	var mx: float = ui.marker_pos * w
	draw_rect(Rect2(mx - 4, -5, 8, h + 10), Color(1.0, 0.22, 0.25, 1.0), true)
