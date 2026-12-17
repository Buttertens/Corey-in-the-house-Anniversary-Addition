extends CanvasLayer

signal wall_smashed

@export var min_points := 14
@export var brush_color := Color(0.1, 0.09, 0.14, 1.0)
@export var brush_width := 10.0

var active := false
var drawing := false
var current_line: Line2D = null
var strokes: Array[Line2D] = []
var total_points := 0
var last_mouse_mode := Input.MOUSE_MODE_VISIBLE

@onready var pad: Control = $bg/pad
@onready var lines_root: Node2D = $bg/pad/lines
@onready var prompt_label: Label = $bg/pad/prompt
@onready var count_label: Label = $bg/pad/count_label
@onready var smash_btn: Button = $bg/pad/smash_btn
@onready var clear_btn: Button = $bg/pad/clear_btn

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	if smash_btn:
		smash_btn.pressed.connect(_on_smash_pressed)
	if clear_btn:
		clear_btn.pressed.connect(_on_clear_pressed)

func open_puzzle() -> void:
	if active:
		return
	active = true
	visible = true
	last_mouse_mode = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_on_clear_pressed()
	if prompt_label:
		prompt_label.text = "DRAW A WEAPON OR HAMMER TO SMASH THE BRICK WALL!"
	_update_count()

func close_puzzle() -> void:
	active = false
	drawing = false
	current_line = null
	visible = false
	Input.mouse_mode = last_mouse_mode

func _input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE:
			close_puzzle()
			get_viewport().set_input_as_handled()
			return
		elif event.physical_keycode == KEY_ENTER or event.physical_keycode == KEY_SPACE:
			_on_smash_pressed()
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var local_pos := pad.get_local_mouse_position()
		var draw_rect := Rect2(Vector2(16, 60), pad.size - Vector2(32, 130))
		if event.pressed and draw_rect.has_point(local_pos):
			drawing = true
			current_line = Line2D.new()
			current_line.default_color = brush_color
			current_line.width = brush_width
			current_line.joint_mode = Line2D.LINE_JOINT_ROUND
			current_line.begin_cap_mode = Line2D.LINE_CAP_ROUND
			current_line.end_cap_mode = Line2D.LINE_CAP_ROUND
			current_line.antialiased = true
			current_line.add_point(local_pos)
			lines_root.add_child(current_line)
			strokes.append(current_line)
			total_points += 1
			_update_count()
		elif not event.pressed:
			drawing = false
			current_line = null
	elif event is InputEventMouseMotion and drawing and current_line != null:
		var local_pos := pad.get_local_mouse_position()
		var draw_rect := Rect2(Vector2(16, 60), pad.size - Vector2(32, 130))
		if draw_rect.has_point(local_pos):
			var cnt := current_line.get_point_count()
			if cnt == 0 or current_line.get_point_position(cnt - 1).distance_to(local_pos) > 3.5:
				current_line.add_point(local_pos)
				total_points += 1
				_update_count()

func _update_count() -> void:
	if count_label:
		var pct := mini(100, int((float(total_points) / float(min_points)) * 100.0))
		count_label.text = "Power: %d%%" % pct

func _on_clear_pressed() -> void:
	for s in strokes:
		if is_instance_valid(s):
			s.queue_free()
	strokes.clear()
	total_points = 0
	drawing = false
	current_line = null
	_update_count()

func _on_smash_pressed() -> void:
	if total_points < min_points:
		if prompt_label:
			prompt_label.text = "Keep drawing! Need 100%% Power to smash the wall."
		_safe_toot("hint")
		return
	_safe_toot("thud")
	close_puzzle()
	wall_smashed.emit()

func _safe_toot(snd: String) -> void:
	if has_node("/root/honker"):
		var h = get_node("/root/honker")
		if h.has_method("toot"):
			h.toot(snd)
