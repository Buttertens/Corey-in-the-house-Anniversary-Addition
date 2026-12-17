extends PanelContainer

signal finished

@export var chars_per_second := 44.0
@export var hold_duration := 4.0

var _full_text := ""
var _visible_chars := 0.0
var _revealing := false
var _hold_timer := 0.0
var _tick_accum := 0.0

@onready var speaker_label: Label = $margin/vbox/speaker_label
@onready var body_label: Label = $margin/vbox/body_label

func _ready() -> void:
	visible = false
	if body_label:
		body_label.text = ""

func say(speaker: String, line: String, speaker_color: Color = Color(1.0, 0.86, 0.25, 1.0), custom_hold: float = -1.0, toot_sound: String = "") -> void:
	_full_text = line
	_visible_chars = 0.0
	_revealing = true
	_tick_accum = 0.0
	_hold_timer = custom_hold if custom_hold > 0.0 else hold_duration
	if speaker_label:
		speaker_label.text = speaker
		speaker_label.add_theme_color_override("font_color", speaker_color)
	if body_label:
		body_label.text = ""
	visible = true
	modulate = Color(1.0, 1.0, 1.0, 1.0)
	if toot_sound != "":
		_safe_toot(toot_sound)

func hide_bubble() -> void:
	_revealing = false
	_hold_timer = 0.0
	visible = false
	finished.emit()

func _process(delta: float) -> void:
	if not visible:
		return
	if _revealing:
		_visible_chars += chars_per_second * delta
		_tick_accum += delta
		var count := mini(int(_visible_chars), _full_text.length())
		if body_label:
			body_label.text = _full_text.substr(0, count)
		if _tick_accum >= 0.09:
			_tick_accum = 0.0
			_safe_toot("blip")
		if count >= _full_text.length():
			_revealing = false
	else:
		_hold_timer -= delta
		if _hold_timer <= 0.0:
			var tw := create_tween()
			tw.tween_property(self, "modulate:a", 0.0, 0.35)
			tw.tween_callback(func():
				visible = false
				modulate.a = 1.0
				finished.emit()
			)

func _safe_toot(snd: String) -> void:
	if has_node("/root/honker"):
		var h = get_node("/root/honker")
		if h.has_method("toot"):
			h.toot(snd)
