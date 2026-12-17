extends Node3D

@export var next_scene := "res://toymaker_room.tscn"
@export var max_height := 42.0

@onready var lilguy: CharacterBody3D = $cory
@onready var platform: Node3D = $elevator_platform
@onready var arcade_trigger: Area3D = $elevator_platform/arcade_machine/arcade_trigger
@onready var prompt_label: Label3D = $elevator_platform/arcade_machine/prompt_label
@onready var height_label: Label3D = $elevator_platform/height_label
@onready var cory_bubble: Label3D = $cory/cory_bubble
@onready var tetris_ui: Control = $ui_layer/tetris_game
@onready var top_exit: Area3D = $top_exit
@onready var fade_rect: ColorRect = $ui_layer/fade_rect
@onready var gumbo: Camera3D = $camera
@onready var wind_particles: GPUParticles3D = $elevator_platform/wind_particles
@onready var wind_proc_mat: ParticleProcessMaterial = wind_particles.process_material
@onready var passing_props_root: Node3D = $passing_props
@onready var shaft_left_mesh: MeshInstance3D = $shaft_pillars/pillar_fl
@onready var shaft_right_mesh: MeshInstance3D = $shaft_pillars/pillar_fr
@onready var brick_walls_root: Node3D = $brick_walls

var near_arcade := false
var playing := false
var exiting := false
var target_y := 0.0
var cur_y := 0.0
var vel_y := 0.0
var scroll_acc := 0.0
var shake_power := 0.0
var spawn_timer := 0.0
var camoffset := Vector3(0.0, 6.2, 9.2)
var t_acc := 0.0

var passing_items: Array[Dictionary] = []

