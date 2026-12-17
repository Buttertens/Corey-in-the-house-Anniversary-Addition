extends Control

@onready var game: Control = $"../.."

func _draw() -> void:
	if game == null:
		return
	var cell: int = game.CELL
	var cols: int = game.COLS
	var rows: int = game.ROWS
	draw_rect(Rect2(Vector2.ZERO, Vector2(cols * cell, rows * cell)), Color(0.035, 0.04, 0.075, 0.97), true)
	for x in range(cols + 1):
		draw_line(Vector2(x * cell, 0), Vector2(x * cell, rows * cell), Color(0.18, 0.22, 0.34, 0.45), 1.0)
	for y in range(rows + 1):
		draw_line(Vector2(0, y * cell), Vector2(cols * cell, y * cell), Color(0.18, 0.22, 0.34, 0.45), 1.0)

	for r in range(rows):
		for c in range(cols):
			var col = game.grid[r][c]
			if col != null:
				_draw_block(Vector2(c * cell, r * cell), cell, col, 1.0)

	if not game.lost and game.cur_cells.size() > 0:
		var ghost_pos: Vector2i = game.cur_pos
		while not game._collides(ghost_pos + Vector2i(0, 1), game.cur_cells):
			ghost_pos.y += 1
		var gcol: Color = game.COLORS[game.cur_type]
		for cc in game.cur_cells:
			var gp = ghost_pos + cc
			if gp.y >= 0:
				draw_rect(Rect2(gp.x * cell + 2, gp.y * cell + 2, cell - 4, cell - 4), Color(gcol.r, gcol.g, gcol.b, 0.14), true)
				draw_rect(Rect2(gp.x * cell + 2, gp.y * cell + 2, cell - 4, cell - 4), Color(gcol.r, gcol.g, gcol.b, 0.45), false, 1.5)

		var acol: Color = game.COLORS[game.cur_type]
		for cc in game.cur_cells:
			var ap: Vector2i = game.cur_pos + cc
			if ap.y >= 0:
				_draw_block(Vector2(ap.x * cell, ap.y * cell), cell, acol, 1.0)

func _draw_block(top_left: Vector2, size: int, col: Color, alpha: float) -> void:
	var c := Color(col.r, col.g, col.b, alpha)
	var hi := Color(minf(1.0, col.r + 0.35), minf(1.0, col.g + 0.35), minf(1.0, col.b + 0.35), alpha * 0.85)
	var sh := Color(col.r * 0.45, col.g * 0.45, col.b * 0.45, alpha)
	draw_rect(Rect2(top_left + Vector2(1, 1), Vector2(size - 2, size - 2)), c, true)
	draw_line(top_left + Vector2(2, 2), top_left + Vector2(size - 2, 2), hi, 2.0)
	draw_line(top_left + Vector2(2, 2), top_left + Vector2(2, size - 2), hi, 2.0)
	draw_line(top_left + Vector2(2, size - 2), top_left + Vector2(size - 2, size - 2), sh, 2.0)
	draw_line(top_left + Vector2(size - 2, 2), top_left + Vector2(size - 2, size - 2), sh, 2.0)
