extends Control

signal unlocked
signal cancelled
signal lock_failed

var active := false
var pins_total := 3
var pins_picked := 0
var picks_left := 3
var door_difficulty := 1

var marker_pos := 0.0
var marker_dir := 1.0
var marker_speed := 1.45

var zone_start := 0.38
var zone_width := 0.22
var zone_drift_dir := 1.0
var zone_drift_speed := 0.0

var shake_timer := 0.0

@onready var status_lbl: Label = $panel/vbox/status_label
@onready var picks_lbl: Label = $panel/vbox/picks_label
@onready var bar: Control = $panel/vbox/bar_bg
@onready var panel: PanelContainer = $panel

func _ready() -> void:
	visible = false

func start_lockpick(difficulty: int = 1) -> void:
	door_difficulty = maxi(1, difficulty)
	active = true
	visible = true
	pins_total = mini(5, 2 + door_difficulty)
	pins_picked = 0
	picks_left = 3
	marker_pos = 0.0
	marker_dir = 1.0
	shake_timer = 0.0
	_randomize_zone()
	_update_labels()
	_safe_toot("whoosh")

func cancel_lockpick() -> void:
	if not active:
		return
	active = false
	visible = false
	cancelled.emit()

func _randomize_zone() -> void:
	var diff_scale := float(door_difficulty - 1) * 0.025 + float(pins_picked) * 0.025
	zone_width = clampf(0.24 - diff_scale, 0.11, 0.24)
	zone_start = randf_range(0.12, 0.88 - zone_width)
	marker_speed = clampf(1.35 + float(door_difficulty - 1) * 0.28 + float(pins_picked) * 0.32, 1.35, 3.5)
	if door_difficulty >= 2 or pins_picked >= 1:
		zone_drift_speed = 0.14 + float(door_difficulty - 1) * 0.08 + float(pins_picked) * 0.06
		zone_drift_dir = 1.0 if randf() > 0.5 else -1.0
	else:
		zone_drift_speed = 0.0

func _update_labels(extra_msg: String = "") -> void:
	if status_lbl:
		var base := "LOCKPICKING  —  Pin %d / %d  |  [SPACE] Set Pin   [ESC] Back" % [mini(pins_picked + 1, pins_total), pins_total]
		status_lbl.text = extra_msg if extra_msg != "" else base
	if picks_lbl:
		picks_lbl.text = "PICKS REMAINING: %d" % picks_left

func _process(delta: float) -> void:
	if not active:
		return

	marker_pos += marker_dir * marker_speed * delta
	if marker_pos >= 1.0:
		marker_pos = 1.0
		marker_dir = -1.0
	elif marker_pos <= 0.0:
		marker_pos = 0.0
		marker_dir = 1.0

	if zone_drift_speed > 0.0:
		zone_start += zone_drift_dir * zone_drift_speed * delta
		if zone_start <= 0.06:
			zone_start = 0.06
			zone_drift_dir = 1.0
		elif zone_start + zone_width >= 0.94:
			zone_start = 0.94 - zone_width
			zone_drift_dir = -1.0

	if shake_timer > 0.0:
		shake_timer = maxf(0.0, shake_timer - delta)
		if panel:
			panel.position.x += sin(shake_timer * 65.0) * 6.0 * delta

	if bar:
		bar.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_ESCAPE:
		cancel_lockpick()
		get_viewport().set_input_as_handled()
	elif event.physical_keycode == KEY_SPACE:
		if marker_pos >= zone_start and marker_pos <= zone_start + zone_width:
			pins_picked += 1
			_safe_toot("medalget")
			if pins_picked >= pins_total:
				active = false
				visible = false
				unlocked.emit()
			else:
				_randomize_zone()
				_update_labels()
		else:
			picks_left -= 1
			pins_picked = 0
			shake_timer = 0.25
			_safe_toot("ouch")
			if picks_left <= 0:
				active = false
				visible = false
				lock_failed.emit()
			else:
				_randomize_zone()
				_update_labels("SNAP! Pin slipped! (%d picks left)" % picks_left)
		get_viewport().set_input_as_handled()

func _safe_toot(snd: String) -> void:
	if has_node("/root/honker"):
		var h = get_node("/root/honker")
		if h.has_method("toot"):
			h.toot(snd)
