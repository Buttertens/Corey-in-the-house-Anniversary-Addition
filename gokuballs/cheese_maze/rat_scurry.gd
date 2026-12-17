extends Node3D

@export var move_radius := 5.0
@export var speed := 4.2

var origin := Vector3.ZERO
var target := Vector3.ZERO

func _ready() -> void:
	origin = global_position
	_pick_new_target()

func _pick_new_target() -> void:
	target = origin + Vector3(randf_range(-move_radius, move_radius), 0.0, randf_range(-move_radius, move_radius))

func _process(delta: float) -> void:
	var dir := target - global_position
	dir.y = 0.0
	if dir.length() < 0.25:
		_pick_new_target()
		return
	dir = dir.normalized()
	global_position += dir * speed * delta
	look_at(global_position + dir, Vector3.UP)
