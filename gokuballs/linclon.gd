extends CharacterBody3D

signal boss_phase_changed(new_phase_number: int)
signal boss_hp_changed(current_hp: int, max_hp: int)
signal boss_defeated()

enum MoveState { IDLE, ADVANCE_HOP, TRIPLE_POUND, MONOLITH_SLAM, LIBERTY_VOLLEY }

# Close range move tables. One row per phase.
# Column order: hop, triple pound, volley, slam
const MOVES := [MoveState.ADVANCE_HOP, MoveState.TRIPLE_POUND, MoveState.LIBERTY_VOLLEY, MoveState.MONOLITH_SLAM]
const CHANCE := [[0.15, 0.30, 0.85], [0.10, 0.25, 0.85], [0.08, 0.20, 0.85]] # running totals
const DELAY := [[0.25, 0.15, 0.45, 0.65], [0.20, 0.12, 0.38, 0.55], [0.16, 0.10, 0.30, 0.45]]
const TILT := [[-0.20, -0.15, -0.25, -0.35], [-0.22, -0.18, -0.28, -0.40], [-0.25, -0.22, -0.32, -0.45]]

@export_group("Hit Difficulty & Combat Tuning")
@export var max_hp := 300
@export_range(0.0, 12.0, 0.1) var body_radius_bonus := 4.5
@export_range(0.5, 15.0, 0.25) var vertical_hit_tolerance := 5.0
@export_range(0.0, 2.0, 0.05) var hit_cooldown := 0.25
@export_range(0.1, 5.0, 0.05) var damage_multiplier := 1.0
@export_range(0.0, 1.0, 0.05) var armor_knockback_resistance := 0.65
@export var target: Node3D

@export_group("Projectiles & Medal Parry")
@export var projectile_speed := 15.0
@export var projectile_damage := 12
@export var projectile_radius := 0.65
@export var projectile_spawn_height := 3.4
@export var parry_radius := 3.6
@export var parry_return_speed := 30.0
@export var parry_return_damage := 28
@export var projectile_color := Color(0.25, 0.75, 1.0)
@export var parried_color := Color(1.0, 0.85, 0.15)

@export_group("See Through")
@export_range(0.0, 1.0, 0.05) var see_through_amount := 0.7 # 0 solid, 1 invisible
@export var see_through_fade := 4.0

@export_group("Bullet Hell")
@export var pellet_speed := 7.0
@export var pellet_radius := 0.3
@export var pellet_size := 0.9
@export var hat_size := 1.8
@export var pellet_images: Array[Texture2D] = []
@export var pellet_models: Array[PackedScene] = [] # used instead of images if filled
@export var hat_image: Texture2D
@export var hat_model: PackedScene

@export_group("SFX Cues (honker)")
@export var sfx_windup := "swooshin"
@export var sfx_hop := "hoppy"
@export var sfx_slam_launch := "congress"
@export var sfx_light_land := "plop"
@export var sfx_heavy_land := "bonk"
@export var sfx_hit := "bonk"
@export var sfx_shoot := "congress"
@export var sfx_parry := "bonk"
@export var sfx_phase_roar := "congress"
@export var sfx_defeat := "victory"

var hp := 300
var boss_phase := 1
var current_move: MoveState = MoveState.IDLE
var hop_speed := 5.5
var turn_speed := 6.0
var gravity := 24.0
var max_fall_speed := 28.0
var knockback := Vector3.ZERO
var knockback_force := 6.0
var basecolor := Color(0.85, 0.15, 0.2)
var base_mesh_pos := Vector3.ZERO
var phase_timer := 0.5
var attack_range := 11.5
var jump_force := 9.5
var has_jumped := false
var was_on_floor := false
var stomp_radius := 4.2
var stomp_damage := 15
var hops_remaining := 0
var shots_remaining := 0
var pattern := 0 # 0 rings, 1 spiral, 2 aimed fans
var wave := 0
var fight_started := false
var _last_cory_kick_ticket := -1
var _cory_swing_timer := 0.0
var _invuln_timer := 0.0

