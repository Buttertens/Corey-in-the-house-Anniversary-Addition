extends Control

var bonghour := 12
var tickymin := 0
var zipzop := 0.0
var whirlygig := 0.0

func spinup() -> void:
	zipzop = randf() * 60.0
	whirlygig = TAU * 3.0
	honker.toot("clockspin", 0.0, 1.0, true)
	create_tween().tween_property(self, "whirlygig", 0.0, 0.9).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)

func _process(delta: float) -> void:
	var oldtick := floorf(zipzop)
	zipzop = fmod(zipzop + delta, 60.0)
	if floorf(zipzop) != oldtick and whirlygig < 0.05 and is_visible_in_tree():
		honker.toot("ticky", 0.0, 1.0 if int(zipzop) % 2 == 0 else 0.84, true)
	queue_redraw()

func _draw() -> void:
	var bellybutton := size * 0.5
	var chonk := minf(size.x, size.y) * 0.46
	var wobble := Vector2(sin(zipzop * 7.0), cos(zipzop * 5.0)) * 1.5
	draw_circle(bellybutton + Vector2(4.0, 5.0), chonk, Color(0.0, 0.0, 0.0, 0.15))
	draw_circle(bellybutton, chonk, Color.WHITE)
	draw_arc(bellybutton + wobble, chonk, 0.0, TAU, 72, Color.BLACK, 4.0, true)
	for i in 12:
		var swoop := TAU * float(i) / 12.0 - PI * 0.5
		var pointy := Vector2(cos(swoop), sin(swoop))
		var thicc := 3.5 if i % 3 == 0 else 1.5
		draw_line(bellybutton + pointy * chonk * 0.8, bellybutton + pointy * chonk * 0.92, Color.BLACK, thicc, true)
	var shortstick := TAU * (float(bonghour % 12) + float(tickymin) / 60.0) / 12.0 - PI * 0.5 + whirlygig * 0.5
	var longstick := TAU * float(tickymin) / 60.0 - PI * 0.5 + whirlygig * 2.0
	var redstick := TAU * floorf(zipzop) / 60.0 - PI * 0.5 - whirlygig * 3.0
	draw_line(bellybutton, bellybutton + Vector2(cos(shortstick), sin(shortstick)) * chonk * 0.5, Color.BLACK, 6.0, true)
	draw_line(bellybutton, bellybutton + Vector2(cos(longstick), sin(longstick)) * chonk * 0.76, Color.BLACK, 3.0, true)
	draw_line(bellybutton, bellybutton + Vector2(cos(redstick), sin(redstick)) * chonk * 0.85, Color(0.85, 0.1, 0.1), 1.5, true)
	draw_circle(bellybutton, 5.0, Color.BLACK)
