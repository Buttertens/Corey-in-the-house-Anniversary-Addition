extends Node2D

var vel := Vector2.ZERO
var damage := 1
var friendly := true
var life := 1.8
var radius := 9.0
var color := Color(0.75, 0.9, 1.0)
var director
var flower := false

func _enter_tree() -> void:
	director = get_tree().get_first_node_in_group("sacdirector")

func _process(delta: float) -> void:
	position += vel * delta
	if flower:
		rotation += 9.0 * delta
	life -= delta
	if life <= 0.0 or not director.arena.grow(30.0).has_point(position):
		queue_free()
		return
	for b in director.blockers():
		if (b.position - position).length() <= b.hit_radius + radius:
			queue_free()
			return
	if friendly:
		for t in director.targets():
			if (t.position - position).length() <= t.hit_radius + radius:
				t.takehit(damage, position)
				queue_free()
				return
	elif (director.corey_pos - position).length() <= director.corey_radius + radius:
		director.hurt_corey(damage)
		queue_free()

func _draw() -> void:
	if flower:
		for k in 6:
			var c := Vector2.from_angle(k * TAU / 6.0) * 7.0
			draw_circle(c, 5.5, Color(0.15, 0.05, 0.1))
		for k in 6:
			draw_circle(Vector2.from_angle(k * TAU / 6.0) * 7.0, 4.0, color)
		draw_circle(Vector2.ZERO, 4.5, Color(1.0, 0.85, 0.15))
		return
	draw_circle(Vector2.ZERO, radius, Color(0.1, 0.1, 0.15))
	draw_circle(Vector2.ZERO, radius - 2.5, color)
