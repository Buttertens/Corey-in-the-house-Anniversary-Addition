extends Control

@export var tailside := 0.18
var sploosh := 0.0
var wobbleseed := 0
var lumpies: Array[float] = []

func _ready() -> void:
	for i in 9:
		lumpies.append(randf_range(-1.0, 1.0))

func _process(delta: float) -> void:
	sploosh += delta
	var boilframe := int(sploosh * 7.0)
	if boilframe != wobbleseed:
		wobbleseed = boilframe
		queue_redraw()

func blobpoints(jitter: float, shoveout: float, saltyness: int) -> PackedVector2Array:
	var gremlin := RandomNumberGenerator.new()
	gremlin.seed = wobbleseed * 31 + saltyness
	var middy := size * 0.5
	var halfsies := size * 0.5 + Vector2(shoveout, shoveout)
	var dots := PackedVector2Array()
	for i in 72:
		var swoop := TAU * float(i) / 72.0
		var cosy := cos(swoop)
		var siny := sin(swoop)
		var squircle := Vector2(signf(cosy) * pow(absf(cosy), 0.42), signf(siny) * pow(absf(siny), 0.42))
		var lumpo := 0.0
		for k in lumpies.size():
			lumpo += sin(swoop * float(k + 2) + lumpies[k] * 3.0) * lumpies[k] * 0.022
		dots.append(middy + squircle * halfsies * (1.0 + lumpo) + Vector2(gremlin.randf_range(-jitter, jitter), gremlin.randf_range(-jitter, jitter)))
	return dots

func _draw() -> void:
	if lumpies.is_empty() or size.x < 80.0 or size.y < 40.0:
		return
	var goop := blobpoints(0.0, 0.0, 1)
	if Geometry2D.triangulate_polygon(goop).is_empty():
		return
	draw_colored_polygon(goop, Color.WHITE)
	var scribble := blobpoints(2.2, 1.5, 2)
	scribble.append(scribble[0])
	draw_polyline(scribble, Color.BLACK, 3.0, true)
	var scribble2 := blobpoints(2.6, -1.0, 3)
	for i in range(0, scribble2.size() - 1, 2):
		if i % 10 < 6:
			draw_line(scribble2[i], scribble2[i + 1], Color(0.0, 0.0, 0.0, 0.7), 1.6, true)
	var gremlin := RandomNumberGenerator.new()
	gremlin.seed = wobbleseed * 31 + 4
	var tailx := size.x * tailside
	var lefty := Vector2(tailx - 16.0, size.y - 6.0)
	var righty := Vector2(tailx + 18.0, size.y - 6.0)
	var pokey := Vector2(tailx - 8.0 + gremlin.randf_range(-2.0, 2.0), size.y + 36.0 + gremlin.randf_range(-2.0, 2.0))
	draw_colored_polygon(PackedVector2Array([lefty, righty, pokey]), Color.WHITE)
	draw_line(lefty + Vector2(0.0, 5.0), pokey, Color.BLACK, 3.0, true)
	draw_line(righty + Vector2(0.0, 5.0), pokey, Color.BLACK, 3.0, true)
