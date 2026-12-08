extends CharacterBody3D

signal boss_phase_changed(new_phase_number: int)
signal boss_hp_changed(current_hp: int, max_hp: int)
signal boss_defeated()

enum MoveState { IDLE, ADVANCE_HOP, TRIPLE_POUND, MONOLITH_SLAM }

@export var max_hp := 300
var hp := 300
var boss_phase := 1

var current_move: MoveState = MoveState.IDLE
var hop_speed := 5.5
var turn_speed := 6.0
var gravity := 24.0
var max_fall_speed := 28.0
var knockback := Vector3.ZERO
var knockback_force := 6.0
@export var body_radius_bonus := 3.2

var basecolor: Color = Color(0.85, 0.15, 0.2)
@export var target: Node3D
var base_mesh_pos := Vector3.ZERO

# Phase & Cooldown management
var phase_timer := 0.5
var attack_range := 11.5

# Jump and stomp settings
var jump_force := 9.5
var has_jumped := false
var was_on_floor := false
var stomp_radius := 4.2
var stomp_damage := 15
var hops_remaining := 0

# Controlled by the root scene script (no camera touching inside Lincoln!)
var fight_started := false

# Optional HUD nodes (if not driven by root scene signals)
@export var health_bar_path: NodePath
@export var boss_hud_path: NodePath
var _health_bar: Range = null
var _boss_hud: CanvasItem = null

var _last_cory_kick_ticket := -1
var _cory_swing_timer := 0.0

@onready var mesh: MeshInstance3D = $mesh
@onready var hplabel: Label3D = get_node_or_null("hplabel")
@onready var stomp_particles: CPUParticles3D = get_node_or_null("CPUParticles3D")
@onready var burst_particles: CPUParticles3D = get_node_or_null("BurstParticles3D")
@onready var hit_particles: CPUParticles3D = get_node_or_null("HitParticles3D")

func _ready() -> void:
	add_to_group("evildude")
	hp = max_hp

	# Prevent floor tunneling on high-speed Monolith Slams
	floor_snap_length = 0.5
	floor_max_angle = deg_to_rad(50.0)
	safe_margin = 0.08

	if target == null:
		target = get_tree().get_first_node_in_group("gokuballs")
	if target == null:
		target = get_tree().get_first_node_in_group("player")
	if target == null and get_parent() != null:
		target = get_parent().get_node_or_null("cory")

	var res = load("res://Textures/Linclon.tres")
	if res is Color:
		basecolor = res
	elif res is StandardMaterial3D:
		basecolor = res.albedo_color

	if mesh != null:
		base_mesh_pos = mesh.position
		if mesh.material_override == null and mesh.get_active_material(0) != null:
			mesh.material_override = mesh.get_active_material(0).duplicate()

	if health_bar_path != NodePath():
		_health_bar = get_node_or_null(health_bar_path) as Range
	if _health_bar == null:
		_health_bar = get_tree().get_first_node_in_group("boss_health_bar") as Range

	if boss_hud_path != NodePath():
		_boss_hud = get_node_or_null(boss_hud_path) as CanvasItem
	if _boss_hud == null:
		_boss_hud = get_tree().get_first_node_in_group("boss_hud") as CanvasItem

	_setup_particle_bursts()
	_snap_above_floor()
	_update_health_ui()

func _setup_particle_bursts() -> void:
	for emitter in [stomp_particles, burst_particles, hit_particles]:
		if emitter != null:
			emitter.one_shot = true
			emitter.emitting = false

# Raycasts downward on spawn/fall recovery so a 5x collider never starts embedded in the floor
func _snap_above_floor() -> void:
	var space := get_world_3d().direct_space_state
	if space == null:
		return
	var query := PhysicsRayQueryParameters3D.create(
		global_position + Vector3.UP * 8.0,
		global_position + Vector3.DOWN * 20.0,
		collision_mask,
		[get_rid()]
	)
	var hit := space.intersect_ray(query)
	if not hit.is_empty():
		var floor_y: float = hit.position.y
		if global_position.y < floor_y + 0.05:
			global_position.y = floor_y + 0.05
			velocity.y = 0.0

