extends Node2D

@export_enum("chase", "flutter", "spit", "spray", "monstro", "boomfly", "host", "flyhost", "block") var behavior := "chase"
@export var hp := 20
@export var speed := 70.0
@export var touch_damage := 1
@export var hit_radius := 28.0
@export var shoot_every := 2.2
@export var tear_speed := 210.0
@export var bobble := 0.0
@export var scale_effects := false
@export var hop_time := 0.8
@export var hop_height := 70.0
@export var wait_time := 1.0
@export var ring_tears := 10
@export var blood := Color(0.7, 0.05, 0.05)
@export var spray_gap_min := 0.03
@export var spray_gap_max := 0.16
@export var spray_burst_min := 0.4
@export var spray_burst_max := 1.5
@export var spray_rest_min := 0.3
@export var spray_rest_max := 1.4
@export var spray_cone := 0.9
@export var spray_speed_min := 110.0
@export var spray_speed_max := 300.0
@export var hide_radius := 280.0
@export var pop_delay := 0.4
@export var up_time := 1.0
@export var down_time := 3.0
@export var explode_count := 8
@export var pulse_speed := 7.0
@export var block_speed := 130.0

var alive := true
var push := Vector2.ZERO
var clock := randf() * 10.0
var shoot_clock := randf_range(0.5, 2.0)
var director
var base_scale := Vector2.ONE
var base_y := 0.0
var phase := "wait"
var phase_t := 1.0
var hop_from := Vector2.ZERO
var hop_to := Vector2.ZERO
var anim_hold := 0.0
var rage := false
var vulnerable := true
var hstate := "hidden"
var shot := false
var vel := Vector2.ZERO
var spray_clock := 0.0
var spraying := false
var spray_t := 0.5
var spray_base := 0.0
var pulse_k := 0.0
var max_hp := 1
@onready var spr = $Sprite

func _ready() -> void:
	base_scale = spr.scale
	max_hp = hp
	base_y = spr.position.y
	phase_t = randf_range(0.2, 1.0)
	if behavior == "block":
		vulnerable = false
	if behavior in ["host", "flyhost"]:
		vulnerable = false
		vel = Vector2.from_angle(randf() * TAU) * speed
		hstate = "hidden"
		phase_t = randf_range(0.3, 1.2)
	if behavior == "block":
		vel = Vector2(1, 1 if randf() < 0.5 else -1) * block_speed
		if randf() < 0.5:
			vel.x = -vel.x

func pulse(amount: float) -> void:
	pulse_k = amount

func ring(count: int, fast: float) -> void:
	for k in count:
		director.spawn_tear(position, Vector2.from_angle(k * TAU / count) * fast, 1, false, blood)

func host_tick(delta: float, to_cory: Vector2, dir: Vector2) -> void:
	phase_t -= delta
	var near := to_cory.length() <= hide_radius
	match hstate:
		"hidden":
			vulnerable = false
			clip("idle" if behavior == "flyhost" else "hide")
			if not near and phase_t <= 0.0:
				hstate = "rising"
				phase_t = pop_delay
				pulse(-0.2)
				if behavior == "host":
					clip("rise")
		"rising":
			if near:
				hstate = "hidden"
				phase_t = 0.5
			elif phase_t <= 0.0:
				hstate = "up"
				phase_t = up_time
				pulse(0.3)
				shot = false
				vulnerable = true
				clip("shoot" if behavior == "flyhost" else "up")
		"up":
			if not shot and phase_t < up_time - 0.4:
				shot = true
				director.spawn_tear(position, dir * tear_speed, 1, false, blood)
				pulse(0.35)
			if phase_t <= 0.0 or to_cory.length() < hide_radius * 0.6:
				hstate = "hidden"
				phase_t = down_time * randf_range(0.8, 1.2)
				vulnerable = false
				pulse(-0.15)

func shatter() -> void:
	alive = false
	honker.toot("boom", -10.0, 1.4)
	director.shake(0.35)
	for k in 8:
		var piece := ColorRect.new()
		piece.size = Vector2(12, 12)
		piece.position = Vector2(-6, -6)
		piece.color = Color(0.85, 0.85, 0.85)
		add_child(piece)
		var fly := create_tween().set_parallel()
		fly.tween_property(piece, "position", Vector2.from_angle(k * TAU / 8.0) * randf_range(50.0, 95.0), 0.5)
		fly.tween_property(piece, "modulate:a", 0.0, 0.5)
	spr.hide()
	get_tree().create_timer(0.6, false).timeout.connect(queue_free)

func clip(name: String, hold := 0.0) -> void:
	if spr.has_method("play") and anim_hold <= 0.0:
		spr.play(name)
		anim_hold = hold

func burst(count: int, aim: Vector2, spread: float, fast: float) -> void:
	for k in count:
		var a := aim.angle() + randf_range(-spread, spread)
		director.spawn_tear(position, Vector2.from_angle(a) * tear_speed * randf_range(0.6, fast), 1, false, blood)

func _enter_tree() -> void:
	director = get_tree().get_first_node_in_group("sacdirector")

