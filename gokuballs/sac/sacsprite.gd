extends Sprite2D

## clip name -> list of Rect2 frames cut from the sheet
@export var clips := {}
@export var fps := 8.0
## Frames of different heights stand on the same line
@export var foot_align := false

var clip := ""
var clock := 0.0
var rects: Array = []

func _ready() -> void:
	region_enabled = true
	if clips.size() > 0:
		play(clips.keys()[0], true)

func play(name: String, restart := false) -> void:
	if name == clip and not restart:
		return
	if not clips.has(name):
		return
	clip = name
	rects = clips[name]
	clock = 0.0
	show_frame(0)

func show_frame(i: int) -> void:
	var r: Rect2 = rects[i]
	region_rect = r
	if foot_align:
		offset.y = -r.size.y * 0.5

func _process(delta: float) -> void:
	if rects.size() > 1:
		clock += delta * fps
		show_frame(int(clock) % rects.size())