func _physics_process(delta: float) -> void:
	# Failsafe: if Lincoln ever clips below the arena floor, recover cleanly onto the floor
	if global_position.y < -5.0:
		_snap_above_floor()

	if not is_on_floor():
		velocity.y = maxf(velocity.y - gravity * delta, -max_fall_speed)
	elif velocity.y < 0.0:
		velocity.y = 0.0

	if not fight_started:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	_check_cory_extended_kick(delta)

	var dir := Vector3.ZERO
	var dist := INF

	if is_instance_valid(target):
		var to_target := target.global_position - global_position
		to_target.y = 0.0
		dist = to_target.length()
		if dist > 0.1:
			dir = to_target.normalized()

	if dir != Vector3.ZERO and (is_on_floor() or velocity.y > 0.0):
		var target_angle := atan2(-dir.x, -dir.z)
		rotation.y = lerp_angle(rotation.y, target_angle, turn_speed * delta)

	match current_move:
		MoveState.IDLE:
			_process_idle(delta, dist)
		MoveState.ADVANCE_HOP:
			_process_advance_hop(delta, dir)
		MoveState.TRIPLE_POUND:
			_process_triple_pound(delta, dir)
		MoveState.MONOLITH_SLAM:
			_process_monolith_slam(delta, dir)

	if knockback.length() > 0.1:
		velocity.x += knockback.x
		velocity.z += knockback.z
		knockback = knockback.move_toward(Vector3.ZERO, 55.0 * delta)

	was_on_floor = is_on_floor()
	move_and_slide()

func _check_cory_extended_kick(delta: float) -> void:
	if not is_instance_valid(target):
		return
	if not ("yeetin" in target and "kickticket" in target):
		return

	if target.yeetin and target.kickticket != _last_cory_kick_ticket:
		_last_cory_kick_ticket = target.kickticket
		_cory_swing_timer = float(target.wompwomp) if "wompwomp" in target else 0.63

	if _cory_swing_timer > 0.0:
		_cory_swing_timer -= delta
		if _cory_swing_timer <= 0.0 and target.yeetin and target.kickticket == _last_cory_kick_ticket:
			var dist := global_position.distance_to(target.global_position)
			var base_reach: float = float(target.bonkzone) if "bonkzone" in target else 2.6
			if dist > base_reach and dist <= base_reach + body_radius_bonus:
				var dmg: int = int(target.ouchie) if "ouchie" in target else 10
				takehit(dmg, target.global_position)
				if "bailout" in target:
					target.bailout = true

# --- PHASE & MOVE LOGIC ---

func _get_phase_speed_mult() -> float:
	match boss_phase:
		2: return 1.2
		3: return 1.42
		_: return 1.0

func _get_phase_cooldown_mult() -> float:
	match boss_phase:
		2: return 0.75
		3: return 0.52
		_: return 1.0

