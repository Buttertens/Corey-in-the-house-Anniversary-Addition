extends Node2D

@export var follow_distance := 75.0
@export var follow_speed := 3.5
@export var fire_every := 0.7
@export var tear_damage := 3
@export var tear_speed := 430.0
@export var shoot_range := 460.0
@export var walk_fps := 8.0
@export var bob := 2.0
@export var body_sway := 0.14

var director
var cooldown := 0.0
var clock := 0.0
var walk_clock := 0.0
var squashed := false
var facing := Vector2.DOWN
var follow_enabled := true
var flash := 0.0
var last_pos := Vector2.ZERO
var moving := false
var thumbs_up := false
@onready var head: Sprite2D = $Head
@onready var body: Sprite2D = $Body
@onready var thumb: Sprite2D = $ThumbsUp

func _enter_tree() -> void:
	director = get_tree().get_first_node_in_group("sacdirector")

func thumbs(on: bool) -> void:
	thumbs_up = on
	thumb.visible = on
	head.visible = not on
	body.visible = not on

func face(dir: Vector2) -> void:
	facing = dir
	var row := 0
	if absf(dir.x) > absf(dir.y):
		row = 1 if dir.x < 0.0 else 2
	elif dir.y < 0.0:
		row = 3
	var col := 0
	if flash > 0.0:
		col = 1
	elif moving:
		col = [0, 1, 2, 1][int(walk_clock) % 4]
	head.frame = row * 3 + col

func _process(delta: float) -> void:
	if squashed or not director:
		return
	clock += delta
	flash -= delta
	cooldown -= delta
	if follow_enabled:
		var back: Vector2 = -director.corey_facing * follow_distance
		var goal: Vector2 = (director.corey_pos + back).clamp(director.arena.position, director.arena.end)
		position = position.lerp(goal, 1.0 - exp(-follow_speed * delta))
	var step := position - last_pos
	last_pos = position
	moving = step.length() / maxf(delta, 0.0001) > 12.0
	if moving:
		walk_clock += delta * walk_fps
	else:
		walk_clock = 0.0
	head.position.y = -14.0 + (sin(walk_clock * PI) * bob if moving else 0.0)
	body.rotation = sin(walk_clock * PI) * body_sway if moving else 0.0
	body.position.y = 14.0 + (absf(sin(walk_clock * PI)) * -2.0 if moving else 0.0)
	var target: Node2D = null
	var best := shoot_range
	for t in director.targets():
		var d: float = (t.position - position).length()
		if d < best:
			best = d
			target = t
	if target and director.state in ["fight", "boss"]:
		var aim := (target.position - position).normalized()
		face(aim)
		if cooldown <= 0.0:
			cooldown = fire_every
			flash = 0.12
			director.spawn_tear(position + Vector2(0, -10), aim * tear_speed, tear_damage, true, Color(0.75, 0.9, 1.0))
	else:
		if moving:
			facing = step.normalized()
		face(facing)

func squash() -> void:
	squashed = true
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.7, 0.12), 0.12)