@onready var mesh: MeshInstance3D = $mesh
@onready var stomp_particles: CPUParticles3D = get_node_or_null("CPUParticles3D")
@onready var burst_particles: CPUParticles3D = get_node_or_null("BurstParticles3D")
@onready var hit_particles: CPUParticles3D = get_node_or_null("HitParticles3D")

func _ready() -> void:
	add_to_group("evildude")
	hp = max_hp
	floor_snap_length = 0.5
	floor_max_angle = deg_to_rad(50.0)
	safe_margin = 0.08

	if target == null:
		target = get_tree().get_first_node_in_group("gokuballs")
	if target == null:
		target = get_tree().get_first_node_in_group("player")
	if target == null and get_parent() != null:
		target = get_parent().get_node_or_null("cory")
	if is_instance_valid(target) and "kickticket" in target:
		_last_cory_kick_ticket = int(target.kickticket)

	var res = load("res://Textures/Linclon.tres")
	if res is Color:
		basecolor = res
	elif res is StandardMaterial3D:
		basecolor = res.albedo_color

	if mesh != null:
		base_mesh_pos = mesh.position
		if mesh.material_override == null and mesh.get_active_material(0) != null:
			mesh.material_override = mesh.get_active_material(0).duplicate()

	for emitter in [stomp_particles, burst_particles, hit_particles]:
		if emitter != null:
			emitter.one_shot = true
			emitter.emitting = false

	if pellet_images.is_empty():
		for path in ["res://bullets/penny.png", "res://bullets/star.png"]:
			if ResourceLoader.exists(path):
				pellet_images.append(load(path))
	if hat_image == null and ResourceLoader.exists("res://bullets/hat.png"):
		hat_image = load("res://bullets/hat.png")

	_snap_above_floor()
	boss_hp_changed.emit(hp, max_hp)

# Fade Lincoln when Cory is behind him (lower z than him)
func _process(delta: float) -> void:
	if mesh == null or not is_instance_valid(target):
		return
	var want := see_through_amount if target.global_position.z < global_position.z else 0.0
	var now := move_toward(mesh.transparency, want, see_through_fade * delta)
	mesh.transparency = now
	for part in mesh.find_children("*", "GeometryInstance3D", true, false):
		part.transparency = now

func _snap_above_floor() -> void:
	var space := get_world_3d().direct_space_state
	if space == null:
		return
	var query := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 8.0, global_position + Vector3.DOWN * 20.0, collision_mask, [get_rid()])
	var hit := space.intersect_ray(query)
	if not hit.is_empty():
		var floor_y: float = hit.position.y
		if global_position.y < floor_y + 0.05:
			global_position.y = floor_y + 0.05
			velocity.y = 0.0

func _physics_process(delta: float) -> void:
	_invuln_timer = maxf(0.0, _invuln_timer - delta)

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
		rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), turn_speed * delta)

	match current_move:
		MoveState.IDLE:
			_process_idle(delta, dist)
		MoveState.LIBERTY_VOLLEY:
			_process_liberty_volley(delta, dir)
		MoveState.ADVANCE_HOP:
			_process_jump(delta, dir, 1.0, 1.0, 1.0, 3.0, sfx_hop, 0.15)
		MoveState.TRIPLE_POUND:
			_process_jump(delta, dir, 1.2, 0.72, 0.9, 4.0, sfx_hop, 0.2)
		MoveState.MONOLITH_SLAM:
			_process_jump(delta, dir, 1.15, 1.65, 0.85, 3.5, sfx_slam_launch, 0.25)

	if knockback.length() > 0.1:
		velocity.x += knockback.x
		velocity.z += knockback.z
		knockback = knockback.move_toward(Vector3.ZERO, 55.0 * delta)

	was_on_floor = is_on_floor()
	move_and_slide()

func _check_cory_extended_kick(delta: float) -> void:
	if not is_instance_valid(target) or not ("kickticket" in target):
		return

	if int(target.kickticket) != _last_cory_kick_ticket:
		_last_cory_kick_ticket = int(target.kickticket)
		_cory_swing_timer = float(target.wompwomp) if "wompwomp" in target else 0.63

	if _cory_swing_timer <= 0.0:
		return
	_cory_swing_timer -= delta
	if _cory_swing_timer > 0.0:
		return

	var offset := global_position - target.global_position
	var vertical_gap := absf(offset.y)
	offset.y = 0.0
	var reach: float = float(target.bonkzone) if "bonkzone" in target else 2.6
	if global_position.distance_to(target.global_position) > reach and offset.length() <= reach + body_radius_bonus and vertical_gap <= vertical_hit_tolerance:
		takehit(int(target.ouchie) if "ouchie" in target else 10, target.global_position)
		if "bailout" in target:
			target.bailout = true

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
		_choose_next_move(dist)

