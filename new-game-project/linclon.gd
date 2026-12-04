extends CharacterBody3D

enum Phase { IDLE, ADVANCE_HOP, TRIPLE_POUND, MONOLITH_SLAM }

var current_phase: Phase = Phase.IDLE
var hop_speed := 5.5
var turn_speed := 6.0
var gravity := 24.0
var hp := 100
var knockback := Vector3.ZERO
var basecolor := preload("res://Textures/Linclon.tres")
var target: Node3D
var base_mesh_pos := Vector3.ZERO

# Phase & Cooldown management
var phase_timer := 0.5
var attack_range := 9.0

# Jump and stomp settings
var jump_force := 9.5
var has_jumped := false
var was_on_floor := false
var stomp_radius := 2.5
var stomp_damage := 15
var hops_remaining := 0

@onready var mesh: MeshInstance3D = $mesh
@onready var hplabel: Label3D = $hplabel

func _ready() -> void:
	target = get_tree().get_first_node_in_group("gokuballs")
	hplabel.text = "hp %d" % hp
	base_mesh_pos = mesh.position # Preserves your exact editor offset

func _physics_process(delta: float) -> void:
	var dir := Vector3.ZERO
	var dist := INF

	if is_instance_valid(target):
		var to_target := target.global_position - global_position
		to_target.y = 0.0
		dist = to_target.length()
		if dist > 0.1:
			dir = to_target.normalized()

	# Heavy stone rotation toward the player
	if dir != Vector3.ZERO and (is_on_floor() or velocity.y > 0.0):
		var target_angle := atan2(-dir.x, -dir.z)
		rotation.y = lerp_angle(rotation.y, target_angle, turn_speed * delta)

	# Gravity (always apply downward force so CharacterBody3D stays snapped to the floor)
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = -0.1

	# --- STATUE JUMP PHASES ---
	match current_phase:
		Phase.IDLE:
			_process_idle(delta, dist)
		Phase.ADVANCE_HOP:
			_process_advance_hop(delta, dir)
		Phase.TRIPLE_POUND:
			_process_triple_pound(delta, dir)
		Phase.MONOLITH_SLAM:
			_process_monolith_slam(delta, dir)

	# Apply knockback
	if knockback.length() > 0.1:
		velocity.x += knockback.x
		velocity.z += knockback.z
		knockback = knockback.move_toward(Vector3.ZERO, 50.0 * delta)

	was_on_floor = is_on_floor()
	move_and_slide()

# --- PHASE LOGIC ---

func _process_idle(delta: float, dist: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 40.0 * delta)
	velocity.z = move_toward(velocity.z, 0.0, 40.0 * delta)

	phase_timer -= delta
	if phase_timer <= 0.0 and is_on_floor() and dist < INF:
		_choose_next_jump(dist)

func _choose_next_jump(dist: float) -> void:
	has_jumped = false

	if dist > attack_range:
		current_phase = Phase.ADVANCE_HOP
		phase_timer = 0.25
		_windup_tilt(-0.2)
		return

	var roll := randf()
	if roll < 0.45:
		current_phase = Phase.ADVANCE_HOP
		phase_timer = 0.25
		_windup_tilt(-0.2)
	elif roll < 0.80:
		current_phase = Phase.TRIPLE_POUND
		hops_remaining = 3
		phase_timer = 0.15
		_windup_tilt(-0.15)
	else:
		current_phase = Phase.MONOLITH_SLAM
		phase_timer = 0.65
		_windup_tilt(-0.35)

func _process_advance_hop(delta: float, dir: Vector3) -> void:
	if not has_jumped:
		velocity.x = 0.0
		velocity.z = 0.0
		phase_timer -= delta

		if phase_timer <= 0.0 and is_on_floor():
			velocity.y = jump_force
			velocity.x = dir.x * hop_speed
			velocity.z = dir.z * hop_speed
			has_jumped = true
			_windup_tilt(0.15)
	else:
		velocity.x = lerp(velocity.x, dir.x * hop_speed, 3.0 * delta)
		velocity.z = lerp(velocity.z, dir.z * hop_speed, 3.0 * delta)

		if is_on_floor() and not was_on_floor:
			_do_stomp(stomp_radius, stomp_damage)
			phase_timer = 0.55
			current_phase = Phase.IDLE

func _process_triple_pound(delta: float, dir: Vector3) -> void:
	if not has_jumped:
		velocity.x = 0.0
		velocity.z = 0.0
		phase_timer -= delta

		if phase_timer <= 0.0 and is_on_floor():
			velocity.y = jump_force * 0.7
			velocity.x = dir.x * hop_speed * 1.25
			velocity.z = dir.z * hop_speed * 1.25
			has_jumped = true
			_windup_tilt(0.2)
	else:
		velocity.x = lerp(velocity.x, dir.x * hop_speed * 1.1, 4.0 * delta)
		velocity.z = lerp(velocity.z, dir.z * hop_speed * 1.1, 4.0 * delta)

		if is_on_floor() and not was_on_floor:
			_do_stomp(stomp_radius * 0.8, int(stomp_damage * 0.7))
			hops_remaining -= 1
			if hops_remaining > 0:
				has_jumped = false
				phase_timer = 0.12
			else:
				phase_timer = 0.9
				current_phase = Phase.IDLE

func _process_monolith_slam(delta: float, dir: Vector3) -> void:
	if not has_jumped:
		velocity.x = 0.0
		velocity.z = 0.0
		phase_timer -= delta

		if phase_timer <= 0.0 and is_on_floor():
			velocity.y = jump_force * 1.65
			velocity.x = dir.x * hop_speed * 1.15
			velocity.z = dir.z * hop_speed * 1.15
			has_jumped = true
			_windup_tilt(0.25)
	else:
		velocity.x = lerp(velocity.x, dir.x * hop_speed, 3.5 * delta)
		velocity.z = lerp(velocity.z, dir.z * hop_speed, 3.5 * delta)

		if is_on_floor() and not was_on_floor:
			_do_stomp(stomp_radius * 1.7, int(stomp_damage * 1.8))
			phase_timer = 1.2
			current_phase = Phase.IDLE

# --- RIGID STATUE JUICE / HELPERS ---

func _windup_tilt(pitch_angle: float) -> void:
	var tween := create_tween()
	tween.tween_property(mesh, "rotation:x", pitch_angle, 0.12)
	tween.tween_property(mesh, "rotation:x", 0.0, 0.2)

func _do_stomp(radius: float, damage: int) -> void:
	# Lateral stone shudder ONLY—never dips below floor level
	mesh.rotation.x = 0.0
	var tween := create_tween()
	tween.tween_property(mesh, "position:x", base_mesh_pos.x + 0.12, 0.04)
	tween.tween_property(mesh, "position:x", base_mesh_pos.x - 0.12, 0.04)
	tween.tween_property(mesh, "position:x", base_mesh_pos.x + 0.06, 0.03)
	tween.tween_property(mesh, "position", base_mesh_pos, 0.05)

	$CPUParticles3D.emitting = true
	if is_instance_valid(target):
		var dist := global_position.distance_to(target.global_position)
		if dist <= radius and target.has_method("takehit"):
			target.takehit(damage, global_position)

func takehit(amount: int, source: Vector3) -> void:
	hp -= amount
	hplabel.text = "hp %d" % max(hp, 0)
	var push := global_position - source
	push.y = 0.0
	knockback = push.normalized() * 8.0
	var mat := mesh.material_override as StandardMaterial3D
	mat.albedo_color = Color.WHITE
	create_tween().tween_property(mat, "albedo_color", basecolor, 0.15)
	if hp <= 0:
		queue_free()