func _process_idle(delta: float, dist: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0

	phase_timer -= delta
	if phase_timer <= 0.0 and is_on_floor() and dist < INF:
		_choose_next_jump(dist)

func _choose_next_jump(dist: float) -> void:
	has_jumped = false
	var cd_mult := _get_phase_cooldown_mult()

	if dist > attack_range:
		current_move = MoveState.ADVANCE_HOP
		phase_timer = 0.22 * cd_mult
		_windup_tilt(-0.2)
		return

	var roll := randf()
	if boss_phase == 1:
		if roll < 0.45:
			current_move = MoveState.ADVANCE_HOP
			phase_timer = 0.25 * cd_mult
			_windup_tilt(-0.2)
		elif roll < 0.80:
			current_move = MoveState.TRIPLE_POUND
			hops_remaining = 3
			phase_timer = 0.15 * cd_mult
			_windup_tilt(-0.15)
		else:
			current_move = MoveState.MONOLITH_SLAM
			phase_timer = 0.65 * cd_mult
			_windup_tilt(-0.35)
	elif boss_phase == 2:
		if roll < 0.30:
			current_move = MoveState.ADVANCE_HOP
			phase_timer = 0.20 * cd_mult
			_windup_tilt(-0.22)
		elif roll < 0.70:
			current_move = MoveState.TRIPLE_POUND
			hops_remaining = 4
			phase_timer = 0.12 * cd_mult
			_windup_tilt(-0.18)
		else:
			current_move = MoveState.MONOLITH_SLAM
			phase_timer = 0.55 * cd_mult
			_windup_tilt(-0.4)
	else:
		if roll < 0.20:
			current_move = MoveState.ADVANCE_HOP
			phase_timer = 0.16 * cd_mult
			_windup_tilt(-0.25)
		elif roll < 0.60:
			current_move = MoveState.TRIPLE_POUND
			hops_remaining = 5
			phase_timer = 0.10 * cd_mult
			_windup_tilt(-0.22)
		else:
			current_move = MoveState.MONOLITH_SLAM
			phase_timer = 0.45 * cd_mult
			_windup_tilt(-0.45)

func _process_advance_hop(delta: float, dir: Vector3) -> void:
	var spd := hop_speed * _get_phase_speed_mult()
	if not has_jumped:
		velocity.x = 0.0
		velocity.z = 0.0
		phase_timer -= delta

		if phase_timer <= 0.0 and is_on_floor():
			velocity.y = jump_force
			velocity.x = dir.x * spd
			velocity.z = dir.z * spd
			has_jumped = true
			_windup_tilt(0.15)
	else:
		velocity.x = lerp(velocity.x, dir.x * spd, 3.0 * delta)
		velocity.z = lerp(velocity.z, dir.z * spd, 3.0 * delta)

		if is_on_floor() and not was_on_floor:
			_do_stomp(stomp_radius, stomp_damage)
			_emit_particle_ring(12 + boss_phase * 4, 9.0 + boss_phase * 2.0)
			phase_timer = 0.55 * _get_phase_cooldown_mult()
			current_move = MoveState.IDLE

func _process_triple_pound(delta: float, dir: Vector3) -> void:
	var spd := hop_speed * 1.2 * _get_phase_speed_mult()
	if not has_jumped:
		velocity.x = 0.0
		velocity.z = 0.0
		phase_timer -= delta

		if phase_timer <= 0.0 and is_on_floor():
			velocity.y = jump_force * 0.72
			velocity.x = dir.x * spd
			velocity.z = dir.z * spd
			has_jumped = true
			_windup_tilt(0.2)
	else:
		velocity.x = lerp(velocity.x, dir.x * spd * 0.9, 4.0 * delta)
		velocity.z = lerp(velocity.z, dir.z * spd * 0.9, 4.0 * delta)

		if is_on_floor() and not was_on_floor:
			_do_stomp(stomp_radius * 0.85, int(stomp_damage * 0.75))
			_emit_particle_ring(10 + boss_phase * 3, 8.0 + boss_phase * 1.5)
			hops_remaining -= 1
			if hops_remaining > 0:
				has_jumped = false
				phase_timer = 0.12 * _get_phase_cooldown_mult()
			else:
				phase_timer = 0.9 * _get_phase_cooldown_mult()
				current_move = MoveState.IDLE

func _process_monolith_slam(delta: float, dir: Vector3) -> void:
	var spd := hop_speed * 1.15 * _get_phase_speed_mult()
	if not has_jumped:
		velocity.x = 0.0
		velocity.z = 0.0
		phase_timer -= delta

		if phase_timer <= 0.0 and is_on_floor():
			velocity.y = jump_force * 1.65
			velocity.x = dir.x * spd
			velocity.z = dir.z * spd
			has_jumped = true
			_windup_tilt(0.25)
	else:
		velocity.x = lerp(velocity.x, dir.x * spd * 0.85, 3.5 * delta)
		velocity.z = lerp(velocity.z, dir.z * spd * 0.85, 3.5 * delta)

		if is_on_floor() and not was_on_floor:
			_do_stomp(stomp_radius * (1.7 + 0.15 * (boss_phase - 1)), int(stomp_damage * 1.8))
			_emit_particle_ring(22 + boss_phase * 6, 14.0 + boss_phase * 2.5)
			phase_timer = 1.2 * _get_phase_cooldown_mult()
			current_move = MoveState.IDLE

# --- PARTICLE BURSTS & VISUAL HIT CUES ---

func _emit_particle_ring(amount: int, radial_speed: float) -> void:
	var emitter := burst_particles if burst_particles != null else stomp_particles
	if emitter == null:
		return
	emitter.amount = max(amount, 8)
	emitter.initial_velocity_min = radial_speed * 0.75
	emitter.initial_velocity_max = radial_speed * 1.25
	emitter.emitting = false
	emitter.emitting = true

func _windup_tilt(pitch_angle: float) -> void:
	if mesh == null:
		return
	var tween := create_tween()
	tween.tween_property(mesh, "rotation:x", pitch_angle, 0.12)
	tween.tween_property(mesh, "rotation:x", 0.0, 0.2)

func _do_stomp(radius: float, damage: int) -> void:
	if mesh != null:
		mesh.rotation.x = 0.0
		var tween := create_tween()
		tween.tween_property(mesh, "position:x", base_mesh_pos.x + 0.18, 0.04)
		tween.tween_property(mesh, "position:x", base_mesh_pos.x - 0.18, 0.04)
		tween.tween_property(mesh, "position:x", base_mesh_pos.x + 0.09, 0.03)
		tween.tween_property(mesh, "position", base_mesh_pos, 0.05)

	if stomp_particles != null:
		stomp_particles.emitting = false
		stomp_particles.emitting = true

	if radius > 0.0 and is_instance_valid(target):
		var dist := global_position.distance_to(target.global_position)
		if dist <= radius and target.has_method("takehit"):
			target.takehit(damage, global_position)

func _play_hit_feedback(amount: int, source: Vector3) -> void:
	if mesh != null:
		if mesh.material_override == null and mesh.get_active_material(0) != null:
			mesh.material_override = mesh.get_active_material(0).duplicate()
		var mat := mesh.material_override as StandardMaterial3D
		if mat != null:
			mat.albedo_color = Color.WHITE
			mat.emission_enabled = true
			mat.emission = Color(1.0, 0.92, 0.75)
			mat.emission_energy_multiplier = 2.5
			var flash_tween := create_tween().set_parallel(true)
			flash_tween.tween_property(mat, "albedo_color", basecolor, 0.18)
			flash_tween.tween_property(mat, "emission_energy_multiplier", 0.0, 0.18)

		var hit_dir := (global_position - source)
		hit_dir.y = 0.0
		if hit_dir.length_squared() > 0.001:
			hit_dir = hit_dir.normalized()
		else:
			hit_dir = Vector3.RIGHT
		var jolt := hit_dir * 0.24
		var shake := create_tween()
		shake.tween_property(mesh, "position", base_mesh_pos + jolt, 0.035)
		shake.tween_property(mesh, "position", base_mesh_pos - jolt * 0.65, 0.045)
		shake.tween_property(mesh, "position", base_mesh_pos + jolt * 0.3, 0.04)
		shake.tween_property(mesh, "position", base_mesh_pos, 0.05)

	var spark_emitter := hit_particles if hit_particles != null else stomp_particles
	if spark_emitter != null:
		var contact := global_position.lerp(source, 0.55)
		contact.y = source.y + 1.0
		spark_emitter.global_position = contact
		spark_emitter.emitting = false
		spark_emitter.emitting = true

	var popup := Label3D.new()
	popup.text = "-%d" % amount
	popup.font_size = 72
	popup.outline_size = 14
	popup.modulate = Color(1.0, 0.9, 0.25)
	popup.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	popup.no_depth_test = true
	get_parent().add_child(popup)
	var start_pos := global_position.lerp(source, 0.45) + Vector3(0.0, 2.2, 0.0)
	popup.global_position = start_pos
	var pop_tween := popup.create_tween().set_parallel(true)
	pop_tween.tween_property(popup, "global_position", start_pos + Vector3(0.0, 1.8, 0.0), 0.55)
	pop_tween.tween_property(popup, "modulate:a", 0.0, 0.55)
	pop_tween.chain().tween_callback(popup.queue_free)

func _check_phase_transition() -> void:
	var ratio := float(hp) / float(max_hp)
	var next_phase := 1
	if ratio <= 0.30:
		next_phase = 3
	elif ratio <= 0.60:
		next_phase = 2

	if next_phase > boss_phase:
		boss_phase = next_phase
		boss_phase_changed.emit(boss_phase)
		_do_stomp(stomp_radius * 1.4, int(stomp_damage * 0.8))
		_emit_particle_ring(28, 15.0)
		has_jumped = false
		current_move = MoveState.IDLE
		phase_timer = 0.7

		if _has_honker():
			honker.grabbag("bonk", 3)

func _update_health_ui() -> void:
	var clamped_hp := maxi(hp, 0)
	if hplabel != null:
		hplabel.text = "hp %d / %d (P%d)" % [clamped_hp, max_hp, boss_phase]
	if _health_bar != null:
		_health_bar.max_value = max_hp
		_health_bar.value = clamped_hp
	boss_hp_changed.emit(clamped_hp, max_hp)

func _has_honker() -> bool:
	return Engine.has_singleton("honker") or has_node("/root/honker")

func takehit(amount: int, source: Vector3) -> void:
	if not fight_started:
		return

	hp -= amount
	_update_health_ui()
	_play_hit_feedback(amount, source)

	if _has_honker():
		honker.grabbag("bonk", 3)

	var push := global_position - source
	push.y = 0.0
	if push.length_squared() > 0.0001 and not is_on_floor():
		knockback = push.normalized() * knockback_force

	if hp <= 0:
		if not is_queued_for_deletion():
			boss_defeated.emit()
			if _boss_hud != null:
				_boss_hud.visible = false
			if _has_honker():
				honker.toot("victory")
			queue_free()
		return

	_check_phase_transition()