func _choose_next_move(dist: float) -> void:
	var row := boss_phase - 1
	var roll := randf()

	if dist > attack_range:
		if roll < 0.8:
			_start_move(MoveState.LIBERTY_VOLLEY, 0.45, -0.25)
		else:
			_start_move(MoveState.ADVANCE_HOP, 0.22, -0.2)
		return

	var pick := 0
	while pick < 3 and roll >= CHANCE[row][pick]:
		pick += 1
	_start_move(MOVES[pick], DELAY[row][pick], TILT[row][pick])

func _start_move(move: MoveState, delay: float, tilt: float) -> void:
	current_move = move
	has_jumped = false
	hops_remaining = boss_phase + 2
	wave = 0
	pattern = randi() % 3
	shots_remaining = [3 + boss_phase, 18 + boss_phase * 8, 3 + boss_phase * 2][pattern]
	phase_timer = delay * _get_phase_cooldown_mult()
	_windup_tilt(tilt, move == MoveState.LIBERTY_VOLLEY or move == MoveState.MONOLITH_SLAM)

func _rest(seconds: float) -> void:
	phase_timer = seconds * _get_phase_cooldown_mult()
	current_move = MoveState.IDLE

func _process_liberty_volley(delta: float, dir: Vector3) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	phase_timer -= delta
	if phase_timer > 0.0:
		return

	if wave == 0:
		_fire_liberty_orb(dir) # one parriable hat per volley
	var aim := atan2(dir.x, dir.z)
	match pattern:
		0:
			_ring(14 + boss_phase * 4, wave * 0.13)
			phase_timer = 0.5
		1:
			var arms := 2 + boss_phase
			for i in arms:
				_pellet(wave * 0.23 + TAU * i / arms)
			phase_timer = 0.09
		2:
			var many := 3 + boss_phase * 2
			for i in many:
				_pellet(aim + (i - (many - 1) * 0.5) * 0.16)
			phase_timer = 0.32
	if pattern != 1 or wave % 5 == 0:
		_play_sfx(sfx_shoot)
	wave += 1
	shots_remaining -= 1
	if shots_remaining <= 0:
		_rest(0.9)

func _ring(many: int, offset: float) -> void:
	for i in many:
		_pellet(offset + TAU * i / many)

func _pellet(yaw: float) -> void:
	if get_parent() == null or not is_instance_valid(target):
		return
	var p := Pellet.new()
	p.boss = self
	p.cory = target
	p.velocity = Vector3(sin(yaw), 0.0, cos(yaw)) * pellet_speed * _get_phase_speed_mult()
	p.hit_radius = pellet_radius
	var model: PackedScene = null if pellet_models.is_empty() else pellet_models.pick_random()
	var image: Texture2D = null if pellet_images.is_empty() else pellet_images.pick_random()
	p.add_child(_bullet_visual(model, image, pellet_size, projectile_color))
	get_parent().add_child(p)
	# fired flat at Cory's chest height so every bullet can actually hit
	p.global_position = Vector3(global_position.x, target.global_position.y + 1.0, global_position.z) + p.velocity.normalized() * 2.0

# A 3D model if given, else a picture, else a plain ball
static func _bullet_visual(model: PackedScene, image: Texture2D, size: float, color: Color) -> Node3D:
	if model != null:
		var made: Node3D = model.instantiate()
		made.scale = Vector3.ONE * size
		return made
	if image != null:
		var sprite := Sprite3D.new()
		sprite.texture = image
		sprite.pixel_size = size / image.get_width()
		sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		return sprite
	var ball := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = size * 0.35
	sphere.height = size * 0.7
	ball.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ball.material_override = mat
	return ball