func _process(delta: float) -> void:
	if not alive or not director:
		return
	clock += delta
	anim_hold -= delta
	var to_cory: Vector2 = director.corey_pos - position
	var dir := to_cory.normalized()
	var move := Vector2.ZERO
	match behavior:
		"chase":
			move = dir * speed
		"flutter":
			move = (dir + Vector2(sin(clock * 3.1), cos(clock * 2.3)) * 1.3).normalized() * speed
		"spit":
			if to_cory.length() > 260.0:
				move = dir * speed
			elif to_cory.length() < 180.0:
				move = -dir * speed
			shoot_clock -= delta
			if shoot_clock <= 0.0:
				shoot_clock = shoot_every
				pulse(0.3)
				director.spawn_tear(position, dir * tear_speed, 1, false, Color(0.7, 0.85, 0.35))
		"spray":
			move = dir * speed
			if fmod(clock, 0.7) < delta:
				pulse(0.12)
			if absf(dir.x) > absf(dir.y):
				clip("side")
				spr.flip_h = dir.x > 0.0
			else:
				clip("up" if dir.y < 0.0 else "down")
			spray_t -= delta
			if spray_t <= 0.0:
				spraying = not spraying
				if spraying:
					spray_t = randf_range(spray_burst_min, spray_burst_max)
					spray_base = randf() * TAU
					shoot_clock = 0.0
				else:
					spray_t = randf_range(spray_rest_min, spray_rest_max)
			if spraying:
				shoot_clock -= delta
				if shoot_clock <= 0.0:
					shoot_clock = randf_range(spray_gap_min, spray_gap_max)
					spray_base += randf_range(-0.25, 0.25)
					var a := spray_base + randf_range(-spray_cone, spray_cone)
					var sp := randf_range(spray_speed_min, spray_speed_max)
					director.spawn_tear(position + Vector2(0, -20), Vector2.from_angle(a) * sp, 1, false, blood, false, randf_range(0.5, 1.1), randf_range(5.0, 8.0))
		"boomfly":
			move = (dir + Vector2(sin(clock * 3.1), cos(clock * 2.3)) * 1.2).normalized() * speed
		"host":
			host_tick(delta, to_cory, dir)
		"flyhost":
			host_tick(delta, to_cory, dir)
			if vel == Vector2.ZERO:
				vel = Vector2.from_angle(randf() * TAU) * speed
			move = vel
			var r: Rect2 = director.arena
			if position.x <= r.position.x or position.x >= r.end.x:
				vel.x = -vel.x
			if position.y <= r.position.y or position.y >= r.end.y:
				vel.y = -vel.y
		"monstro":
			phase_t -= delta
			match phase:
				"wait":
					clip("idle")
					if phase_t <= 0.0:
						phase = "jump"
						phase_t = hop_time
						hop_from = position
						hop_to = (director.corey_pos).clamp(director.arena.position, director.arena.end)
						clip("jump")
				"jump":
					var u := 1.0 - phase_t / hop_time
					position = hop_from.lerp(hop_to, u)
					spr.position.y = base_y - sin(u * PI) * hop_height
					if phase_t <= 0.0:
						phase = "land"
						phase_t = 0.4
						spr.position.y = base_y
						clip("squash")
						director.shake(0.45)
						honker.toot("boom", -6.0)
						if (director.corey_pos - position).length() < hit_radius + director.corey_radius + 20.0:
							director.hurt_corey(1)
						pulse(0.4)
						burst(ring_tears + (4 if rage else 0), Vector2.RIGHT, PI, 1.0)
				"land":
					if phase_t <= 0.0:
						phase = "wait"
						phase_t = wait_time * (0.6 if rage else 1.0)
	position += (move + push) * delta
	push = push.move_toward(Vector2.ZERO, 600.0 * delta)
	position = position.clamp(director.arena.position, director.arena.end)
	pulse_k = move_toward(pulse_k, 0.0, delta * 1.6)
	spr.scale = base_scale * (1.0 + sin(clock * pulse_speed) * bobble + pulse_k) if scale_effects else base_scale
	if behavior == "block":
		return
	if behavior != "monstro" or phase != "jump":
		if to_cory.length() < hit_radius + director.corey_radius:
			director.hurt_corey(touch_damage)

func takehit(amount: int, from: Vector2) -> void:
	if not alive:
		return
	if not vulnerable:
		spr.modulate = Color(1.6, 1.6, 1.6)
		create_tween().tween_property(spr, "modulate", Color.WHITE, 0.15)
		honker.toot("bubble", -12.0, 0.7)
		return
	hp -= amount
	push = (position - from).normalized() * 260.0
	pulse(-0.25)
	spr.modulate = Color(1, 0.3, 0.3)
	create_tween().tween_property(spr, "modulate", Color.WHITE, 0.2)
	if behavior == "monstro" and hp < max_hp * 0.5 and not rage:
		rage = true
		spr.self_modulate = Color(1.0, 0.75, 0.75)
	if hp <= 0:
		alive = false
		honker.toot("flop", -6.0)
		if behavior == "boomfly":
			ring(explode_count, 230.0)
			director.shake(0.3)
			honker.toot("boom", -8.0)
			if (director.corey_pos - position).length() < 90.0 + director.corey_radius:
				director.hurt_corey(1)
		var pop := create_tween()
		pop.tween_property(self, "scale", Vector2(1.4, 0.1), 0.15)
		pop.tween_callback(queue_free)