func _ready() -> void:
	fade_rect.color = Color.WHITE
	fade_rect.modulate.a = 1.0
	create_tween().tween_property(fade_rect, "modulate:a", 0.0, 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	top_exit.monitoring = false
	top_exit.visible = false
	prompt_label.visible = false
	if cory_bubble:
		cory_bubble.visible = false

	arcade_trigger.body_entered.connect(_on_arcade_entered)
	arcade_trigger.body_exited.connect(_on_arcade_exited)
	top_exit.body_entered.connect(_on_top_exit_entered)

	tetris_ui.score_changed.connect(_on_score_changed)
	tetris_ui.game_over.connect(_on_tetris_game_over)
	tetris_ui.goal_tier_up.connect(_on_goal_tier_up)
	tetris_ui.exited.connect(_on_tetris_exited)

func _process(delta: float) -> void:
	t_acc += delta
	var prev_y := cur_y
	cur_y = lerpf(cur_y, target_y, 3.8 * delta)
	var dy := cur_y - prev_y
	vel_y = dy / maxf(delta, 0.0001)
	scroll_acc += dy

	if absf(dy) > 0.0001:
		platform.position.y = cur_y
		if lilguy:
			lilguy.global_position.y += dy

	if height_label:
		height_label.text = "%dm  |  GOAL %d" % [int(cur_y), tetris_ui.current_goal]

	_update_motion_fx(delta)

	if shake_power > 0.001:
		shake_power = maxf(0.0, shake_power - delta * 2.5)

	if gumbo and lilguy:
		var want := lilguy.global_position + camoffset
		gumbo.global_position = gumbo.global_position.lerp(want, 5.0 * delta)
		gumbo.look_at(platform.global_position + Vector3(0.0, 2.0, 0.0), Vector3.UP)
		var speed_fov_kick := clampf(absf(vel_y) * 0.25, 0.0, 8.0)
		gumbo.fov = lerpf(gumbo.fov, 60.0 + speed_fov_kick, 6.0 * delta)
		if shake_power > 0.001:
			gumbo.h_offset = (randf() - 0.5) * shake_power
			gumbo.v_offset = (randf() - 0.5) * shake_power
		else:
			gumbo.h_offset = 0.0
			gumbo.v_offset = 0.0

	if prompt_label:
		prompt_label.visible = near_arcade and not playing
		if prompt_label.visible:
			prompt_label.position.y = 3.2 + sin(t_acc * 5.0) * 0.14

func _update_motion_fx(delta: float) -> void:
	var speed_mag := absf(vel_y)
	var moving := speed_mag > 0.35

	# Scroll enclosing brick walls so the shaft feels confined and endlessly rising
	if brick_walls_root:
		for child in brick_walls_root.get_children():
			if child is MeshInstance3D and child.material_override is ShaderMaterial:
				(child.material_override as ShaderMaterial).set_shader_parameter("scroll_offset", scroll_acc)

	if wind_particles and wind_proc_mat:
		wind_particles.emitting = moving
		var dir_sign := -1.0 if vel_y >= 0.0 else 1.0
		var wind_spd := clampf(14.0 + speed_mag * 1.4, 14.0, 48.0)
		wind_proc_mat.direction = Vector3(0.0, dir_sign, 0.0)
		wind_proc_mat.initial_velocity_min = wind_spd * 0.85
		wind_proc_mat.initial_velocity_max = wind_spd * 1.25

	for m in [shaft_left_mesh, shaft_right_mesh]:
		if m and m.material_override is ShaderMaterial:
			(m.material_override as ShaderMaterial).set_shader_parameter("motion_speed", vel_y)

	if moving and passing_props_root:
		spawn_timer -= delta * clampf(speed_mag * 0.22, 0.4, 3.5)
		if spawn_timer <= 0.0:
			spawn_timer = randf_range(0.18, 0.45)
			_spawn_passing_object(vel_y >= 0.0)

	for i in range(passing_items.size() - 1, -1, -1):
		var item: Dictionary = passing_items[i]
		var node: Node3D = item["node"]
		if not is_instance_valid(node):
			passing_items.remove_at(i)
			continue
		node.position.y += item["vy"] * delta
		node.rotation += item["rot_vel"] * delta
		if absf(node.position.y - cur_y) > 26.0:
			node.queue_free()
			passing_items.remove_at(i)

func _spawn_passing_object(going_up: bool) -> void:
	var mi := MeshInstance3D.new()
	var kind := randi() % 4
	var mat := StandardMaterial3D.new()
	mat.roughness = 0.25
	mat.metallic = 0.6

	if kind == 0:
		var bm := BoxMesh.new()
		bm.size = Vector3(0.85, 0.85, 0.85)
		mi.mesh = bm
		var cols := [Color(0.25, 0.9, 1.0), Color(1.0, 0.4, 0.75), Color(1.0, 0.85, 0.2), Color(0.35, 1.0, 0.5)]
		var c: Color = cols[randi() % cols.size()]
		mat.albedo_color = c
		mat.emission_enabled = true
		mat.emission = c
		mat.emission_energy_multiplier = 1.6
	elif kind == 1:
		var cm := CylinderMesh.new()
		cm.top_radius = 0.65
		cm.bottom_radius = 0.65
		cm.height = 0.3
		mi.mesh = cm
		mat.albedo_color = Color(0.85, 0.55, 0.2)
		mat.metallic = 0.9
	elif kind == 2:
		var sm := SphereMesh.new()
		sm.radius = 0.5
		mi.mesh = sm
		mat.albedo_color = Color(0.75, 0.35, 1.0)
		mat.emission_enabled = true
		mat.emission = Color(0.75, 0.35, 1.0)
		mat.emission_energy_multiplier = 1.4
	else:
		var pm := BoxMesh.new()
		pm.size = Vector3(0.38, 2.2, 0.38)
		mi.mesh = pm
		mat.albedo_color = Color(0.55, 0.62, 0.78)

	mi.material_override = mat
	var side_x := randf_range(-4.5, 4.5)
	if absf(side_x) < 2.2:
		side_x += 2.6 if side_x >= 0.0 else -2.6
	var z_pos := randf_range(-4.2, 3.2)
	var start_y := cur_y + (-15.0 if going_up else 15.0)
	var obj_vy := (-1.0 if going_up else 1.0) * (absf(vel_y) * 1.45 + randf_range(8.0, 16.0))

	mi.position = Vector3(side_x, start_y, z_pos)
	passing_props_root.add_child(mi)
	passing_items.append({
		"node": mi,
		"vy": obj_vy,
		"rot_vel": Vector3(randf_range(-5, 5), randf_range(-5, 5), randf_range(-5, 5)),
	})

func _unhandled_input(event: InputEvent) -> void:
	if exiting or playing:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var k: int = event.physical_keycode
	if near_arcade and (k == KEY_7 or k == KEY_SPACE or k == KEY_ENTER or k == KEY_E):
		playing = true
		if lilguy and "wiggleok" in lilguy:
			lilguy.wiggleok = false
		tetris_ui.start_game()
		get_viewport().set_input_as_handled()

func _on_arcade_entered(body: Node3D) -> void:
	if body == lilguy:
		near_arcade = true

func _on_arcade_exited(body: Node3D) -> void:
	if body == lilguy:
		near_arcade = false

func _on_score_changed(new_score: int, cur_goal: int) -> void:
	var ratio := clampf(float(new_score) / float(maxi(cur_goal, 1)), 0.0, 1.0)
	# Climb steadily across the shaft height each tier
	target_y = (float(tetris_ui.tier - 1) + ratio) * (max_height * 0.65)

func _on_goal_tier_up(_tier: int, _new_goal: int, cory_line: String) -> void:
	shake_power = 0.8
	if cory_bubble:
		cory_bubble.text = cory_line
		cory_bubble.visible = true
		var tw := create_tween()
		tw.tween_interval(2.6)
		tw.tween_callback(func():
			if is_instance_valid(cory_bubble):
				cory_bubble.visible = false
		)

func _on_tetris_game_over() -> void:
	target_y = 0.0
	shake_power = 1.25
	_safe_toot("thud")

func _on_tetris_exited() -> void:
	playing = false
	if lilguy and "wiggleok" in lilguy:
		lilguy.wiggleok = true

func _on_top_exit_entered(body: Node3D) -> void:
	if exiting or body != lilguy:
		return
	exiting = true
	top_exit.monitoring = false
	if lilguy and "wiggleok" in lilguy:
		lilguy.wiggleok = false
	_safe_toot("swooshin")
	fade_rect.color = Color.WHITE
	var tw := create_tween()
	tw.tween_property(fade_rect, "modulate:a", 1.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tw.finished
	get_tree().change_scene_to_file(next_scene)

func _safe_toot(snd: String) -> void:
	if has_node("/root/honker"):
		var h = get_node("/root/honker")
		if h.has_method("toot"):
			h.toot(snd)