func _fire_liberty_orb(fallback_dir: Vector3) -> void:
	if get_parent() == null:
		return

	var forward := -global_basis.z
	forward.y = 0.0
	forward = forward.normalized() if forward.length_squared() > 0.001 else fallback_dir
	var spawn_pos := global_position + Vector3.UP * projectile_spawn_height + forward * 1.4

	var aim_dir := forward
	if is_instance_valid(target):
		var to_cory := target.global_position + Vector3.UP * 1.1 - spawn_pos
		if to_cory.length_squared() > 0.001:
			aim_dir = to_cory.normalized()

	var orb := LibertyProjectile.new()
	orb.boss = self
	orb.cory = target
	orb.direction = aim_dir
	orb.speed = projectile_speed * _get_phase_speed_mult()
	orb.return_speed = parry_return_speed
	orb.damage = projectile_damage
	orb.return_damage = parry_return_damage
	orb.hit_radius = projectile_radius
	orb.parry_radius = parry_radius
	orb.normal_color = projectile_color
	orb.parried_color = parried_color
	get_parent().add_child(orb)
	orb.global_position = spawn_pos

	_windup_tilt(0.22)
	_emit_particle_ring(10, 8.0)
	_play_sfx(sfx_shoot)

# Shared by the hop, triple pound and slam
func _process_jump(delta: float, dir: Vector3, speed_scale: float, jump_scale: float, follow: float, steer: float, sound: String, tilt: float) -> void:
	var spd := hop_speed * speed_scale * _get_phase_speed_mult()
	if not has_jumped:
		velocity.x = 0.0
		velocity.z = 0.0
		phase_timer -= delta
		if phase_timer <= 0.0 and is_on_floor():
			velocity = Vector3(dir.x * spd, jump_force * jump_scale, dir.z * spd)
			has_jumped = true
			_play_sfx(sound)
			_windup_tilt(tilt)
		return

	velocity.x = lerpf(velocity.x, dir.x * spd * follow, steer * delta)
	velocity.z = lerpf(velocity.z, dir.z * spd * follow, steer * delta)
	if is_on_floor() and not was_on_floor:
		_land()

func _land() -> void:
	_ring(8 + boss_phase * 3, randf() * TAU)
	match current_move:
		MoveState.ADVANCE_HOP:
			_do_stomp(stomp_radius, stomp_damage)
			_emit_particle_ring(12 + boss_phase * 4, 9.0 + boss_phase * 2.0)
			_rest(0.55)
		MoveState.TRIPLE_POUND:
			_do_stomp(stomp_radius * 0.85, int(stomp_damage * 0.75))
			_emit_particle_ring(10 + boss_phase * 3, 8.0 + boss_phase * 1.5)
			hops_remaining -= 1
			if hops_remaining > 0:
				has_jumped = false
				phase_timer = 0.12 * _get_phase_cooldown_mult()
			else:
				_rest(0.9)
		MoveState.MONOLITH_SLAM:
			_do_stomp(stomp_radius * (1.7 + 0.15 * (boss_phase - 1)), int(stomp_damage * 1.8), true)
			_emit_particle_ring(22 + boss_phase * 6, 14.0 + boss_phase * 2.5)
			_rest(1.2)

func _emit_particle_ring(amount: int, radial_speed: float) -> void:
	var emitter := burst_particles if burst_particles != null else stomp_particles
	if emitter == null:
		return
	emitter.amount = maxi(amount, 8)
	emitter.initial_velocity_min = radial_speed * 0.75
	emitter.initial_velocity_max = radial_speed * 1.25
	emitter.emitting = false
	emitter.emitting = true

func _windup_tilt(pitch_angle: float, heavy := false) -> void:
	if heavy:
		_play_sfx(sfx_windup)
	if mesh == null:
		return
	var tween := create_tween()
	tween.tween_property(mesh, "rotation:x", pitch_angle, 0.12)
	tween.tween_property(mesh, "rotation:x", 0.0, 0.2)

func _do_stomp(radius: float, damage: int, heavy := false) -> void:
	_play_sfx(sfx_light_land)
	_play_grabbag(sfx_heavy_land, 3 if heavy else 2)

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
		var offset := global_position - target.global_position
		offset.y = 0.0
		if offset.length() <= radius and target.has_method("takehit"):
			target.takehit(damage, global_position)

