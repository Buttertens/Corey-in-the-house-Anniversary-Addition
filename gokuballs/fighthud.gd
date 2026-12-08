extends Control

var bossname := ""
var bossmax := 1.0
var bosshp := 1.0
var bosslag := 1.0
var bossshow := 0.0
var bosswant := false
var guts := 0.0
var mehshow := 0.0
var mehwant := false
var squonk := 0.0
var flinchy := 0.0
var biggy := ""
var smally := ""
var bigclock := -1.0
var bigspot := 0.3
var biglong := 2.0
var bigpaint := Color.WHITE
var bosspaint := Color.WHITE
var mugs := {
	"JUICEWRLD": [[load("res://bigface1.png"), 0.8]],
	"JUICEWRLD & XXXTENTACION": [[load("res://bigface1.png"), 0.8], [load("res://bigface2.png"), 0.5]],
	"TRIPPIE REDD": [[load("res://bigface3.png"), 0.45]],
}
var hinty := ""
var hintclock := 0.0
var scrawl: Font = load("res://chickenscratch.ttf")
var hpstick: Control
var cookedness := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hpstick = Control.new()
	hpstick.set_script(load("res://healthbar.gd"))
	add_child(hpstick)
	hpstick.chunkies = 6
	hpstick.hpgoo = 6

func titlecard(big: String, small: String, crayon: Color, howlong := 2.2, where := 0.3) -> void:
	bigspot = where
	biggy = big
	smally = small
	bigpaint = crayon
	biglong = howlong
	bigclock = 0.0

func hint(sayso: String, howlong: float) -> void:
	hinty = sayso
	hintclock = howlong

func bossbar(who: String, hp: float) -> void:
	bossname = who
	bosspaint = bigpaint if who != "TRIPPIE REDD" else Color(1.0, 0.85, 0.1)
	bossmax = hp
	bosshp = hp
	bosslag = 0.0
	bosswant = true

func _process(delta: float) -> void:
	squonk += delta
	bosslag = move_toward(bosslag, bosshp, bossmax * delta * (0.9 if bosslag < bosshp else 0.35))
	bossshow = move_toward(bossshow, 1.0 if bosswant else 0.0, delta * 3.0)
	mehshow = move_toward(mehshow, 1.0 if mehwant else 0.0, delta * 3.0)
	flinchy = maxf(0.0, flinchy - delta * 4.0)
	hintclock -= delta
	if bigclock >= 0.0:
		bigclock += delta
		if bigclock > biglong:
			bigclock = -1.0
	var u := size.y / 648.0
	hpstick.visible = mehshow > 0.01
	hpstick.size = Vector2(250.0, 34.0) * u
	hpstick.position = Vector2(34.0 * u - (1.0 - mehshow) * 340.0 * u, size.y - 62.0 * u) + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * flinchy * 12.0 * u
	queue_redraw()

