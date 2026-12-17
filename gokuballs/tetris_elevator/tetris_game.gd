extends Control

signal score_changed(score: int, current_goal: int)
signal game_over
signal goal_tier_up(tier: int, new_goal: int, cory_line: String)
signal exited

const COLS := 10
const ROWS := 20
const CELL := 26

const SHAPES := {
	"I": [Vector2i(0,1), Vector2i(1,1), Vector2i(2,1), Vector2i(3,1)],
	"O": [Vector2i(0,0), Vector2i(1,0), Vector2i(0,1), Vector2i(1,1)],
	"T": [Vector2i(1,0), Vector2i(0,1), Vector2i(1,1), Vector2i(2,1)],
	"S": [Vector2i(1,0), Vector2i(2,0), Vector2i(0,1), Vector2i(1,1)],
	"Z": [Vector2i(0,0), Vector2i(1,0), Vector2i(1,1), Vector2i(2,1)],
	"J": [Vector2i(0,0), Vector2i(0,1), Vector2i(1,1), Vector2i(2,1)],
	"L": [Vector2i(2,0), Vector2i(0,1), Vector2i(1,1), Vector2i(2,1)],
}

const COLORS := {
	"I": Color(0.22, 0.90, 1.0),
	"O": Color(1.0, 0.86, 0.16),
	"T": Color(0.78, 0.34, 1.0),
	"S": Color(0.26, 0.94, 0.44),
	"Z": Color(1.0, 0.26, 0.30),
	"J": Color(0.28, 0.50, 1.0),
	"L": Color(1.0, 0.56, 0.16),
}

const CORY_LINES := ["Still not there", "So close", "[insert poopie poopoo line here]"]

var grid: Array = []
var active := false
var lost := false
var score := 0
var current_goal := 5000
var tier := 1
var lines_cleared := 0
var drop_timer := 0.0
var base_drop_interval := 0.56
var drop_interval := 0.56

var cur_type := "T"
var cur_cells: Array[Vector2i] = []
var cur_pos := Vector2i(3, 0)
var next_type := "I"
var held_type := ""
var hold_used_this_turn := false

@onready var score_label: Label = $panel/side/score_label
@onready var goal_label: Label = $panel/side/goal_label
@onready var tier_label: Label = $panel/side/tier_label
@onready var hold_preview: Control = $panel/side/hold_box/hold_preview
@onready var next_preview: Control = $panel/side/next_box/next_preview
@onready var status_label: Label = $panel/status_label
@onready var board: Control = $panel/board

func _ready() -> void:
	visible = false
	_clear_grid()

func start_game() -> void:
	active = true
	lost = false
	visible = true
	score = 0
	current_goal = 5000
	tier = 1
	lines_cleared = 0
	base_drop_interval = 0.56
	drop_interval = base_drop_interval
	drop_timer = 0.0
	held_type = ""
	hold_used_this_turn = false
	_clear_grid()
	next_type = _rand_type()
	_spawn_piece()
	_update_labels()
	if status_label:
		status_label.text = ""
	score_changed.emit(score, current_goal)
	_redraw_all()

func stop_game() -> void:
	active = false
	visible = false
	exited.emit()

func _clear_grid() -> void:
	grid.clear()
	for r in range(ROWS):
		var row: Array = []
		row.resize(COLS)
		row.fill(null)
		grid.append(row)

func _rand_type() -> String:
	var keys := SHAPES.keys()
	return keys[randi() % keys.size()]

func _make_cells(piece_type: String) -> Array[Vector2i]:
	var arr: Array[Vector2i] = []
	for c in SHAPES[piece_type]:
		arr.append(c)
	return arr

func _spawn_piece(override_type: String = "") -> void:
	if override_type != "":
		cur_type = override_type
	else:
		cur_type = next_type
		next_type = _rand_type()
	cur_cells = _make_cells(cur_type)
	cur_pos = Vector2i(3, 0)
	if _collides(cur_pos, cur_cells):
		_trigger_game_over()

func _hold_piece() -> void:
	if hold_used_this_turn or cur_type == "":
		return
	hold_used_this_turn = true
	_safe_toot("whoosh")
	if held_type == "":
		held_type = cur_type
		_spawn_piece()
	else:
		var swap_type := held_type
		held_type = cur_type
		_spawn_piece(swap_type)
	_redraw_all()

func _collides(pos: Vector2i, cells: Array[Vector2i]) -> bool:
	for c in cells:
		var p := pos + c
		if p.x < 0 or p.x >= COLS or p.y >= ROWS:
			return true
		if p.y >= 0 and grid[p.y][p.x] != null:
			return true
	return false

func _rotate_cells() -> Array[Vector2i]:
	var rotated: Array[Vector2i] = []
	if cur_type == "O":
		return cur_cells.duplicate()
	var pivot := cur_cells[1]
	for c in cur_cells:
		var rel := c - pivot
		rotated.append(pivot + Vector2i(-rel.y, rel.x))
	return rotated