func _play_hit_feedback(amount: int, source: Vector3) -> void:
	if mesh != null:
		var mat := mesh.material_override as StandardMaterial3D
		if mat != null:
			mat.albedo_color = Color.WHITE
			mat.emission_enabled = true
			mat.emission = Color(1.0, 0.92, 0.75)
			mat.emission_energy_multiplier = 2.5
			var flash := create_tween().set_parallel(true)
			flash.tween_property(mat, "albedo_color", basecolor, 0.18)
			flash.tween_property(mat, "emission_energy_multiplier", 0.0, 0.18)

		var hit_dir := global_position - source
		hit_dir.y = 0.0
		hit_dir = hit_dir.normalized() if hit_dir.length_squared() > 0.001 else Vector3.RIGHT
		var jolt := hit_dir * 0.24
		var shake := create_tween()
		shake.tween_property(mesh, "position", base_mesh_pos + jolt, 0.035)
		shake.tween_property(mesh, "position", base_mesh_pos - jolt * 0.65, 0.045)
		shake.tween_property(mesh, "position", base_mesh_pos + jolt * 0.3, 0.04)
		shake.tween_property(mesh, "position", base_mesh_pos, 0.05)

	var sparks := hit_particles if hit_particles != null else stomp_particles
	if sparks != null:
		sparks.emitting = false
		sparks.emitting = true

	var start_pos := global_position.lerp(source, 0.45) + Vector3(0.0, 2.2, 0.0)
	_popup(get_parent(), "-%d" % amount, 72, Color(1.0, 0.9, 0.25), start_pos, 1.8)

# Floating text, used for damage numbers and PARRY!
static func _popup(holder: Node, text: String, size: int, color: Color, start: Vector3, rise: float) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = size
	label.outline_size = 14
	label.modulate = color
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	holder.add_child(label)
	label.global_position = start
	var tw := label.create_tween().set_parallel(true)
	tw.tween_property(label, "global_position", start + Vector3.UP * rise, 0.55)
	tw.tween_property(label, "modulate:a", 0.0, 0.55)
	tw.chain().tween_callback(label.queue_free)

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
		_do_stomp(stomp_radius * 1.4, int(stomp_damage * 0.8), true)
		_emit_particle_ring(28, 15.0)
		has_jumped = false
		current_move = MoveState.IDLE
		phase_timer = 0.7
		_play_sfx(sfx_phase_roar)

func _play_sfx(cue: String) -> void:
	if cue != "":
		honker.toot(cue)

func _play_grabbag(cue: String, count: int) -> void:
	if cue != "":
		honker.grabbag(cue, count)

func takehit(amount: int, source: Vector3, bypass_cooldown := false) -> void:
	if not fight_started or hp <= 0:
		return
	if not bypass_cooldown:
		if _invuln_timer > 0.0:
			return
		_invuln_timer = hit_cooldown

	var final_damage := maxi(1, roundi(amount * damage_multiplier))
	hp -= final_damage
	boss_hp_changed.emit(maxi(hp, 0), max_hp)
	_play_hit_feedback(final_damage, source)
	_play_grabbag(sfx_hit, 3)

	var push := global_position - source
	push.y = 0.0
	if push.length_squared() > 0.0001 and not is_on_floor():
		knockback = push.normalized() * (knockback_force * (1.0 - armor_knockback_resistance))

	if hp <= 0:
		# stay in the scene, just stop fighting
		fight_started = false
		current_move = MoveState.IDLE
		knockback = Vector3.ZERO
		remove_from_group("evildude")
		boss_defeated.emit()
		_play_sfx(sfx_defeat)
		return

	_check_phase_transition()


