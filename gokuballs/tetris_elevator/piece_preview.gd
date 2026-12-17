extends Control

@export var mode := "hold" # "hold" or "next"
@onready var game: Control = $"../../../.."

func _draw() -> void:
	if game == null:
		return
	var ptype: String = game.held_type if mode == "hold" else game.next_type
	if ptype == "" or not game.SHAPES.has(ptype):
		return
	var cells: Array = game.SHAPES[ptype]
	var col: Color = game.COLORS[ptype]
	var alpha := 0.4 if (mode == "hold" and game.hold_used_this_turn) else 1.0
	var bsize := 16
	for c in cells:
		var pt := Vector2(14 + c.x * bsize, 10 + c.y * bsize)
		draw_rect(Rect2(pt, Vector2(bsize - 2, bsize - 2)), Color(col.r, col.g, col.b, alpha), true)
