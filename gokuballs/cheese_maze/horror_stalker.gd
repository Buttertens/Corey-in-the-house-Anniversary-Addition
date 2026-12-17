extends CharacterBody3D

@export var enemy_name := "Scary Cow"
@export var patrol_points: Array[Vector3] = []
@export var patrol_speed := 2.6
@export var chase_speed := 5.2
@export var detect_range := 12.5
@export var catch_distance := 1.7

enum State { PATROL, CHASE, STUNNED }

var state: State = State.PATROL
var patrol_idx := 0
var stun_timer := 0.0
var player: Node3D = null

func _ready() -> void:
	player = get_tree().current_scene.get_node_or_null("fps_player")

func _has_line_of_sight() -> bool:
	if player == null:
		return false
	var from_pos := global_position + Vector3(0, 0.85, 0)
	var to_pos := player.global_position + Vector3(0, 0.65, 0)
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from_pos, to_pos)
	query.exclude = [self]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return true
	return hit.get("collider") == player

func _physics_process(delta: float) -> void:
	if player == null:
		return

	if state == State.STUNNED:
		stun_timer -= delta
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		if stun_timer <= 0.0:
			state = State.PATROL
		return

	var dist := global_position.distance_to(player.global_position)
	var sees_player := dist < detect_range and _has_line_of_sight()

	if sees_player:
		if state != State.CHASE:
			_safe_toot("alert")
		state = State.CHASE
	elif state == State.CHASE and dist > detect_range * 1.4:
		state = State.PATROL

	var target := global_position
	var spd := patrol_speed

	if state == State.CHASE:
		target = player.global_position
		spd = chase_speed
		if dist < catch_distance:
			state = State.STUNNED
			stun_timer = 2.8
			var root := get_tree().current_scene
			if root and root.has_method("trigger_jumpscare_reset"):
				root.trigger_jumpscare_reset(enemy_name)
			return
	elif patrol_points.size() > 0:
		target = patrol_points[patrol_idx]
		if global_position.distance_to(target) < 1.3:
			patrol_idx = (patrol_idx + 1) % patrol_points.size()

	var dir := target - global_position
	dir.y = 0.0
	if dir.length() > 0.1:
		dir = dir.normalized()
		velocity.x = dir.x * spd
		velocity.z = dir.z * spd
		look_at(global_position + dir, Vector3.UP)
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	velocity.y = 0.0
	move_and_slide()

func _safe_toot(snd: String) -> void:
	if has_node("/root/honker"):
		var h = get_node("/root/honker")
		if h.has_method("toot"):
			h.toot(snd)