# ==============================================================================
# PARRIABLE PROJECTILE (deflected only by Cory's medal)
# ==============================================================================
class LibertyProjectile extends Node3D:
	var boss: Node3D
	var cory: Node3D
	var direction := Vector3.FORWARD
	var speed := 15.0
	var return_speed := 30.0
	var damage := 12
	var return_damage := 28
	var hit_radius := 0.65
	var parry_radius := 3.6
	var normal_color := Color(0.25, 0.75, 1.0)
	var parried_color := Color(1.0, 0.85, 0.15)

	var is_parried := false
	var lifetime := 6.0
	var _visual: Node3D
	var _light: OmniLight3D
	var _parry_window := 0.0
	var _was_pressing_medal := false

	func _ready() -> void:
		_visual = boss._bullet_visual(boss.hat_model, boss.hat_image, boss.hat_size, normal_color)
		add_child(_visual)

		_light = OmniLight3D.new()
		_light.light_color = normal_color
		_light.light_energy = 2.2
		_light.omni_range = 4.5
		add_child(_light)

	func _physics_process(delta: float) -> void:
		lifetime -= delta
		# Orbs vanish when the fight ends, win or lose
		if lifetime <= 0.0 or not is_instance_valid(boss) or not boss.fight_started:
			queue_free()
			return

		if is_parried:
			direction = (boss.global_position + Vector3.UP * 2.6 - global_position).normalized()
		elif is_instance_valid(cory):
			var desired := (cory.global_position + Vector3.UP * 1.1 - global_position).normalized()
			direction = direction.lerp(desired, 1.35 * delta).normalized()

		global_position += direction * speed * delta
		_visual.rotate_y(6.0 * delta)

		if is_parried:
			_check_boss_impact()
		elif not _check_cory_medal_parry(delta):
			_check_cory_impact()

	func _check_cory_medal_parry(delta: float) -> bool:
		if not is_instance_valid(cory) or not ("whippy" in cory) or cory.whippy == null:
			_parry_window = 0.0
			_was_pressing_medal = false
			return false

		_parry_window = maxf(0.0, _parry_window - delta)

		# Physical keys, to match how cory.gd reads input
		var pressing := Input.is_physical_key_pressed(KEY_G) or Input.is_physical_key_pressed(KEY_H)
		if pressing and not _was_pressing_medal:
			_parry_window = 0.35
		_was_pressing_medal = pressing

		if ("swinging" in cory.whippy and bool(cory.whippy.swinging)) or ("active" in cory.whippy and bool(cory.whippy.active)):
			_parry_window = maxf(_parry_window, 0.25)

		if _parry_window <= 0.0 or global_position.distance_to(cory.global_position + Vector3.UP * 1.1) > parry_radius:
			return false
		_trigger_parry()
		return true

	func _trigger_parry() -> void:
		is_parried = true
		speed = return_speed
		lifetime = 4.0
		if _visual is Sprite3D:
			_visual.modulate = parried_color
		_light.light_color = parried_color
		_light.light_energy = 4.0
		_visual.scale *= 1.45

		if is_instance_valid(cory) and "bailout" in cory:
			cory.bailout = true
		boss._play_grabbag(boss.sfx_parry, 4)
		boss._popup(get_parent(), "PARRY!", 84, parried_color, global_position + Vector3.UP * 0.8, 1.6)

	func _check_cory_impact() -> void:
		if not is_instance_valid(cory):
			return
		if global_position.distance_to(cory.global_position + Vector3.UP) <= hit_radius + 0.65:
			if cory.has_method("takehit"):
				cory.takehit(damage, global_position)
			queue_free()

	func _check_boss_impact() -> void:
		var offset := global_position - boss.global_position
		var y_gap := absf(offset.y)
		offset.y = 0.0
		if offset.length() <= hit_radius + 2.4 and y_gap <= 6.5:
			boss.takehit(return_damage, global_position, true)
			queue_free()


# Cheap straight-flying bullet. No light and no parry, so hundreds are fine.
class Pellet extends Node3D:
	var boss: Node3D
	var cory: Node3D
	var velocity := Vector3.ZERO
	var hit_radius := 0.3
	var lifetime := 5.0

	func _physics_process(delta: float) -> void:
		lifetime -= delta
		if lifetime <= 0.0 or not is_instance_valid(boss) or not boss.fight_started or not is_instance_valid(cory):
			queue_free()
			return
		global_position += velocity * delta
		if global_position.distance_to(cory.global_position + Vector3.UP) <= hit_radius + 0.35:
			if cory.has_method("takehit"):
				cory.takehit(boss.projectile_damage, global_position)
			queue_free()