func wordy(where: Vector2, sayso: String, big: int, crayon: Color, middle := true) -> void:
	var wide := scrawl.get_string_size(sayso, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x
	var at := where - Vector2(wide * 0.5 if middle else 0.0, 0.0)
	draw_string(scrawl, at, sayso, HORIZONTAL_ALIGNMENT_LEFT, -1, big, crayon)

func wobblybox(r: Rect2, crayon: Color, thick: float, seedy: int) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = int(squonk * 7.0) * 13 + seedy
	var dots := PackedVector2Array()
	for c in [r.position, r.position + Vector2(r.size.x * 0.5, 0.0), r.position + Vector2(r.size.x, 0.0), r.end, r.position + Vector2(r.size.x * 0.5, r.size.y), r.position + Vector2(0.0, r.size.y), r.position]:
		dots.append(c + Vector2(g.randf_range(-2.0, 2.0), g.randf_range(-2.0, 2.0)))
	dots[6] = dots[0]
	draw_polyline(dots, crayon, thick, true)

func _draw() -> void:
	if size.y < 50.0:
		return
	var u := size.y / 648.0
	if bossshow > 0.01:
		var wide := size.x * 0.5
		var top := 46.0 * u - (1.0 - bossshow) * 110.0 * u
		var r := Rect2(size.x * 0.5 - wide * 0.5, top, wide, 22.0 * u)
		draw_rect(r.grow(4.0 * u), Color(0.0, 0.0, 0.0, 0.75))
		draw_rect(Rect2(r.position, Vector2(wide * clampf(bosslag / bossmax, 0.0, 1.0), r.size.y)), Color(1.0, 0.85, 0.3))
		var goo := Rect2(r.position, Vector2(wide * clampf(minf(bosshp, bosslag) / bossmax, 0.0, 1.0), r.size.y))
		draw_rect(goo, Color(0.88, 0.1, 0.16))
		draw_rect(Rect2(goo.position, Vector2(goo.size.x, goo.size.y * 0.35)), Color(1.0, 1.0, 1.0, 0.25))
		wobblybox(r.grow(3.0 * u), Color.WHITE, 3.0 * u, 5)
		wordy(Vector2(size.x * 0.5, top - 9.0 * u), bossname, int(30.0 * u), bosspaint, true)
	if mehshow > 0.01:
		var left := 34.0 * u - (1.0 - mehshow) * 340.0 * u
		wordy(Vector2(left, size.y - 70.0 * u), "Health", int(26.0 * u), Color(0.2, 0.9, 0.3), false)
		var v := Rect2(left, size.y - 22.0 * u, 250.0 * u, 11.0 * u)
		draw_rect(v, Color(0.0, 0.0, 0.0, 0.7))
		var full := guts >= 1.0
		var glow := Color(0.3, 0.62, 1.0) if not full else Color.from_hsv(0.13, 0.6 + 0.3 * sin(squonk * 10.0), 1.0)
		draw_rect(Rect2(v.position, Vector2(v.size.x * clampf(guts, 0.0, 1.0), v.size.y)), glow)
		wobblybox(v, Color.WHITE, 2.0 * u, 9)
	if hintclock > 0.0:
		var rows := hinty.split("\n")
		for i in rows.size():
			wordy(Vector2(size.x * 0.6, size.y - (30.0 + 32.0 * (rows.size() - 1 - i)) * u), rows[i], int(26.0 * u), Color(1.0, 1.0, 1.0, minf(1.0, hintclock * 2.0)), true)
	if bigclock >= 0.0:
		var inny := 1.0 - pow(1.0 - clampf(bigclock / 0.22, 0.0, 1.0), 3.0)
		var outy := pow(clampf((bigclock - biglong + 0.22) / 0.22, 0.0, 1.0), 3.0)
		var scoot := (outy - 1.0 + inny) * size.x
		var faces: Array = mugs.get(biggy, [])
		var tall := size.y * (0.4 if faces.size() > 0 else 0.0)
		var top := clampf(size.y * bigspot - tall * 0.5, 0.0, size.y - tall)
		var wide := size.x / maxf(1.0, faces.size())
		for i in faces.size():
			var pic: Texture2D = faces[i][0]
			var full := pic.get_size()
			var bite := Vector2(full.x, full.x * tall / wide)
			if bite.y > full.y:
				bite = Vector2(full.y * wide / tall, full.y)
			draw_texture_rect_region(pic, Rect2(scoot + wide * i, top, wide, tall), Rect2((full - bite) * Vector2(0.5, faces[i][1]), bite))
		wordy(Vector2(size.x * 0.5 + scoot, top + tall - 20.0 * u if tall > 0.0 else size.y * bigspot), biggy, int(84.0 * u), bigpaint)
		if smally != "":
			wordy(Vector2(size.x * 0.5 + scoot, size.y * bigspot + 36.0 * u), smally, int(28.0 * u), bigpaint)
	if cookedness > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.0, 0.0, 0.72 * cookedness))
		wordy(Vector2(size.x * 0.5, size.y * 0.47), "COREY GOT COOKED", int(76.0 * u), Color(1.0, 0.2, 0.15, cookedness), true)
		wordy(Vector2(size.x * 0.5, size.y * 0.58 + sin(squonk * 5.0) * 3.0 * u), "press 7 to respawn", int(32.0 * u), Color(1.0, 0.85, 0.1, cookedness), true)