func _process(delta: float) -> void:
	if not active or lost:
		return
	drop_timer += delta
	if drop_timer >= drop_interval:
		drop_timer = 0.0
		_step_down()

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var k: int = event.physical_keycode
	if k == KEY_ESCAPE:
		stop_game()
		get_viewport().set_input_as_handled()
		return
	if lost:
		if k == KEY_SPACE or k == KEY_ENTER or k == KEY_R or k == KEY_7:
			start_game()
			get_viewport().set_input_as_handled()
		return

	if k == KEY_SHIFT or k == KEY_C or k == KEY_Q:
		_hold_piece()
	elif k == KEY_LEFT or k == KEY_A:
		_try_move(Vector2i(-1, 0))
	elif k == KEY_RIGHT or k == KEY_D:
		_try_move(Vector2i(1, 0))
	elif k == KEY_DOWN or k == KEY_S:
		if _step_down():
			score += 5
			_check_score()
	elif k == KEY_UP or k == KEY_W or k == KEY_X:
		var rot := _rotate_cells()
		if not _collides(cur_pos, rot):
			cur_cells = rot
			_safe_toot("whoosh")
		elif not _collides(cur_pos + Vector2i(1, 0), rot):
			cur_pos.x += 1
			cur_cells = rot
		elif not _collides(cur_pos + Vector2i(-1, 0), rot):
			cur_pos.x -= 1
			cur_cells = rot
	elif k == KEY_SPACE:
		var dropped := 0
		while not _collides(cur_pos + Vector2i(0, 1), cur_cells):
			cur_pos.y += 1
			dropped += 1
		score += dropped * 10
		_lock_piece()
		_check_score()
	else:
		return

	_redraw_all()
	get_viewport().set_input_as_handled()

func _try_move(offset: Vector2i) -> void:
	if not _collides(cur_pos + offset, cur_cells):
		cur_pos += offset

func _step_down() -> bool:
	if not _collides(cur_pos + Vector2i(0, 1), cur_cells):
		cur_pos.y += 1
		if board:
			board.queue_redraw()
		return true
	_lock_piece()
	return false

func _lock_piece() -> void:
	for c in cur_cells:
		var p := cur_pos + c
		if p.y >= 0 and p.y < ROWS and p.x >= 0 and p.x < COLS:
			grid[p.y][p.x] = COLORS[cur_type]
	hold_used_this_turn = false
	_safe_toot("thud")
	_clear_lines()
	if not lost:
		_spawn_piece()
	_redraw_all()

func _clear_lines() -> void:
	var kept: Array = []
	var cleared := 0
	for r in range(ROWS):
		var full := true
		for c in range(COLS):
			if grid[r][c] == null:
				full = false
				break
		if full:
			cleared += 1
		else:
			kept.append(grid[r])
	while kept.size() < ROWS:
		var empty: Array = []
		empty.resize(COLS)
		empty.fill(null)
		kept.insert(0, empty)
	grid = kept

	if cleared > 0:
		lines_cleared += cleared
		var pts = [0, 300, 700, 1200, 2000][mini(cleared, 4)] * tier
		score += pts
		drop_interval = maxf(0.10, base_drop_interval - float(lines_cleared) * 0.025)
		_safe_toot("medalget")
		_check_score()

func _check_score() -> void:
	if score >= current_goal:
		var cory_line: String = CORY_LINES[(tier - 1) % CORY_LINES.size()]
		tier += 1
		current_goal *= 2
		# Make the game harder: faster base drop speed each time the goal doubles
		base_drop_interval = maxf(0.12, base_drop_interval * 0.78)
		drop_interval = minf(drop_interval, base_drop_interval)
		if status_label:
			status_label.text = "%s GOAL DOUBLED -> %d!" % [cory_line, current_goal]
			var tw := create_tween()
			tw.tween_interval(2.4)
			tw.tween_callback(func():
				if not lost and status_label:
					status_label.text = ""
			)
		_safe_toot("phase2")
		goal_tier_up.emit(tier, current_goal, cory_line)
	_update_labels()
	score_changed.emit(score, current_goal)


func _trigger_game_over() -> void:
	lost = true
	score = 0
	current_goal = 5000
	tier = 1
	base_drop_interval = 0.56
	drop_interval = base_drop_interval
	if status_label:
		status_label.text = "GAME OVER! ELEVATOR DROPPING...
[SPACE / R] Retry   [ESC] Leave"
	_safe_toot("ouch")
	score_changed.emit(0, current_goal)
	game_over.emit()

func _update_labels() -> void:
	if score_label:
		score_label.text = "SCORE
%d" % score
	if goal_label:
		goal_label.text = "GOAL
%d" % current_goal
	if tier_label:
		tier_label.text = "TIER %d  (%.2fs)" % [tier, drop_interval]

func _redraw_all() -> void:
	if board:
		board.queue_redraw()
	if hold_preview:
		hold_preview.queue_redraw()
	if next_preview:
		next_preview.queue_redraw()

func _safe_toot(snd: String) -> void:
	if has_node("/root/honker"):
		var h = get_node("/root/honker")
		if h.has_method("toot"):
			h.toot(snd)
